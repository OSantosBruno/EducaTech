-- Cancelamento preserva identidade, ciclo, progresso, notas, rascunhos e certificados.
BEGIN;
SET LOCAL search_path = saai, public;

ALTER TABLE enrollments ADD COLUMN cancelled_at timestamptz;
CREATE TABLE enrollment_changes (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    enrollment_id uuid NOT NULL REFERENCES enrollments(id),
    kind varchar(12) NOT NULL CHECK(kind IN ('cancelled','reactivated')),
    occurred_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    actor_id uuid NOT NULL REFERENCES users(id)
);
CREATE INDEX ix_enrollment_changes_history ON enrollment_changes(enrollment_id,occurred_at,id);
CREATE TRIGGER tr_enrollment_changes_immutable BEFORE UPDATE OR DELETE ON enrollment_changes FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_enrollment_changes_audit AFTER INSERT ON enrollment_changes FOR EACH ROW EXECUTE FUNCTION audit_change();

CREATE FUNCTION fn_active_enrollment(p_user uuid,p_course uuid) RETURNS boolean
LANGUAGE sql STABLE SET search_path = saai, pg_temp AS $$
SELECT EXISTS(SELECT 1 FROM enrollments e JOIN users u ON u.id=e.user_id AND u.active AND u.role='Student'
    WHERE e.user_id=p_user AND e.course_id=p_course AND e.cancelled_at IS NULL);
$$;

CREATE FUNCTION protect_enrollment() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.id IS DISTINCT FROM OLD.id OR NEW.user_id IS DISTINCT FROM OLD.user_id
        OR NEW.course_id IS DISTINCT FROM OLD.course_id OR NEW.enrolled_at IS DISTINCT FROM OLD.enrolled_at THEN
        RAISE EXCEPTION 'A identidade e a data da matrícula são imutáveis.' USING ERRCODE = 'P0001'; END IF;
    IF NEW.cancelled_at IS DISTINCT FROM OLD.cancelled_at AND NEW.learning_cycle IS DISTINCT FROM OLD.learning_cycle
        OR OLD.cancelled_at IS NOT NULL AND NEW.learning_cycle IS DISTINCT FROM OLD.learning_cycle THEN
        RAISE EXCEPTION 'Matrícula cancelada não permite reiniciar o ciclo.' USING ERRCODE = 'P0001'; END IF;
    IF OLD.cancelled_at IS NOT NULL AND NEW.cancelled_at IS NOT NULL AND NEW.cancelled_at IS DISTINCT FROM OLD.cancelled_at THEN
        RAISE EXCEPTION 'A data do cancelamento é imutável.' USING ERRCODE = 'P0001'; END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_enrollment_protect BEFORE UPDATE ON enrollments FOR EACH ROW EXECUTE FUNCTION protect_enrollment();
CREATE TRIGGER tr_enrollment_no_delete BEFORE DELETE ON enrollments FOR EACH ROW EXECUTE FUNCTION protect_history();

CREATE FUNCTION record_enrollment_change() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.cancelled_at IS DISTINCT FROM OLD.cancelled_at THEN
        INSERT INTO enrollment_changes(enrollment_id,kind,actor_id)
        VALUES(NEW.id,CASE WHEN NEW.cancelled_at IS NULL THEN 'reactivated' ELSE 'cancelled' END,
            nullif(current_setting('app.actor_id',true),'')::uuid);
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_enrollment_changes AFTER UPDATE OF cancelled_at ON enrollments FOR EACH ROW EXECUTE FUNCTION record_enrollment_change();

CREATE OR REPLACE PROCEDURE sp_enroll(p_user uuid,p_course uuid) LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM set_config('app.actor_id',p_user::text,true);
    PERFORM 1 FROM users WHERE id=p_user AND active AND role='Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Somente alunos ativos podem se matricular.' USING ERRCODE = 'P0001'; END IF;
    PERFORM 1 FROM courses WHERE id=p_course AND published FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Curso não disponível.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO enrollments(user_id,course_id) VALUES(p_user,p_course) ON CONFLICT(user_id,course_id) DO NOTHING;
    UPDATE enrollments SET cancelled_at=NULL WHERE user_id=p_user AND course_id=p_course AND cancelled_at IS NOT NULL;
END $$;

CREATE PROCEDURE sp_cancel_enrollment(p_actor uuid,p_user uuid,p_course uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target enrollments%ROWTYPE;
BEGIN
    PERFORM set_config('app.actor_id',p_actor::text,true);
    -- Usuários antes de disciplina -> todas as turmas ordenadas -> matrícula -> membros/sessões.
    -- A trava exclusiva do aluno é a mesma de iniciar/enviar avaliação e impede correção concorrente.
    PERFORM 1 FROM users WHERE id IN (p_actor,p_user) ORDER BY id FOR UPDATE;
    IF NOT EXISTS(SELECT 1 FROM users WHERE id=p_actor AND active
        AND (role IN ('Coordinator','Admin') OR (role='Student' AND id=p_user))) THEN
        RAISE EXCEPTION 'Seu perfil não permite cancelar esta matrícula.' USING ERRCODE = 'ET403'; END IF;
    PERFORM 1 FROM courses WHERE id=p_course FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Matrícula não encontrada.' USING ERRCODE = 'ET404'; END IF;
    PERFORM 1 FROM cohorts WHERE course_id=p_course ORDER BY id FOR UPDATE;
    SELECT * INTO target FROM enrollments WHERE user_id=p_user AND course_id=p_course FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Matrícula não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF target.cancelled_at IS NOT NULL THEN RETURN; END IF;
    UPDATE enrollments SET cancelled_at=clock_timestamp() WHERE id=target.id;
    -- Exceção terminal: também encerra episódios de turmas arquivadas, sem editar a turma ou reabrir vínculos.
    UPDATE cohort_members membership SET left_at=clock_timestamp() FROM cohorts h
        WHERE h.id=membership.cohort_id AND h.course_id=p_course AND membership.user_id=p_user AND membership.left_at IS NULL;
    UPDATE assessment_sessions SET closed_at=clock_timestamp()
        WHERE user_id=p_user AND closed_at IS NULL AND assessment_id IN(SELECT id FROM assessments WHERE course_id=p_course);
END $$;

CREATE OR REPLACE PROCEDURE sp_restart_course(p_user uuid,p_course uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active AND role='Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aluno indisponível.' USING ERRCODE = 'P0001'; END IF;
    PERFORM 1 FROM courses WHERE id=p_course FOR UPDATE;
    UPDATE enrollments SET learning_cycle=learning_cycle+1 WHERE user_id=p_user AND course_id=p_course AND cancelled_at IS NULL;
    IF NOT FOUND THEN RAISE EXCEPTION 'Matrícula ativa não encontrada.' USING ERRCODE = 'P0001'; END IF;
    UPDATE assessment_sessions SET closed_at=clock_timestamp() WHERE user_id=p_user AND closed_at IS NULL
        AND assessment_id IN(SELECT id FROM assessments WHERE course_id=p_course);
END $$;


CREATE OR REPLACE FUNCTION fn_lesson_available(p_user uuid,p_lesson uuid) RETURNS boolean LANGUAGE sql STABLE
SET search_path=saai,pg_temp AS $$
SELECT EXISTS(SELECT 1 FROM lessons l JOIN modules m ON m.id=l.module_id JOIN courses c ON c.id=m.course_id
JOIN enrollments e ON e.course_id=c.id AND e.user_id=p_user AND e.cancelled_at IS NULL
WHERE l.id=p_lesson AND NOT l.archived AND c.published AND (m.available_from IS NULL OR m.available_from<=now())
AND (NOT c.sequential OR NOT EXISTS(
    SELECT 1 FROM lessons prior JOIN modules pm ON pm.id=prior.module_id
    WHERE pm.course_id=c.id AND NOT prior.archived AND (pm.position,prior.position)<(m.position,l.position)
    AND NOT EXISTS(SELECT 1 FROM lesson_progress p WHERE p.user_id=p_user AND p.lesson_id=prior.id AND p.learning_cycle=e.learning_cycle))));
$$;

CREATE OR REPLACE VIEW v_enrollment_progress AS
SELECT e.id,e.user_id,e.course_id,c.title AS course_title,
       count(l.id)::integer AS total_lessons,count(p.lesson_id)::integer AS completed_lessons,
       CASE WHEN count(l.id)=0 THEN 0::numeric ELSE round(100.0*count(p.lesson_id)/count(l.id),2) END AS progress,
       e.learning_cycle,e.cancelled_at
FROM enrollments e JOIN courses c ON c.id=e.course_id
LEFT JOIN modules m ON m.course_id=e.course_id LEFT JOIN lessons l ON l.module_id=m.id AND NOT l.archived
LEFT JOIN lesson_progress p ON p.lesson_id=l.id AND p.user_id=e.user_id AND p.learning_cycle=e.learning_cycle
GROUP BY e.id,e.user_id,e.course_id,c.title,e.learning_cycle;

CREATE OR REPLACE FUNCTION fn_management_report(p_limit integer DEFAULT 50,p_offset integer DEFAULT 0)
RETURNS TABLE(course_id uuid,course_title varchar,students bigint,average_progress numeric,average_score numeric)
LANGUAGE sql STABLE SET search_path = saai, pg_temp AS $$
WITH selected AS (SELECT id,title FROM courses ORDER BY title,id LIMIT least(greatest(p_limit,1),100) OFFSET greatest(p_offset,0)),
progress AS (
    SELECT ep.course_id,count(*) AS students,avg(ep.progress) AS average_progress
    FROM v_enrollment_progress ep JOIN selected s ON s.id=ep.course_id WHERE ep.cancelled_at IS NULL GROUP BY ep.course_id
), grades AS (
    SELECT a.course_id,avg(t.score) AS average_score FROM assessments a
    JOIN selected s ON s.id=a.course_id JOIN attempts t ON t.assessment_id=a.id WHERE fn_active_enrollment(t.user_id,a.course_id) GROUP BY a.course_id
)
SELECT s.id,s.title,coalesce(p.students,0),round(coalesce(p.average_progress,0),2),round(g.average_score,2)
FROM selected s LEFT JOIN progress p ON p.course_id=s.id LEFT JOIN grades g ON g.course_id=s.id ORDER BY s.title,s.id;
$$;

CREATE OR REPLACE FUNCTION fn_management_report(p_user uuid,p_limit integer,p_offset integer)
RETURNS TABLE(course_id uuid,course_title varchar,students bigint,average_progress numeric,average_score numeric)
LANGUAGE sql STABLE SET search_path=saai,pg_temp AS $$
WITH selected AS (
    SELECT id,title FROM courses WHERE fn_can_manage_course(p_user,id)
    ORDER BY title,id LIMIT least(greatest(p_limit,1),100) OFFSET greatest(p_offset,0)
), progress AS (
    SELECT ep.course_id,count(*) AS students,avg(ep.progress) AS average_progress
    FROM v_enrollment_progress ep JOIN selected s ON s.id=ep.course_id WHERE ep.cancelled_at IS NULL GROUP BY ep.course_id
), grades AS (
    SELECT a.course_id,avg(t.score) AS average_score FROM assessments a
    JOIN selected s ON s.id=a.course_id JOIN attempts t ON t.assessment_id=a.id WHERE fn_active_enrollment(t.user_id,a.course_id) GROUP BY a.course_id
)
SELECT s.id,s.title,coalesce(p.students,0),round(coalesce(p.average_progress,0),2),round(g.average_score,2)
FROM selected s LEFT JOIN progress p ON p.course_id=s.id LEFT JOIN grades g ON g.course_id=s.id ORDER BY s.title,s.id;
$$;

CREATE OR REPLACE PROCEDURE sp_complete_lesson(p_user uuid, p_lesson uuid, p_operation uuid, p_cycle integer DEFAULT 1)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE existing sync_operations%ROWTYPE; current_cycle integer;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active AND role='Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aluno indisponível.' USING ERRCODE = 'P0001'; END IF;
    SELECT e.learning_cycle INTO current_cycle FROM enrollments e JOIN modules m ON m.course_id = e.course_id
        JOIN lessons l ON l.module_id = m.id WHERE e.user_id = p_user AND e.cancelled_at IS NULL AND l.id = p_lesson FOR UPDATE OF e;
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

CREATE OR REPLACE PROCEDURE sp_undo_lesson_completion(p_user uuid, p_lesson uuid, p_operation uuid, p_cycle integer)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE existing sync_operations%ROWTYPE; current_cycle integer; blocker text;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active AND role='Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aluno indisponível.' USING ERRCODE = 'P0001'; END IF;
    SELECT e.learning_cycle INTO current_cycle FROM enrollments e JOIN modules m ON m.course_id = e.course_id
        JOIN lessons l ON l.module_id = m.id
        WHERE e.user_id = p_user AND e.cancelled_at IS NULL AND l.id = p_lesson AND NOT l.archived FOR UPDATE OF e;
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

CREATE OR REPLACE FUNCTION fn_start_assessment(p_user uuid, p_assessment uuid) RETURNS assessment_sessions LANGUAGE plpgsql
SET search_path = saai, pg_temp AS $$
DECLARE result assessment_sessions%ROWTYPE; duration integer; draw integer; available integer; allowed integer; used integer;
BEGIN
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Apenas alunos ativos podem iniciar avaliação.' USING ERRCODE = 'P0001'; END IF;
    SELECT a.time_limit_minutes, a.draw_count, a.max_attempts INTO duration, draw, allowed FROM assessments a JOIN courses c ON c.id = a.course_id AND c.published
        JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user AND e.cancelled_at IS NULL WHERE a.id = p_assessment
        AND (a.prerequisite_lesson_id IS NULL OR EXISTS(SELECT 1 FROM lessons l WHERE l.id = a.prerequisite_lesson_id AND l.archived)
            OR EXISTS(SELECT 1 FROM lesson_progress p WHERE p.user_id = p_user AND p.lesson_id = a.prerequisite_lesson_id AND p.learning_cycle = e.learning_cycle));
    IF NOT FOUND THEN RAISE EXCEPTION 'Avaliação indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    SELECT * INTO result FROM assessment_sessions WHERE user_id = p_user AND assessment_id = p_assessment AND closed_at IS NULL;
    IF FOUND THEN RETURN result; END IF;
    SELECT count(*) INTO used FROM attempts WHERE user_id = p_user AND assessment_id = p_assessment;
    IF used >= allowed THEN
        RAISE EXCEPTION 'Você já usou as % tentativas desta avaliação. Vale a maior nota obtida.', allowed USING ERRCODE = 'P0001';
    END IF;
    SELECT count(*) INTO available FROM questions WHERE assessment_id = p_assessment AND NOT archived;
    IF available = 0 THEN RAISE EXCEPTION 'Esta avaliação ainda não tem questões ativas.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO assessment_sessions(user_id, assessment_id, deadline)
    VALUES (p_user, p_assessment, clock_timestamp() + make_interval(mins => duration)) RETURNING * INTO result;
    INSERT INTO assessment_session_questions(session_id, question_id, position)
    SELECT result.id, picked.id, row_number() OVER (ORDER BY picked.position)
    FROM (SELECT id, position FROM questions WHERE assessment_id = p_assessment AND NOT archived
          ORDER BY random() LIMIT least(coalesce(draw, available), available)) picked;
    RETURN result;
END $$;

CREATE OR REPLACE PROCEDURE sp_submit_timed_assessment(p_user uuid, p_assessment uuid, p_operation uuid, p_answers jsonb, p_session uuid, INOUT p_attempt uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE session assessment_sessions%ROWTYPE; effective jsonb; canonical jsonb; fingerprint text; previous attempts%ROWTYPE; total integer; valid integer; correct integer;
BEGIN
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aluno indisponível.' USING ERRCODE = 'P0001'; END IF;
    IF NOT EXISTS(SELECT 1 FROM assessments a WHERE a.id=p_assessment AND fn_active_enrollment(p_user,a.course_id)) THEN
        RAISE EXCEPTION 'Matrícula ativa não encontrada.' USING ERRCODE = 'P0001'; END IF;
    SELECT * INTO previous FROM attempts WHERE user_id = p_user AND operation_id = p_operation;
    IF FOUND THEN
        SELECT jsonb_agg(x ORDER BY x->>'questionId') INTO canonical FROM jsonb_array_elements(p_answers) x;
        fingerprint := encode(sha256(convert_to(coalesce(canonical, '[]'::jsonb)::text, 'UTF8')), 'hex');
        IF previous.assessment_id <> p_assessment OR (previous.request_hash <> fingerprint AND NOT EXISTS(
            SELECT 1 FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND attempt_id = previous.id AND submitted_request_hash = fingerprint)) THEN
            RAISE EXCEPTION 'Operação reutilizada com respostas diferentes.' USING ERRCODE = 'P0001'; END IF;
        IF p_session IS NOT NULL AND NOT EXISTS(SELECT 1 FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND assessment_id = p_assessment AND attempt_id = previous.id) THEN
            RAISE EXCEPTION 'Sessão não corresponde à tentativa.' USING ERRCODE = 'P0001'; END IF;
        p_attempt := previous.id; RETURN;
    END IF;
    IF NOT EXISTS(SELECT 1 FROM assessments a JOIN courses c ON c.id = a.course_id AND c.published
        JOIN enrollments e ON e.course_id = c.id AND e.user_id = p_user AND e.cancelled_at IS NULL WHERE a.id = p_assessment) THEN
        RAISE EXCEPTION 'Avaliação indisponível ou matrícula inexistente.' USING ERRCODE = 'P0001'; END IF;
    IF p_session IS NULL THEN session := fn_start_assessment(p_user, p_assessment);
    ELSE SELECT * INTO session FROM assessment_sessions WHERE id = p_session AND user_id = p_user AND assessment_id = p_assessment FOR UPDATE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Sessão de avaliação inválida.' USING ERRCODE = 'P0001'; END IF;
    END IF;
    IF session.closed_at IS NOT NULL THEN RAISE EXCEPTION 'Esta sessão já foi enviada.' USING ERRCODE = 'P0001'; END IF;
    IF clock_timestamp() > session.deadline THEN
        SELECT coalesce(jsonb_agg(jsonb_build_object('questionId', question_id, 'optionId', option_id)), '[]'::jsonb) INTO effective
        FROM assessment_drafts WHERE session_id = session.id;
    ELSE effective := p_answers; END IF;
    IF jsonb_typeof(effective) <> 'array' OR jsonb_array_length(effective) > 50 THEN RAISE EXCEPTION 'Respostas inválidas.' USING ERRCODE = 'P0001'; END IF;
    IF clock_timestamp() <= session.deadline AND jsonb_array_length(effective) = 0 THEN
        RAISE EXCEPTION 'Responda ao menos uma questão antes de enviar.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*) INTO total FROM assessment_session_questions WHERE session_id = session.id;
    IF total = 0 OR jsonb_array_length(effective) > total OR jsonb_array_length(effective) <> (SELECT count(DISTINCT x->>'questionId') FROM jsonb_array_elements(effective) x) THEN
        RAISE EXCEPTION 'Questões duplicadas ou quantidade inválida.' USING ERRCODE = 'P0001'; END IF;
    SELECT count(*), count(*) FILTER (WHERE o.is_correct) INTO valid, correct
    FROM jsonb_array_elements(effective) x
    JOIN assessment_session_questions sq ON sq.session_id = session.id AND sq.question_id = (x->>'questionId')::uuid
    JOIN question_options o ON o.id = (x->>'optionId')::uuid AND o.question_id = sq.question_id;
    IF valid <> jsonb_array_length(effective) THEN
        RAISE EXCEPTION 'Questão não sorteada para esta sessão ou alternativa de outra questão.' USING ERRCODE = 'P0001'; END IF;
    SELECT coalesce(jsonb_agg(x ORDER BY x->>'questionId'), '[]'::jsonb) INTO canonical FROM jsonb_array_elements(effective) x;
    fingerprint := encode(sha256(convert_to(canonical::text, 'UTF8')), 'hex');
    INSERT INTO attempts(user_id, assessment_id, operation_id, request_hash, score)
        VALUES (p_user, p_assessment, p_operation, fingerprint, round(100.0 * correct / total, 2)) RETURNING id INTO p_attempt;
    INSERT INTO answers(attempt_id, question_id, option_id)
        SELECT p_attempt, (x->>'questionId')::uuid, (x->>'optionId')::uuid FROM jsonb_array_elements(effective) x;
    SELECT coalesce(jsonb_agg(x ORDER BY x->>'questionId'), '[]'::jsonb) INTO canonical FROM jsonb_array_elements(p_answers) x;
    UPDATE assessment_sessions SET closed_at = clock_timestamp(), attempt_id = p_attempt,
        submitted_request_hash = encode(sha256(convert_to(canonical::text, 'UTF8')), 'hex') WHERE id = session.id;
END $$;

CREATE OR REPLACE FUNCTION fn_attachment_lesson_access(p_actor uuid, p_lesson uuid) RETURNS boolean
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE actor_role text; course uuid; published boolean; lesson_archived boolean;
BEGIN
    SELECT role INTO actor_role FROM users WHERE id = p_actor AND active;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT c.id,c.published,l.archived INTO course,published,lesson_archived
        FROM lessons l JOIN modules m ON m.id = l.module_id JOIN courses c ON c.id = m.course_id WHERE l.id = p_lesson;
    IF NOT FOUND THEN RAISE EXCEPTION 'Atividade não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF fn_can_manage_course(p_actor,course) THEN RETURN true; END IF;
    IF actor_role <> 'Student' THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF lesson_archived THEN RAISE EXCEPTION 'Atividade não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT published OR NOT EXISTS(SELECT 1 FROM enrollments WHERE user_id = p_actor AND course_id = course AND cancelled_at IS NULL)
        OR NOT fn_lesson_available(p_actor,p_lesson) THEN
        RAISE EXCEPTION 'Atividade indisponível ou matrícula inexistente.' USING ERRCODE = 'ET403';
    END IF;
    RETURN false;
END $$;

CREATE OR REPLACE FUNCTION protect_cohort_member() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    -- O mesmo lock é usado por edição, arquivo e associação; nenhuma inclusão ultrapassa o arquivamento.
    SELECT * INTO target FROM cohorts WHERE id = NEW.cohort_id FOR UPDATE;
    IF target.id IS NULL THEN
        RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404';
    END IF;
    IF target.archived AND NOT (TG_OP = 'UPDATE' AND OLD.left_at IS NULL AND NEW.left_at IS NOT NULL
        AND EXISTS(SELECT 1 FROM enrollments e WHERE e.user_id=OLD.user_id AND e.course_id=target.course_id AND e.cancelled_at IS NOT NULL)) THEN
        RAISE EXCEPTION 'Turma arquivada não aceita alterações de participantes.' USING ERRCODE = 'P0001';
    END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW.id IS DISTINCT FROM OLD.id OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
            OR NEW.user_id IS DISTINCT FROM OLD.user_id OR NEW.joined_at IS DISTINCT FROM OLD.joined_at
            OR OLD.left_at IS NOT NULL OR NEW.left_at IS NULL THEN
            RAISE EXCEPTION 'O histórico de participação é imutável.' USING ERRCODE = 'P0001';
        END IF;
    ELSE
        IF NEW.left_at IS NOT NULL THEN
            RAISE EXCEPTION 'Novo vínculo deve estar ativo.' USING ERRCODE = 'P0001';
        END IF;
        PERFORM 1 FROM users WHERE id = NEW.user_id AND active AND role = 'Student' FOR SHARE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'Somente alunos ativos matriculados na disciplina podem participar.' USING ERRCODE = 'P0001';
        END IF;
        PERFORM 1 FROM enrollments WHERE user_id = NEW.user_id AND course_id = target.course_id AND cancelled_at IS NULL FOR SHARE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'O aluno precisa estar matriculado na disciplina.' USING ERRCODE = 'P0001';
        END IF;
    END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE PROCEDURE sp_cohort_add_member(p_actor uuid, p_id uuid, p_user uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE; course uuid;
BEGIN
    PERFORM 1 FROM users WHERE id IN (p_actor,p_user) ORDER BY id FOR SHARE;
    SELECT course_id INTO course FROM cohorts WHERE id=p_id;
    PERFORM 1 FROM courses WHERE id=course FOR SHARE;
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM cohorts WHERE id = p_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT fn_can_manage_course(p_actor, target.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF target.archived THEN RAISE EXCEPTION 'Turma arquivada não aceita alterações de participantes.' USING ERRCODE = 'P0001'; END IF;
    PERFORM 1 FROM users WHERE id = p_user AND active AND role = 'Student' FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Somente alunos ativos matriculados na disciplina podem participar.' USING ERRCODE = 'P0001';
    END IF;
    PERFORM 1 FROM enrollments WHERE user_id = p_user AND course_id = target.course_id AND cancelled_at IS NULL FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'O aluno precisa estar matriculado na disciplina.' USING ERRCODE = 'P0001'; END IF;
    IF NOT EXISTS (SELECT 1 FROM cohort_members WHERE cohort_id = p_id AND user_id = p_user AND left_at IS NULL) THEN
        INSERT INTO cohort_members(cohort_id, user_id) VALUES (p_id, p_user);
    END IF;
END $$;

CREATE OR REPLACE FUNCTION fn_forum_member(p_user uuid, p_course uuid) RETURNS boolean LANGUAGE sql STABLE
SET search_path = saai, pg_temp AS $$
SELECT fn_can_manage_course(p_user, p_course) OR EXISTS(
    SELECT 1 FROM users u JOIN enrollments e ON e.user_id = u.id JOIN courses c ON c.id = e.course_id
    WHERE u.id = p_user AND u.active AND e.cancelled_at IS NULL AND c.id = p_course AND c.published);
$$;

CREATE OR REPLACE PROCEDURE sp_forum_create_topic(p_user uuid, p_course uuid, p_title text, p_body text, INOUT p_topic uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    IF NOT fn_forum_member(p_user, p_course) THEN
        RAISE EXCEPTION 'Matricule-se na disciplina para participar do fórum.' USING ERRCODE = 'ET403'; END IF;
    INSERT INTO forum_topics(course_id, author_id, title) VALUES (p_course, p_user, trim(p_title)) RETURNING id INTO p_topic;
    INSERT INTO forum_posts(topic_id, author_id, body) VALUES (p_topic, p_user, trim(p_body));
END $$;

CREATE OR REPLACE PROCEDURE sp_forum_reply(p_user uuid, p_topic uuid, p_body text, INOUT p_post uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE topic forum_topics%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO topic FROM forum_topics WHERE id = p_topic FOR UPDATE;
    IF NOT FOUND OR NOT fn_forum_member(p_user, topic.course_id) THEN
        RAISE EXCEPTION 'Tópico indisponível.' USING ERRCODE = 'ET404'; END IF;
    IF topic.hidden_at IS NOT NULL THEN
        RAISE EXCEPTION 'Este tópico foi ocultado e não aceita respostas.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO forum_posts(topic_id, author_id, body) VALUES (p_topic, p_user, trim(p_body)) RETURNING id INTO p_post;
    UPDATE forum_topics SET last_post_at = clock_timestamp() WHERE id = p_topic;
END $$;

CREATE OR REPLACE PROCEDURE sp_forum_edit_post(p_user uuid, p_post uuid, p_body text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE post forum_posts%ROWTYPE; course uuid;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO post FROM forum_posts WHERE id = p_post FOR UPDATE;
    SELECT t.course_id INTO course FROM forum_topics t WHERE t.id = post.topic_id;
    IF post.id IS NULL OR NOT fn_forum_member(p_user, course) THEN
        RAISE EXCEPTION 'Mensagem indisponível.' USING ERRCODE = 'ET404'; END IF;
    IF post.author_id <> p_user THEN
        RAISE EXCEPTION 'Só o autor pode editar a mensagem.' USING ERRCODE = 'ET403'; END IF;
    IF post.hidden_at IS NOT NULL THEN
        RAISE EXCEPTION 'Mensagem ocultada não pode ser editada.' USING ERRCODE = 'P0001'; END IF;
    IF clock_timestamp() > post.created_at + interval '15 minutes' THEN
        RAISE EXCEPTION 'O prazo de 15 minutos para editar terminou.' USING ERRCODE = 'P0001'; END IF;
    UPDATE forum_posts SET body = trim(p_body), edited_at = clock_timestamp() WHERE id = p_post;
END $$;

CREATE OR REPLACE PROCEDURE sp_forum_hide_post(p_user uuid, p_post uuid, p_reason text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE post forum_posts%ROWTYPE; course uuid; staff boolean;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO post FROM forum_posts WHERE id = p_post FOR UPDATE;
    SELECT t.course_id INTO course FROM forum_topics t WHERE t.id = post.topic_id;
    IF post.id IS NULL OR NOT fn_forum_member(p_user, course) THEN
        RAISE EXCEPTION 'Mensagem indisponível.' USING ERRCODE = 'ET404'; END IF;
    IF post.hidden_at IS NOT NULL THEN
        RAISE EXCEPTION 'Esta mensagem já está oculta.' USING ERRCODE = 'P0001'; END IF;
    staff := fn_can_manage_course(p_user, course);
    IF post.author_id <> p_user AND NOT staff THEN
        RAISE EXCEPTION 'Só o autor ou a equipe da disciplina podem ocultar a mensagem.' USING ERRCODE = 'ET403'; END IF;
    IF post.author_id <> p_user AND coalesce(trim(p_reason), '') = '' THEN
        RAISE EXCEPTION 'Informe o motivo para ocultar a mensagem.' USING ERRCODE = 'P0001'; END IF;
    UPDATE forum_posts SET hidden_at = clock_timestamp(), hidden_by = p_user, hidden_reason = nullif(trim(p_reason), '')
    WHERE id = p_post;
END $$;

CREATE OR REPLACE PROCEDURE sp_forum_hide_topic(p_user uuid, p_topic uuid, p_reason text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE topic forum_topics%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO topic FROM forum_topics WHERE id = p_topic FOR UPDATE;
    IF NOT FOUND OR NOT fn_forum_member(p_user, topic.course_id) THEN
        RAISE EXCEPTION 'Tópico indisponível.' USING ERRCODE = 'ET404'; END IF;
    IF topic.hidden_at IS NOT NULL THEN
        RAISE EXCEPTION 'Este tópico já está oculto.' USING ERRCODE = 'P0001'; END IF;
    IF topic.author_id <> p_user AND NOT fn_can_manage_course(p_user, topic.course_id) THEN
        RAISE EXCEPTION 'Só o autor ou a equipe da disciplina podem ocultar o tópico.' USING ERRCODE = 'ET403'; END IF;
    IF topic.author_id <> p_user AND coalesce(trim(p_reason), '') = '' THEN
        RAISE EXCEPTION 'Informe o motivo para ocultar o tópico.' USING ERRCODE = 'P0001'; END IF;
    UPDATE forum_topics SET hidden_at = clock_timestamp(), hidden_by = p_user, hidden_reason = nullif(trim(p_reason), '')
    WHERE id = p_topic;
END $$;

-- Defesa das escritas diretas: o histórico não vira uma autorização acadêmica ativa.
CREATE OR REPLACE FUNCTION require_enrollment() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id=NEW.user_id AND active AND role='Student' FOR SHARE;
    IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM lessons l JOIN modules m ON m.id=l.module_id
        WHERE l.id=NEW.lesson_id AND fn_active_enrollment(NEW.user_id,m.course_id)) THEN
        RAISE EXCEPTION 'Matrícula ativa não encontrada.' USING ERRCODE = 'P0001'; END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE FUNCTION protect_certified_progress() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id=OLD.user_id AND active AND role='Student' FOR SHARE;
    IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM lessons l JOIN modules m ON m.id=l.module_id
        WHERE l.id=OLD.lesson_id AND fn_active_enrollment(OLD.user_id,m.course_id)) THEN
        RAISE EXCEPTION 'Matrícula ativa não encontrada.' USING ERRCODE = 'P0001'; END IF;
    IF EXISTS(SELECT 1 FROM certificates ce JOIN modules m ON m.course_id=ce.course_id JOIN lessons l ON l.module_id=m.id
        WHERE l.id=OLD.lesson_id AND ce.user_id=OLD.user_id AND ce.learning_cycle=OLD.learning_cycle) THEN
        RAISE EXCEPTION 'O certificado desta disciplina já foi emitido; a conclusão não pode ser desfeita.' USING ERRCODE = 'P0001'; END IF;
    RETURN OLD;
END $$;

CREATE FUNCTION require_active_assessment() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF TG_TABLE_NAME='assessment_sessions' AND TG_OP='UPDATE' THEN
        IF NEW.id IS DISTINCT FROM OLD.id OR NEW.user_id IS DISTINCT FROM OLD.user_id
            OR NEW.assessment_id IS DISTINCT FROM OLD.assessment_id OR NEW.started_at IS DISTINCT FROM OLD.started_at
            OR OLD.closed_at IS NOT NULL THEN
            RAISE EXCEPTION 'A identidade e as sessões encerradas são imutáveis.' USING ERRCODE = 'P0001'; END IF;
        -- Cancelar/reiniciar encerra a sessão sem criar tentativa nem modificar rascunhos.
        IF NEW.closed_at IS NOT NULL AND NEW.attempt_id IS NULL THEN RETURN NEW; END IF;
    END IF;
    PERFORM 1 FROM users WHERE id=NEW.user_id AND active AND role='Student' FOR UPDATE;
    IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM assessments a WHERE a.id=NEW.assessment_id
        AND fn_active_enrollment(NEW.user_id,a.course_id)) THEN
        RAISE EXCEPTION 'Matrícula ativa não encontrada.' USING ERRCODE = 'P0001'; END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_assessment_sessions_active BEFORE INSERT OR UPDATE ON assessment_sessions FOR EACH ROW EXECUTE FUNCTION require_active_assessment();
CREATE TRIGGER tr_attempts_active BEFORE INSERT ON attempts FOR EACH ROW EXECUTE FUNCTION require_active_assessment();

CREATE OR REPLACE FUNCTION require_drawn_question() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM assessment_sessions s JOIN assessments a ON a.id=s.assessment_id
        WHERE s.id=NEW.session_id AND s.closed_at IS NULL AND s.deadline>clock_timestamp()
            AND fn_active_enrollment(s.user_id,a.course_id)) THEN
        RAISE EXCEPTION 'Tempo encerrado ou sessão indisponível.' USING ERRCODE = 'P0001'; END IF;
    IF NOT EXISTS(SELECT 1 FROM assessment_session_questions WHERE session_id=NEW.session_id AND question_id=NEW.question_id) THEN
        RAISE EXCEPTION 'Questão não sorteada para esta sessão.' USING ERRCODE = 'P0001'; END IF;
    RETURN NEW;
END $$;

CREATE OR REPLACE PROCEDURE sp_diary_attendance(p_actor uuid, p_id uuid, p_records jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF p_records IS NULL OR jsonb_typeof(p_records) <> 'array' THEN
        RAISE EXCEPTION 'Envie uma lista de registros de chamada.' USING ERRCODE = '23514';
    END IF;
    IF jsonb_array_length(p_records) NOT BETWEEN 1 AND 100 OR EXISTS(
        SELECT 1 FROM jsonb_array_elements(p_records) entry WHERE jsonb_typeof(entry) <> 'object') THEN
        RAISE EXCEPTION 'Envie entre 1 e 100 registros de chamada.' USING ERRCODE = '23514';
    END IF;
    IF EXISTS(SELECT 1 FROM jsonb_array_elements(p_records) entry WHERE
        entry - ARRAY['userId','present','reason']::text[] <> '{}'::jsonb
        OR jsonb_typeof(entry->'userId') IS DISTINCT FROM 'string'
        OR jsonb_typeof(entry->'present') IS DISTINCT FROM 'boolean'
        OR jsonb_typeof(entry->'reason') IS DISTINCT FROM 'string'
        OR length(trim(entry->>'reason')) NOT BETWEEN 5 AND 500) THEN
        RAISE EXCEPTION 'Informe somente aluno, presença explícita e justificativa de 5 a 500 caracteres.' USING ERRCODE = '23514';
    END IF;
    IF (SELECT count(DISTINCT (entry->>'userId')::uuid) FROM jsonb_array_elements(p_records) entry) <> jsonb_array_length(p_records)
        OR EXISTS(SELECT 1 FROM jsonb_array_elements(p_records) entry WHERE (entry->>'userId')::uuid = '00000000-0000-0000-0000-000000000000'::uuid) THEN
        RAISE EXCEPTION 'Informe alunos válidos sem duplicatas.' USING ERRCODE = '23514';
    END IF;
    -- A chamada também compartilha a ordem usuário -> disciplina -> turma -> aula com cancelamento.
    PERFORM 1 FROM users WHERE id=p_actor OR id IN (
        SELECT (entry->>'userId')::uuid FROM jsonb_array_elements(p_records) entry) ORDER BY id FOR SHARE;
    PERFORM 1 FROM courses WHERE id=(SELECT h.course_id FROM class_meetings m JOIN cohorts h ON h.id=m.cohort_id WHERE m.id=p_id) FOR SHARE;
    PERFORM fn_diary_lock_meeting(p_actor,p_id);
    -- Um único INSERT set-based, dentro da transação da chamada. Qualquer falha de item/trigger
    -- aborta a instrução inteira (inclusive auditoria); não há commits parciais nem UPDATE do histórico.
    INSERT INTO class_attendance_records(meeting_id, user_id, present, reason, created_by)
        SELECT p_id, x."userId", x.present, trim(x.reason), p_actor
        FROM jsonb_to_recordset(p_records) AS x("userId" uuid, present boolean, reason text)
        ORDER BY x."userId";
END $$;

REVOKE INSERT,UPDATE,DELETE ON enrollments,enrollment_changes FROM educatech_app;
GRANT SELECT ON enrollment_changes TO educatech_app;
REVOKE EXECUTE ON FUNCTION fn_active_enrollment(uuid,uuid),protect_enrollment(),record_enrollment_change(),require_active_assessment() FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_cancel_enrollment(uuid,uuid,uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fn_active_enrollment(uuid,uuid) TO educatech_app;
GRANT EXECUTE ON PROCEDURE sp_cancel_enrollment(uuid,uuid,uuid) TO educatech_app;
INSERT INTO schema_versions(version) VALUES(20);
COMMIT;
