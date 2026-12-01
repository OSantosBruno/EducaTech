-- Turmas pertencem a uma disciplina; vínculos são episódios preservados, sem novas matrículas automáticas.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE TABLE cohorts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id uuid NOT NULL REFERENCES courses(id),
    title varchar(160) NOT NULL CHECK (length(trim(title)) > 0),
    description varchar(2000) NOT NULL DEFAULT '',
    archived boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE UNIQUE INDEX ux_cohorts_course_title ON cohorts(course_id, lower(trim(title))) WHERE NOT archived;
CREATE INDEX ix_cohorts_course ON cohorts(course_id, title, id);

CREATE TABLE cohort_members (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    cohort_id uuid NOT NULL REFERENCES cohorts(id),
    user_id uuid NOT NULL REFERENCES users(id),
    joined_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    left_at timestamptz,
    CHECK (left_at IS NULL OR left_at >= joined_at)
);
CREATE UNIQUE INDEX ux_cohort_members_current ON cohort_members(cohort_id, user_id) WHERE left_at IS NULL;
CREATE INDEX ix_cohort_members_roster ON cohort_members(cohort_id, user_id, joined_at DESC, id DESC);
CREATE INDEX ix_cohort_members_user ON cohort_members(user_id, joined_at, id);

CREATE FUNCTION protect_cohort() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.id IS DISTINCT FROM OLD.id OR NEW.course_id IS DISTINCT FROM OLD.course_id
        OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
        RAISE EXCEPTION 'A disciplina e a identidade da turma são imutáveis.' USING ERRCODE = 'P0001';
    END IF;
    IF OLD.archived THEN
        RAISE EXCEPTION 'Turma arquivada não pode ser alterada.' USING ERRCODE = 'P0001';
    END IF;
    NEW.updated_at := clock_timestamp();
    RETURN NEW;
END $$;
CREATE TRIGGER tr_cohorts_protect BEFORE UPDATE ON cohorts FOR EACH ROW EXECUTE FUNCTION protect_cohort();
CREATE TRIGGER tr_cohorts_no_delete BEFORE DELETE ON cohorts FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_cohorts_audit AFTER INSERT OR UPDATE ON cohorts FOR EACH ROW EXECUTE FUNCTION audit_change();

CREATE FUNCTION protect_cohort_member() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    -- O mesmo lock é usado por edição, arquivo e associação; nenhuma inclusão ultrapassa o arquivamento.
    SELECT * INTO target FROM cohorts WHERE id = NEW.cohort_id FOR UPDATE;
    IF target.id IS NULL THEN
        RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404';
    END IF;
    IF target.archived THEN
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
        PERFORM 1 FROM enrollments WHERE user_id = NEW.user_id AND course_id = target.course_id FOR SHARE;
        IF NOT FOUND THEN
            RAISE EXCEPTION 'O aluno precisa estar matriculado na disciplina.' USING ERRCODE = 'P0001';
        END IF;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_cohort_members_protect BEFORE INSERT OR UPDATE ON cohort_members FOR EACH ROW EXECUTE FUNCTION protect_cohort_member();
CREATE TRIGGER tr_cohort_members_no_delete BEFORE DELETE ON cohort_members FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_cohort_members_audit AFTER INSERT OR UPDATE ON cohort_members FOR EACH ROW EXECUTE FUNCTION audit_change();

CREATE PROCEDURE sp_cohort_create(p_actor uuid, p_course uuid, p_title text, p_description text, INOUT p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND OR NOT fn_can_manage_course(p_actor, p_course) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    PERFORM 1 FROM courses WHERE id = p_course FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Disciplina não encontrada.' USING ERRCODE = 'ET404'; END IF;
    INSERT INTO cohorts(course_id, title, description) VALUES (p_course, trim(p_title), trim(p_description)) RETURNING id INTO p_id;
END $$;

CREATE PROCEDURE sp_cohort_update(p_actor uuid, p_id uuid, p_title text, p_description text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM cohorts WHERE id = p_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT fn_can_manage_course(p_actor, target.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF target.archived THEN RAISE EXCEPTION 'Turma arquivada não pode ser alterada.' USING ERRCODE = 'P0001'; END IF;
    UPDATE cohorts SET title = trim(p_title), description = trim(p_description) WHERE id = p_id;
END $$;

CREATE PROCEDURE sp_cohort_archive(p_actor uuid, p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM cohorts WHERE id = p_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT fn_can_manage_course(p_actor, target.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF NOT target.archived THEN UPDATE cohorts SET archived = true WHERE id = p_id; END IF;
END $$;

CREATE PROCEDURE sp_cohort_add_member(p_actor uuid, p_id uuid, p_user uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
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
    PERFORM 1 FROM enrollments WHERE user_id = p_user AND course_id = target.course_id FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'O aluno precisa estar matriculado na disciplina.' USING ERRCODE = 'P0001'; END IF;
    IF NOT EXISTS (SELECT 1 FROM cohort_members WHERE cohort_id = p_id AND user_id = p_user AND left_at IS NULL) THEN
        INSERT INTO cohort_members(cohort_id, user_id) VALUES (p_id, p_user);
    END IF;
END $$;

CREATE PROCEDURE sp_cohort_remove_member(p_actor uuid, p_id uuid, p_user uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target cohorts%ROWTYPE;
BEGIN
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM cohorts WHERE id = p_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Turma não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT fn_can_manage_course(p_actor, target.course_id) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF target.archived THEN RAISE EXCEPTION 'Turma arquivada não aceita alterações de participantes.' USING ERRCODE = 'P0001'; END IF;
    UPDATE cohort_members SET left_at = clock_timestamp() WHERE cohort_id = p_id AND user_id = p_user AND left_at IS NULL;
END $$;

GRANT SELECT ON cohorts, cohort_members TO educatech_app;
REVOKE EXECUTE ON FUNCTION protect_cohort(), protect_cohort_member() FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_cohort_create(uuid, uuid, text, text, uuid), sp_cohort_update(uuid, uuid, text, text),
    sp_cohort_archive(uuid, uuid), sp_cohort_add_member(uuid, uuid, uuid), sp_cohort_remove_member(uuid, uuid, uuid) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_cohort_create(uuid, uuid, text, text, uuid), sp_cohort_update(uuid, uuid, text, text),
    sp_cohort_archive(uuid, uuid), sp_cohort_add_member(uuid, uuid, uuid), sp_cohort_remove_member(uuid, uuid, uuid) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (17);
COMMIT;
