-- Confirmação de e-mail opcional para alunos (decisão do responsável, 01/12/2026): o aluno entra sem confirmar o
-- e-mail e a confirmação passa a ser exigida só para emitir certificado. Ao se cadastrar, o aluno recebe um lembrete
-- interno; alunos já cadastrados e nunca confirmados recebem o mesmo lembrete. Contas institucionais não mudam
-- (aprovação + confirmação continuam obrigatórias para entrar, regra aplicada na API). Nada é apagado.
BEGIN;
SET LOCAL search_path = saai, public;

-- ===== Novo tipo de notificação: lembretes da própria conta =====
-- O CHECK da 014 é inline e sem nome explícito; o PostgreSQL o nomeia notifications_kind_check.
ALTER TABLE notifications DROP CONSTRAINT notifications_kind_check,
    ADD CONSTRAINT notifications_kind_check
        CHECK (kind IN ('notice','forum_reply','grade','certificate','calendar','account'));

-- ===== Lembrete no cadastro =====
-- Só alunos ativos: contas institucionais pendentes continuam dependendo da confirmação para entrar.
CREATE FUNCTION notify_email_confirmation() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.role = 'Student' AND NEW.active AND NEW.anonymized_at IS NULL THEN
        INSERT INTO notifications(user_id, kind, title, body, link)
        VALUES (NEW.id, 'account', 'Confirme seu e-mail',
            'Você já pode estudar. Confirme o e-mail pelo link que enviamos para poder emitir certificados.', '#perfil');
    END IF;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_users_email_reminder AFTER INSERT ON users FOR EACH ROW
WHEN (NEW.email_confirmed_at IS NULL) EXECUTE FUNCTION notify_email_confirmation();

-- Backfill aprovado: alunos já cadastrados e nunca confirmados recebem o mesmo lembrete (sem repetir um não lido).
INSERT INTO notifications(user_id, kind, title, body, link)
SELECT u.id, 'account', 'Confirme seu e-mail',
    'Você já pode estudar. Confirme o e-mail pelo link que enviamos para poder emitir certificados.', '#perfil'
FROM users u
WHERE u.role = 'Student' AND u.active AND u.anonymized_at IS NULL AND u.email_confirmed_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM notifications n WHERE n.user_id = u.id AND n.kind = 'account' AND n.read_at IS NULL);

-- ===== Certificado exige e-mail confirmado =====
-- Mesmo corpo da 005; a única mudança é a condição u.email_confirmed_at IS NOT NULL.
CREATE OR REPLACE FUNCTION try_issue_certificate(p_user uuid,p_course uuid) RETURNS void LANGUAGE plpgsql SECURITY DEFINER
SET search_path=saai,pg_temp AS $$
BEGIN
    INSERT INTO certificates(user_id,course_id,learning_cycle,student_name,course_title,workload_hours)
    SELECT ep.user_id,ep.course_id,ep.learning_cycle,u.name,c.title,c.workload_hours
    FROM v_enrollment_progress ep JOIN users u ON u.id=ep.user_id JOIN courses c ON c.id=ep.course_id
    WHERE ep.user_id=p_user AND ep.course_id=p_course AND ep.total_lessons>0 AND ep.progress=100
    AND u.email_confirmed_at IS NOT NULL
    AND (coalesce((SELECT adj.score>=70 FROM academic_adjustments adj WHERE adj.user_id=p_user AND adj.course_id=p_course ORDER BY adj.created_at DESC,adj.id LIMIT 1),
        NOT EXISTS(SELECT 1 FROM assessments a WHERE a.course_id=p_course AND NOT EXISTS(
            SELECT 1 FROM attempts t WHERE t.assessment_id=a.id AND t.user_id=p_user AND t.score>=70))))
    ON CONFLICT(user_id,course_id,learning_cycle) DO NOTHING;
END $$;

-- ===== Ao confirmar o e-mail (link de confirmação ou redefinição de senha) =====
-- O lembrete é marcado como lido e os certificados já conquistados são emitidos (o trigger da 014 avisa o aluno).
CREATE FUNCTION on_email_confirmed() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
DECLARE course uuid;
BEGIN
    UPDATE notifications SET read_at = clock_timestamp()
    WHERE user_id = NEW.id AND kind = 'account' AND read_at IS NULL;
    FOR course IN SELECT e.course_id FROM enrollments e WHERE e.user_id = NEW.id AND e.cancelled_at IS NULL LOOP
        PERFORM try_issue_certificate(NEW.id, course);
    END LOOP;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_users_email_confirmed AFTER UPDATE OF email_confirmed_at ON users FOR EACH ROW
WHEN (OLD.email_confirmed_at IS NULL AND NEW.email_confirmed_at IS NOT NULL) EXECUTE FUNCTION on_email_confirmed();

REVOKE EXECUTE ON FUNCTION notify_email_confirmation(), on_email_confirmed() FROM PUBLIC;
INSERT INTO schema_versions(version) VALUES (25);
COMMIT;
