-- Cadastro privado do titular, sem conta ou relação com histórico acadêmico.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE TABLE dependents (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id uuid NOT NULL REFERENCES users(id),
    name varchar(120),
    relationship varchar(80),
    archived boolean NOT NULL DEFAULT false,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    updated_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    removed_at timestamptz,
    CHECK ((removed_at IS NULL AND name IS NOT NULL AND length(trim(name)) > 0)
        OR (removed_at IS NOT NULL AND name IS NULL AND relationship IS NULL AND archived)),
    CHECK (relationship IS NULL OR length(trim(relationship)) > 0)
);
CREATE INDEX ix_dependents_owner ON dependents(owner_id,created_at,id);

CREATE FUNCTION protect_dependent() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF TG_OP = 'DELETE' THEN RAISE EXCEPTION 'Cadastros são arquivados, não apagados.' USING ERRCODE = 'P0001'; END IF;
    IF TG_OP = 'UPDATE' THEN
        IF NEW.id IS DISTINCT FROM OLD.id OR NEW.owner_id IS DISTINCT FROM OLD.owner_id OR NEW.created_at IS DISTINCT FROM OLD.created_at THEN
            RAISE EXCEPTION 'A identidade e o titular são imutáveis.' USING ERRCODE = 'P0001'; END IF;
        IF OLD.removed_at IS NOT NULL THEN RAISE EXCEPTION 'Dados pessoais já removidos.' USING ERRCODE = 'P0001'; END IF;
        IF NEW.removed_at IS NOT NULL THEN
            IF NOT EXISTS(SELECT 1 FROM users WHERE id=OLD.owner_id AND anonymized_at IS NOT NULL)
                OR NEW.name IS NOT NULL OR NEW.relationship IS NOT NULL OR NOT NEW.archived THEN
                RAISE EXCEPTION 'Remoção exclusiva da exclusão da conta.' USING ERRCODE = 'P0001'; END IF;
        ELSIF OLD.archived THEN
            RAISE EXCEPTION 'Dependente arquivado não pode ser editado.' USING ERRCODE = 'P0001';
        END IF;
    ELSIF NEW.archived OR NEW.removed_at IS NOT NULL THEN
        RAISE EXCEPTION 'Novo cadastro deve estar ativo.' USING ERRCODE = 'P0001';
    END IF;
    IF NEW.removed_at IS NULL THEN
        PERFORM 1 FROM users WHERE id=NEW.owner_id AND active AND anonymized_at IS NULL FOR SHARE;
        IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    END IF;
    NEW.updated_at := clock_timestamp();
    RETURN NEW;
END $$;
CREATE TRIGGER tr_dependents_protect BEFORE INSERT OR UPDATE OR DELETE ON dependents FOR EACH ROW EXECUTE FUNCTION protect_dependent();

-- Projeção explícita: nomes e parentesco nunca entram na auditoria.
CREATE FUNCTION audit_dependent() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE before_data jsonb; after_data jsonb;
BEGIN
    IF TG_OP = 'UPDATE' THEN
        before_data := jsonb_build_object('id',OLD.id,'owner_id',OLD.owner_id,'archived',OLD.archived,
            'created_at',OLD.created_at,'updated_at',OLD.updated_at,'removed_at',OLD.removed_at);
    END IF;
    after_data := jsonb_build_object('id',NEW.id,'owner_id',NEW.owner_id,'archived',NEW.archived,
        'created_at',NEW.created_at,'updated_at',NEW.updated_at,'removed_at',NEW.removed_at);
    INSERT INTO audit_log(actor_id,table_name,record_id,action,old_data,new_data)
        VALUES(nullif(current_setting('app.actor_id',true),'')::uuid,'dependents',NEW.id::text,TG_OP,before_data,after_data);
    RETURN NEW;
END $$;
CREATE TRIGGER tr_dependents_audit AFTER INSERT OR UPDATE ON dependents FOR EACH ROW EXECUTE FUNCTION audit_dependent();

CREATE FUNCTION remove_owner_dependents() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF OLD.anonymized_at IS NULL AND NEW.anonymized_at IS NOT NULL THEN
        UPDATE dependents SET name=NULL,relationship=NULL,archived=true,removed_at=clock_timestamp()
            WHERE owner_id=NEW.id AND removed_at IS NULL;
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_users_remove_dependents AFTER UPDATE OF anonymized_at ON users FOR EACH ROW EXECUTE FUNCTION remove_owner_dependents();

CREATE FUNCTION fn_personal_dependents(p_owner uuid)
RETURNS TABLE(id uuid,name varchar,relationship varchar,archived boolean,created_at timestamptz,updated_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = saai, pg_temp AS $$
    SELECT d.id,d.name,d.relationship,d.archived,d.created_at,d.updated_at FROM dependents d
    JOIN users u ON u.id=d.owner_id AND u.active AND u.anonymized_at IS NULL
    WHERE d.owner_id=p_owner AND d.removed_at IS NULL;
$$;

CREATE PROCEDURE sp_dependent_create(p_owner uuid,p_name text,p_relationship text,INOUT p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM set_config('app.actor_id',p_owner::text,true);
    PERFORM 1 FROM users WHERE id=p_owner AND active AND anonymized_at IS NULL FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    p_name := trim(regexp_replace(p_name,'\s+',' ','g'));
    p_relationship := nullif(trim(regexp_replace(p_relationship,'\s+',' ','g')),'');
    IF p_name IS NULL OR length(p_name) NOT BETWEEN 1 AND 120 OR length(p_relationship)>80 THEN
        RAISE EXCEPTION 'Dados do dependente inválidos.' USING ERRCODE = '23514'; END IF;
    INSERT INTO dependents(owner_id,name,relationship) VALUES(p_owner,p_name,p_relationship) RETURNING id INTO p_id;
END $$;

CREATE PROCEDURE sp_dependent_update(p_owner uuid,p_id uuid,p_name text,p_relationship text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target dependents%ROWTYPE;
BEGIN
    PERFORM set_config('app.actor_id',p_owner::text,true);
    PERFORM 1 FROM users WHERE id=p_owner AND active AND anonymized_at IS NULL FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM dependents WHERE id=p_id AND owner_id=p_owner AND removed_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Dependente não encontrado.' USING ERRCODE = 'ET404'; END IF;
    IF target.archived THEN RAISE EXCEPTION 'Dependente arquivado não pode ser editado.' USING ERRCODE = 'P0001'; END IF;
    p_name := trim(regexp_replace(p_name,'\s+',' ','g'));
    p_relationship := nullif(trim(regexp_replace(p_relationship,'\s+',' ','g')),'');
    IF p_name IS NULL OR length(p_name) NOT BETWEEN 1 AND 120 OR length(p_relationship)>80 THEN
        RAISE EXCEPTION 'Dados do dependente inválidos.' USING ERRCODE = '23514'; END IF;
    UPDATE dependents SET name=p_name,relationship=p_relationship WHERE id=target.id;
END $$;

CREATE PROCEDURE sp_dependent_archive(p_owner uuid,p_id uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target dependents%ROWTYPE;
BEGIN
    PERFORM set_config('app.actor_id',p_owner::text,true);
    PERFORM 1 FROM users WHERE id=p_owner AND active AND anonymized_at IS NULL FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM dependents WHERE id=p_id AND owner_id=p_owner AND removed_at IS NULL FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Dependente não encontrado.' USING ERRCODE = 'ET404'; END IF;
    IF NOT target.archived THEN UPDATE dependents SET archived=true WHERE id=target.id; END IF;
END $$;

REVOKE ALL ON dependents FROM PUBLIC,educatech_app;
REVOKE EXECUTE ON FUNCTION protect_dependent(),audit_dependent(),remove_owner_dependents(),fn_personal_dependents(uuid) FROM PUBLIC,educatech_app;
REVOKE EXECUTE ON PROCEDURE sp_dependent_create(uuid,text,text,uuid),sp_dependent_update(uuid,uuid,text,text),sp_dependent_archive(uuid,uuid) FROM PUBLIC,educatech_app;
GRANT EXECUTE ON FUNCTION fn_personal_dependents(uuid) TO educatech_app;
GRANT EXECUTE ON PROCEDURE sp_dependent_create(uuid,text,text,uuid),sp_dependent_update(uuid,uuid,text,text),sp_dependent_archive(uuid,uuid) TO educatech_app;
INSERT INTO schema_versions(version) VALUES(21);
COMMIT;
