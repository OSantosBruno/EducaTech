-- Materiais institucionais: metadados separados do bytea, sem nomes/conteúdo na auditoria.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE TABLE lesson_attachments (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    lesson_id uuid NOT NULL REFERENCES lessons(id),
    file_name varchar(180) NOT NULL CHECK (
        length(file_name) BETWEEN 5 AND 180 AND right(file_name, 4) = '.pdf'
        AND position('/' IN file_name) = 0 AND position(chr(92) IN file_name) = 0
        AND file_name !~ '[[:cntrl:]]' AND file_name !~ U&'[\202A-\202E\2066-\2069\200E\200F]'),
    byte_length integer NOT NULL CHECK (byte_length BETWEEN 1 AND 10485760),
    created_by uuid NOT NULL REFERENCES users(id),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    archived boolean NOT NULL DEFAULT false
);
CREATE INDEX ix_lesson_attachments_lesson ON lesson_attachments(lesson_id, created_at DESC, id);
CREATE INDEX ix_lesson_attachments_author ON lesson_attachments(created_by, created_at, id);

CREATE TABLE lesson_attachment_files (
    attachment_id uuid PRIMARY KEY REFERENCES lesson_attachments(id),
    content bytea NOT NULL
);

-- Mesmo snapshot do download: não existe caminho de leitura de bytea sem autorização.
CREATE FUNCTION fn_attachment_lesson_access(p_actor uuid, p_lesson uuid) RETURNS boolean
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
    IF NOT published OR NOT EXISTS(SELECT 1 FROM enrollments WHERE user_id = p_actor AND course_id = course)
        OR NOT fn_lesson_available(p_actor,p_lesson) THEN
        RAISE EXCEPTION 'Atividade indisponível ou matrícula inexistente.' USING ERRCODE = 'ET403';
    END IF;
    RETURN false;
END $$;

-- Ordem única de escrita: disciplina -> atividade -> anexo; revalida ator ativo e vínculo após as travas.
CREATE FUNCTION fn_attachment_lock_lesson(p_actor uuid, p_lesson uuid, p_allow_archived boolean) RETURNS lessons
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target lessons%ROWTYPE; course uuid;
BEGIN
    SELECT m.course_id INTO course FROM lessons l JOIN modules m ON m.id = l.module_id WHERE l.id = p_lesson;
    IF NOT FOUND THEN RAISE EXCEPTION 'Atividade não encontrada.' USING ERRCODE = 'ET404'; END IF;
    PERFORM 1 FROM courses WHERE id = course FOR UPDATE;
    SELECT * INTO target FROM lessons WHERE id = p_lesson FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Atividade não encontrada.' USING ERRCODE = 'ET404'; END IF;
    IF NOT EXISTS(SELECT 1 FROM modules WHERE id = target.module_id AND course_id = course) THEN
        RAISE EXCEPTION 'Operação concorrente. Tente novamente.' USING ERRCODE = '40001';
    END IF;
    PERFORM 1 FROM users WHERE id = p_actor AND active FOR SHARE;
    IF NOT FOUND OR NOT fn_can_manage_course(p_actor,course) THEN
        RAISE EXCEPTION 'Sem permissão para gerenciar esta disciplina.' USING ERRCODE = 'ET403';
    END IF;
    IF target.archived AND NOT p_allow_archived THEN
        RAISE EXCEPTION 'Atividade arquivada não aceita novos materiais.' USING ERRCODE = 'P0001';
    END IF;
    RETURN target;
END $$;

CREATE FUNCTION protect_lesson_attachment() RETURNS trigger
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        PERFORM fn_attachment_lock_lesson(NEW.created_by,NEW.lesson_id,false);
        IF NEW.archived THEN RAISE EXCEPTION 'Um novo anexo deve estar ativo.' USING ERRCODE = 'P0001'; END IF;
    ELSE
        IF NEW.id IS DISTINCT FROM OLD.id OR NEW.lesson_id IS DISTINCT FROM OLD.lesson_id
            OR NEW.file_name IS DISTINCT FROM OLD.file_name OR NEW.byte_length IS DISTINCT FROM OLD.byte_length
            OR NEW.created_by IS DISTINCT FROM OLD.created_by OR NEW.created_at IS DISTINCT FROM OLD.created_at
            OR OLD.archived OR NOT NEW.archived THEN
            RAISE EXCEPTION 'O anexo é imutável; somente seu arquivamento é permitido.' USING ERRCODE = 'P0001';
        END IF;
        PERFORM fn_attachment_lock_lesson(nullif(current_setting('app.actor_id',true),'')::uuid,NEW.lesson_id,true);
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_lesson_attachments_protect BEFORE INSERT OR UPDATE ON lesson_attachments
    FOR EACH ROW EXECUTE FUNCTION protect_lesson_attachment();
CREATE TRIGGER tr_lesson_attachments_no_delete BEFORE DELETE ON lesson_attachments
    FOR EACH ROW EXECUTE FUNCTION protect_history();

CREATE FUNCTION require_attachment_file() RETURNS trigger
LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
DECLARE expected_length integer;
BEGIN
    SELECT byte_length INTO expected_length FROM lesson_attachments WHERE id = NEW.attachment_id;
    IF NOT FOUND OR octet_length(NEW.content) <> expected_length OR expected_length NOT BETWEEN 1 AND 10485760
        OR substring(NEW.content FROM 1 FOR 5) <> decode('255044462d','hex') THEN
        RAISE EXCEPTION 'Conteúdo PDF incompatível com os metadados.' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_lesson_attachment_files_require BEFORE INSERT ON lesson_attachment_files
    FOR EACH ROW EXECUTE FUNCTION require_attachment_file();
CREATE TRIGGER tr_lesson_attachment_files_immutable BEFORE UPDATE OR DELETE ON lesson_attachment_files
    FOR EACH ROW EXECUTE FUNCTION protect_history();

-- Também impede metadados órfãos em gravações administrativas: verificação no fim da transação.
CREATE FUNCTION require_attachment_pair() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF NOT EXISTS(SELECT 1 FROM lesson_attachment_files WHERE attachment_id = NEW.id) THEN
        RAISE EXCEPTION 'O anexo exige conteúdo PDF na mesma transação.' USING ERRCODE = '23514';
    END IF;
    RETURN NEW;
END $$;
CREATE CONSTRAINT TRIGGER tr_lesson_attachment_pair AFTER INSERT ON lesson_attachments
    DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION require_attachment_pair();

-- Projeção explícita: nunca converter NEW/OLD inteiros em JSON, sobretudo na tabela de bytes.
CREATE FUNCTION audit_attachment_change() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target lesson_attachments%ROWTYPE; before_data jsonb; after_data jsonb;
BEGIN
    IF TG_TABLE_NAME = 'lesson_attachments' THEN
        target := NEW;
        IF TG_OP = 'UPDATE' THEN
            before_data := jsonb_build_object('id',OLD.id,'lesson_id',OLD.lesson_id,'byte_length',OLD.byte_length,
                'archived',OLD.archived,'created_at',OLD.created_at);
        END IF;
    ELSE
        SELECT * INTO target FROM lesson_attachments WHERE id = NEW.attachment_id;
    END IF;
    after_data := jsonb_build_object('id',target.id,'lesson_id',target.lesson_id,'byte_length',target.byte_length,
        'archived',target.archived,'created_at',target.created_at);
    INSERT INTO audit_log(actor_id,table_name,record_id,action,old_data,new_data)
        VALUES (nullif(current_setting('app.actor_id',true),'')::uuid,TG_TABLE_NAME,target.id::text,TG_OP,before_data,after_data);
    RETURN NEW;
END $$;
CREATE TRIGGER tr_lesson_attachments_audit AFTER INSERT OR UPDATE ON lesson_attachments
    FOR EACH ROW EXECUTE FUNCTION audit_attachment_change();
CREATE TRIGGER tr_lesson_attachment_files_audit AFTER INSERT ON lesson_attachment_files
    FOR EACH ROW EXECUTE FUNCTION audit_attachment_change();

CREATE PROCEDURE sp_attachment_create(p_actor uuid, p_lesson uuid, p_file_name text, p_content bytea, INOUT p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM set_config('app.actor_id',p_actor::text,true);
    -- O trigger trava e autoriza antes de persistir; ambas as tabelas pertencem à mesma transação.
    INSERT INTO lesson_attachments(id,lesson_id,file_name,byte_length,created_by)
        VALUES (p_id,p_lesson,p_file_name,octet_length(p_content),p_actor);
    INSERT INTO lesson_attachment_files(attachment_id,content) VALUES (p_id,p_content);
END $$;

CREATE PROCEDURE sp_attachment_archive(p_actor uuid, p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE lesson uuid; target lesson_attachments%ROWTYPE;
BEGIN
    SELECT lesson_id INTO lesson FROM lesson_attachments WHERE id = p_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Anexo não encontrado.' USING ERRCODE = 'ET404'; END IF;
    PERFORM fn_attachment_lock_lesson(p_actor,lesson,true);
    SELECT * INTO target FROM lesson_attachments WHERE id = p_id FOR UPDATE;
    PERFORM set_config('app.actor_id',p_actor::text,true);
    IF NOT target.archived THEN UPDATE lesson_attachments SET archived = true WHERE id = p_id; END IF;
END $$;

CREATE FUNCTION fn_attachment_content(p_actor uuid, p_id uuid) RETURNS TABLE(file_name text, content bytea)
LANGUAGE plpgsql STABLE SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target lesson_attachments%ROWTYPE; can_manage boolean;
BEGIN
    SELECT * INTO target FROM lesson_attachments WHERE id = p_id;
    IF NOT FOUND THEN RAISE EXCEPTION 'Anexo não encontrado.' USING ERRCODE = 'ET404'; END IF;
    can_manage := fn_attachment_lesson_access(p_actor,target.lesson_id);
    IF target.archived AND NOT can_manage THEN RAISE EXCEPTION 'Anexo não encontrado.' USING ERRCODE = 'ET404'; END IF;
    RETURN QUERY SELECT target.file_name::text,f.content FROM lesson_attachment_files f WHERE f.attachment_id = p_id;
END $$;

REVOKE ALL ON lesson_attachments,lesson_attachment_files FROM PUBLIC,educatech_app;
GRANT SELECT ON lesson_attachments TO educatech_app;
REVOKE EXECUTE ON FUNCTION fn_attachment_lesson_access(uuid,uuid),fn_attachment_lock_lesson(uuid,uuid,boolean),
    protect_lesson_attachment(),require_attachment_file(),require_attachment_pair(),audit_attachment_change(),
    fn_attachment_content(uuid,uuid) FROM PUBLIC,educatech_app;
REVOKE EXECUTE ON PROCEDURE sp_attachment_create(uuid,uuid,text,bytea,uuid),sp_attachment_archive(uuid,uuid) FROM PUBLIC,educatech_app;
GRANT EXECUTE ON FUNCTION fn_attachment_content(uuid,uuid) TO educatech_app;
GRANT EXECUTE ON PROCEDURE sp_attachment_create(uuid,uuid,text,bytea,uuid),sp_attachment_archive(uuid,uuid) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (19);
COMMIT;
