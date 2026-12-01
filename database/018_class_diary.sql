-- Diário independente da frequência/notas manuais; correções de chamada sempre acrescentam registros.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE TABLE class_meetings (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cohort_id uuid NOT NULL REFERENCES cohorts(id),
    starts_at timestamptz NOT NULL CHECK (isfinite(starts_at)),
    title varchar(160) NOT NULL CHECK (length(trim(title)) > 0),
    content varchar(4000) NOT NULL CHECK (length(trim(content)) > 0),
    archived boolean NOT NULL DEFAULT false,
    created_by uuid NOT NULL REFERENCES users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX ix_class_meetings_cohort ON class_meetings(cohort_id, starts_at, id);
CREATE INDEX ix_class_meetings_author ON class_meetings(created_by, created_at, id);

CREATE TABLE class_attendance_records (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    meeting_id uuid NOT NULL REFERENCES class_meetings(id),
    user_id uuid NOT NULL REFERENCES users(id),
    present boolean NOT NULL,
    reason varchar(500) NOT NULL CHECK (length(trim(reason)) BETWEEN 5 AND 500),
    created_by uuid NOT NULL REFERENCES users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX ix_class_attendance_latest ON class_attendance_records(meeting_id, user_id, created_at DESC, id DESC);
CREATE INDEX ix_class_attendance_user ON class_attendance_records(user_id, created_at, id);

CREATE FUNCTION protect_class_meeting() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    SELECT * INTO target FROM cohorts WHERE id = NEW.cohort_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF target.archived THEN RAISE EXCEPTION 'Turma arquivada não aceita alterações de aulas.' USING ERRCODE = 'P0001'; END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW.id IS DISTINCT FROM OLD.id OR NEW.cohort_id IS DISTINCT FROM OLD.cohort_id
            OR NEW.created_by IS DISTINCT FROM OLD.created_by OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
            RAISE EXCEPTION 'A identidade, a turma e a autoria da aula são imutáveis.' USING ERRCODE = 'P0001';
        END IF;
        IF OLD.archived THEN RAISE EXCEPTION 'Aula arquivada não pode ser alterada.' USING ERRCODE = 'P0001'; END IF;
        IF NEW.starts_at IS DISTINCT FROM OLD.starts_at AND EXISTS(
            SELECT 1 FROM class_attendance_records WHERE meeting_id = OLD.id) THEN
            RAISE EXCEPTION 'A data da aula não pode mudar após o registro de chamada.' USING ERRCODE = 'P0001';
        END IF;
        NEW.updated_at := clock_timestamp();
    ELSE
        PERFORM 1 FROM users WHERE id = NEW.created_by AND active FOR SHARE;
        IF NOT FOUND OR NOT fn_can_manage_course(NEW.created_by, target.course_id) THEN
            RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
        END IF;
        IF NEW.archived THEN RAISE EXCEPTION 'Uma nova aula deve estar ativa.' USING ERRCODE = 'P0001'; END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_class_meetings_protect BEFORE INSERT OR UPDATE ON class_meetings FOR EACH ROW EXECUTE FUNCTION protect_class_meeting();
CREATE TRIGGER tr_class_meetings_no_delete BEFORE DELETE ON class_meetings FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_class_meetings_audit AFTER INSERT OR UPDATE ON class_meetings FOR EACH ROW EXECUTE FUNCTION audit_change();

CREATE FUNCTION require_class_attendance() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE target class_meetings%ROWTYPE; target_cohort cohorts%ROWTYPE; cohort uuid;
BEGIN
    SELECT cohort_id INTO cohort FROM class_meetings WHERE id = NEW.meeting_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aula não encontrada.' USING ERRCODE = 'ET404'; END IF;
    -- Arquivo, alteração, vínculos e chamada compartilham a ordem turma -> aula.
    SELECT * INTO target_cohort FROM cohorts WHERE id = cohort FOR UPDATE;
    SELECT * INTO target FROM class_meetings WHERE id = NEW.meeting_id FOR UPDATE;
    IF target_cohort.archived OR target.archived THEN
        RAISE EXCEPTION 'Turma ou aula arquivada não aceita chamada.' USING ERRCODE = 'P0001';
    END IF;
    PERFORM 1 FROM users WHERE id = NEW.created_by AND active FOR SHARE;
    IF NOT FOUND OR NOT fn_can_manage_course(NEW.created_by, target_cohort.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF target.starts_at > clock_timestamp() THEN
        RAISE EXCEPTION 'A chamada só pode ser registrada após o horário da aula.' USING ERRCODE = 'P0001';
    END IF;
    -- Um ex-participante só recebe correção de lançamento já existente nesta mesma aula.
    IF NOT EXISTS(SELECT 1 FROM class_attendance_records WHERE meeting_id = NEW.meeting_id AND user_id = NEW.user_id) THEN
        PERFORM 1 FROM users WHERE id = NEW.user_id AND active AND role = 'Student' FOR SHARE;
        IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM cohort_members
            WHERE cohort_id = cohort AND user_id = NEW.user_id AND left_at IS NULL) THEN
            RAISE EXCEPTION 'O aluno deve participar atualmente da turma para receber a primeira chamada.' USING ERRCODE = 'P0001';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_class_attendance_require BEFORE INSERT ON class_attendance_records FOR EACH ROW EXECUTE FUNCTION require_class_attendance();
CREATE TRIGGER tr_class_attendance_immutable BEFORE UPDATE OR DELETE ON class_attendance_records FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_class_attendance_audit AFTER INSERT ON class_attendance_records FOR EACH ROW EXECUTE FUNCTION audit_change();

-- Helper interno: trava a turma antes da aula e revalida o ator ativo e seu vínculo de disciplina.
CREATE FUNCTION fn_diary_lock_meeting(p_actor uuid, p_id uuid) RETURNS class_meetings
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target class_meetings%ROWTYPE; cohort uuid; course uuid;
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT cohort_id INTO cohort FROM class_meetings WHERE id = p_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Aula não encontrada.' USING ERRCODE = 'ET404'; END IF;
    SELECT course_id INTO course FROM cohorts WHERE id = cohort FOR UPDATE;
    SELECT * INTO target FROM class_meetings WHERE id = p_id FOR UPDATE;
    IF NOT fn_can_manage_course(p_actor, course) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    RETURN target;
END $$;

CREATE PROCEDURE sp_diary_create(p_actor uuid, p_cohort uuid, p_starts_at timestamptz, p_title text, p_content text, INOUT p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM cohorts WHERE id = p_cohort FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT fn_can_manage_course(p_actor, target.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    INSERT INTO class_meetings(cohort_id, starts_at, title, content, created_by)
        VALUES (p_cohort, p_starts_at, trim(p_title), trim(p_content), p_actor) RETURNING id INTO p_id;
END $$;

CREATE PROCEDURE sp_diary_update(p_actor uuid, p_id uuid, p_starts_at timestamptz, p_title text, p_content text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM fn_diary_lock_meeting(p_actor, p_id);
    UPDATE class_meetings SET starts_at = p_starts_at, title = trim(p_title), content = trim(p_content) WHERE id = p_id;
END $$;

CREATE PROCEDURE sp_diary_archive(p_actor uuid, p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target class_meetings%ROWTYPE;
BEGIN
    target := fn_diary_lock_meeting(p_actor, p_id);
    IF NOT target.archived THEN UPDATE class_meetings SET archived = true WHERE id = p_id; END IF;
END $$;

CREATE PROCEDURE sp_diary_attendance(p_actor uuid, p_id uuid, p_records jsonb)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM fn_diary_lock_meeting(p_actor, p_id);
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
    -- Um único INSERT set-based, dentro da transação da chamada. Qualquer falha de item/trigger
    -- aborta a instrução inteira (inclusive auditoria); não há commits parciais nem UPDATE do histórico.
    INSERT INTO class_attendance_records(meeting_id, user_id, present, reason, created_by)
        SELECT p_id, x."userId", x.present, trim(x.reason), p_actor
        FROM jsonb_to_recordset(p_records) AS x("userId" uuid, present boolean, reason text)
        ORDER BY x."userId";
END $$;

REVOKE ALL ON class_meetings, class_attendance_records FROM PUBLIC, educatech_app;
GRANT SELECT ON class_meetings, class_attendance_records TO educatech_app;
REVOKE EXECUTE ON FUNCTION protect_class_meeting(), require_class_attendance(), fn_diary_lock_meeting(uuid, uuid) FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_diary_create(uuid, uuid, timestamptz, text, text, uuid),
    sp_diary_update(uuid, uuid, timestamptz, text, text), sp_diary_archive(uuid, uuid), sp_diary_attendance(uuid, uuid, jsonb) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_diary_create(uuid, uuid, timestamptz, text, text, uuid),
    sp_diary_update(uuid, uuid, timestamptz, text, text), sp_diary_archive(uuid, uuid), sp_diary_attendance(uuid, uuid, jsonb) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (18);
COMMIT;
