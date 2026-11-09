-- M1: acesso pelo domínio do e-mail, aprovação de contas institucionais e desfazer conclusão.
-- Evolução aditiva: não altera nem move dados existentes. Contas atuais mantêm perfil e situação.
BEGIN;
SET LOCAL search_path = saai, public;

-- Conta institucional recém-criada aguarda aprovação da administração e nunca fica ativa antes disso.
ALTER TABLE users ADD COLUMN pending_approval boolean NOT NULL DEFAULT false;
ALTER TABLE users ADD CONSTRAINT ck_users_pending_inactive CHECK (NOT (pending_approval AND active));
CREATE INDEX ix_users_pending ON users(name, id) WHERE pending_approval;

-- Domínios conhecidos e o perfil inicial de cada um. Domínios fora da lista entram como aluno.
-- Coordenador e administrador nunca vêm do domínio: a promoção continua manual.
CREATE TABLE email_domains (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    domain varchar(253) NOT NULL UNIQUE
        CHECK (domain ~ '^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$'),
    role varchar(16) NOT NULL CHECK (role IN ('Student','Teacher')),
    created_at timestamptz NOT NULL DEFAULT now()
);
INSERT INTO email_domains(domain, role) VALUES
    ('educatech.edu.br', 'Teacher'),
    ('aluno.educatech.edu.br', 'Student');
CREATE TRIGGER tr_email_domains_audit AFTER INSERT OR UPDATE OR DELETE ON email_domains
FOR EACH ROW EXECUTE FUNCTION audit_change();

-- Operações de sincronização passam a registrar também o desfazer, mantendo a idempotência.
ALTER TABLE sync_operations ADD COLUMN kind varchar(8) NOT NULL DEFAULT 'complete'
    CHECK (kind IN ('complete', 'undo'));

-- Histórico de conclusões desfeitas: a linha sai de lesson_progress, mas o registro permanece aqui.
CREATE TABLE lesson_completion_reversals (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id),
    lesson_id uuid NOT NULL REFERENCES lessons(id),
    learning_cycle integer NOT NULL CHECK (learning_cycle > 0),
    completed_at timestamptz NOT NULL,
    reverted_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    operation_id uuid NOT NULL,
    UNIQUE (user_id, operation_id)
);
CREATE INDEX ix_reversals_user_lesson ON lesson_completion_reversals(user_id, lesson_id, learning_cycle);
CREATE TRIGGER tr_reversals_audit AFTER INSERT ON lesson_completion_reversals
FOR EACH ROW EXECUTE FUNCTION audit_change();
CREATE TRIGGER tr_reversals_immutable BEFORE UPDATE OR DELETE ON lesson_completion_reversals
FOR EACH ROW EXECUTE FUNCTION protect_history();

-- Regra única usada pela procedure e pela tela da atividade.
-- NULL: pode desfazer; 'not_completed': nada a desfazer; 'certificate': certificado emitido no ciclo;
-- 'later_lesson': em disciplina sequencial, só a última atividade concluída pode ser desfeita.
CREATE FUNCTION fn_undo_blocker(p_user uuid, p_lesson uuid) RETURNS text LANGUAGE sql STABLE
SET search_path = saai, pg_temp AS $$
SELECT CASE
    WHEN NOT EXISTS(SELECT 1 FROM lesson_progress p
        WHERE p.user_id = p_user AND p.lesson_id = l.id AND p.learning_cycle = e.learning_cycle) THEN 'not_completed'
    WHEN EXISTS(SELECT 1 FROM certificates ce
        WHERE ce.user_id = p_user AND ce.course_id = c.id AND ce.learning_cycle = e.learning_cycle) THEN 'certificate'
    WHEN c.sequential AND EXISTS(
        SELECT 1 FROM lessons nx JOIN modules nm ON nm.id = nx.module_id
        JOIN lesson_progress np ON np.lesson_id = nx.id AND np.user_id = p_user AND np.learning_cycle = e.learning_cycle
        WHERE nm.course_id = c.id AND NOT nx.archived AND (nm.position, nx.position) > (m.position, l.position)) THEN 'later_lesson'
END
FROM lessons l JOIN modules m ON m.id = l.module_id JOIN courses c ON c.id = m.course_id
JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user
WHERE l.id = p_lesson;
$$;

-- Defesa no banco: conclusão de ciclo com certificado emitido não pode ser removida por nenhum caminho.
CREATE FUNCTION protect_certified_progress() RETURNS trigger LANGUAGE plpgsql
SET search_path = saai, pg_temp AS $$
BEGIN
    IF EXISTS(SELECT 1 FROM certificates ce JOIN modules m ON m.course_id = ce.course_id
        JOIN lessons l ON l.module_id = m.id
        WHERE l.id = OLD.lesson_id AND ce.user_id = OLD.user_id AND ce.learning_cycle = OLD.learning_cycle) THEN
        RAISE EXCEPTION 'O certificado desta disciplina já foi emitido; a conclusão não pode ser desfeita.' USING ERRCODE = 'P0001';
    END IF;
    RETURN OLD;
END $$;
CREATE TRIGGER tr_progress_certified BEFORE DELETE ON lesson_progress
FOR EACH ROW EXECUTE FUNCTION protect_certified_progress();

-- Operação repetida devolve sucesso sem repetir o efeito, mesmo que a conclusão tenha sido desfeita depois.
CREATE OR REPLACE PROCEDURE sp_complete_lesson(p_user uuid, p_lesson uuid, p_operation uuid, p_cycle integer DEFAULT 1)
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE existing sync_operations%ROWTYPE; current_cycle integer;
BEGIN
    SELECT e.learning_cycle INTO current_cycle FROM enrollments e JOIN modules m ON m.course_id = e.course_id
        JOIN lessons l ON l.module_id = m.id WHERE e.user_id = p_user AND l.id = p_lesson FOR UPDATE OF e;
    IF NOT FOUND THEN RAISE EXCEPTION 'Matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    IF p_cycle <> current_cycle THEN
        RAISE EXCEPTION 'Operação pertence a um ciclo anterior. Atualize a disciplina.' USING ERRCODE = 'P0001';
    END IF;
    SELECT * INTO existing FROM sync_operations WHERE user_id = p_user AND operation_id = p_operation;
    IF FOUND THEN
        IF existing.lesson_id <> p_lesson OR existing.learning_cycle <> p_cycle OR existing.kind <> 'complete' THEN
            RAISE EXCEPTION 'Operação reutilizada com conteúdo diferente.' USING ERRCODE = 'P0001';
        END IF;
        RETURN;
    END IF;
    IF NOT EXISTS(SELECT 1 FROM users WHERE id = p_user AND active AND role = 'Student') OR NOT fn_lesson_available(p_user, p_lesson) THEN
        RAISE EXCEPTION 'Conclua a atividade anterior ou aguarde a liberação da unidade.' USING ERRCODE = 'P0001';
    END IF;
    INSERT INTO sync_operations(user_id, operation_id, lesson_id, learning_cycle, kind)
        VALUES (p_user, p_operation, p_lesson, p_cycle, 'complete');
    INSERT INTO lesson_progress(user_id, lesson_id, learning_cycle) VALUES (p_user, p_lesson, p_cycle)
        ON CONFLICT (user_id, lesson_id, learning_cycle) DO NOTHING;
END $$;

-- Desfaz a conclusão no ciclo atual. Executa como proprietário porque a conta da API não tem DELETE em
-- lesson_progress; a conclusão removida fica registrada em lesson_completion_reversals e na auditoria.
CREATE PROCEDURE sp_undo_lesson_completion(p_user uuid, p_lesson uuid, p_operation uuid, p_cycle integer)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE existing sync_operations%ROWTYPE; current_cycle integer; blocker text;
BEGIN
    SELECT e.learning_cycle INTO current_cycle FROM enrollments e JOIN modules m ON m.course_id = e.course_id
        JOIN lessons l ON l.module_id = m.id
        WHERE e.user_id = p_user AND l.id = p_lesson AND NOT l.archived FOR UPDATE OF e;
    IF NOT FOUND THEN RAISE EXCEPTION 'Atividade indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    IF NOT EXISTS(SELECT 1 FROM users WHERE id = p_user AND active AND role = 'Student') THEN
        RAISE EXCEPTION 'Apenas alunos ativos podem desfazer conclusões.' USING ERRCODE = 'P0001';
    END IF;
    IF p_cycle <> current_cycle THEN
        RAISE EXCEPTION 'Operação pertence a um ciclo anterior. Atualize a disciplina.' USING ERRCODE = 'P0001';
    END IF;
    SELECT * INTO existing FROM sync_operations WHERE user_id = p_user AND operation_id = p_operation;
    IF FOUND THEN
        IF existing.lesson_id <> p_lesson OR existing.learning_cycle <> p_cycle OR existing.kind <> 'undo' THEN
            RAISE EXCEPTION 'Operação reutilizada com conteúdo diferente.' USING ERRCODE = 'P0001';
        END IF;
        RETURN;
    END IF;
    blocker := fn_undo_blocker(p_user, p_lesson);
    IF blocker = 'certificate' THEN
        RAISE EXCEPTION 'O certificado desta disciplina já foi emitido; a conclusão não pode ser desfeita.' USING ERRCODE = 'P0001';
    ELSIF blocker = 'later_lesson' THEN
        RAISE EXCEPTION 'Desfaça primeiro a última atividade concluída desta disciplina.' USING ERRCODE = 'P0001';
    END IF;
    INSERT INTO sync_operations(user_id, operation_id, lesson_id, learning_cycle, kind)
        VALUES (p_user, p_operation, p_lesson, p_cycle, 'undo');
    IF blocker IS NULL THEN
        INSERT INTO lesson_completion_reversals(user_id, lesson_id, learning_cycle, completed_at, operation_id)
        SELECT user_id, lesson_id, learning_cycle, completed_at, p_operation FROM lesson_progress
        WHERE user_id = p_user AND lesson_id = p_lesson AND learning_cycle = p_cycle;
        DELETE FROM lesson_progress WHERE user_id = p_user AND lesson_id = p_lesson AND learning_cycle = p_cycle;
    END IF;
END $$;

GRANT SELECT, INSERT, UPDATE, DELETE ON email_domains TO educatech_app;
GRANT SELECT ON lesson_completion_reversals TO educatech_app;
REVOKE EXECUTE ON ALL FUNCTIONS IN SCHEMA saai FROM PUBLIC;
REVOKE EXECUTE ON ALL PROCEDURES IN SCHEMA saai FROM PUBLIC;
GRANT EXECUTE ON ALL FUNCTIONS IN SCHEMA saai TO educatech_app;
GRANT EXECUTE ON ALL PROCEDURES IN SCHEMA saai TO educatech_app;
INSERT INTO schema_versions(version) VALUES (8);
COMMIT;
