-- Markdown textual é opt-in; o conteúdo e os seeds existentes permanecem intactos.
BEGIN;
SET LOCAL search_path = saai, public;

ALTER TABLE lessons ADD COLUMN content_format varchar(16) NOT NULL DEFAULT 'plain'
    CHECK (content_format IN ('plain', 'markdown'));
ALTER TABLE forum_posts ADD COLUMN content_format varchar(16) NOT NULL DEFAULT 'plain'
    CHECK (content_format IN ('plain', 'markdown'));
ALTER TABLE forum_post_revisions ADD COLUMN content_format varchar(16) NOT NULL DEFAULT 'plain'
    CHECK (content_format IN ('plain', 'markdown'));

CREATE OR REPLACE FUNCTION forum_keep_revision() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.body IS DISTINCT FROM OLD.body OR NEW.content_format IS DISTINCT FROM OLD.content_format THEN
        INSERT INTO forum_post_revisions(post_id, body, content_format) VALUES (OLD.id, OLD.body, OLD.content_format);
    END IF;
    RETURN NEW;
END $$;

-- O retorno muda: recriar a função, sem liberar SELECT irrestrito no histórico.
DROP FUNCTION fn_personal_forum_revisions(uuid);
CREATE FUNCTION fn_personal_forum_revisions(p_user uuid)
RETURNS TABLE(id bigint, post_id uuid, body text, replaced_at timestamptz, content_format varchar(16))
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = saai, pg_temp AS $$
    SELECT r.id, r.post_id, r.body::text, r.replaced_at, r.content_format
    FROM saai.forum_post_revisions r
    JOIN saai.forum_posts p ON p.id = r.post_id
    WHERE p.author_id = p_user
    ORDER BY r.replaced_at, r.id;
$$;
REVOKE EXECUTE ON FUNCTION fn_personal_forum_revisions(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fn_personal_forum_revisions(uuid) TO educatech_app;

-- Corte limpo das assinaturas anteriores; todas as escritas passam a informar o formato.
DROP PROCEDURE sp_forum_create_topic(uuid, uuid, text, text, uuid);
DROP PROCEDURE sp_forum_reply(uuid, uuid, text, uuid);
DROP PROCEDURE sp_forum_edit_post(uuid, uuid, text);

CREATE PROCEDURE sp_forum_create_topic(p_user uuid, p_course uuid, p_title text, p_body text, p_content_format text, INOUT p_topic uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    PERFORM 1 FROM users WHERE id=p_user AND active FOR SHARE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Conta sem acesso.' USING ERRCODE = 'ET403'; END IF;
    IF NOT fn_forum_member(p_user, p_course) THEN
        RAISE EXCEPTION 'Matricule-se na disciplina para participar do fórum.' USING ERRCODE = 'ET403'; END IF;
    IF p_content_format IS NULL OR p_content_format NOT IN ('plain', 'markdown') THEN
        RAISE EXCEPTION 'Formato do conteúdo inválido.' USING ERRCODE = 'P0001'; END IF;
    IF p_content_format = 'plain' THEN p_body := trim(p_body); END IF;
    IF p_body IS NULL OR p_body !~ '[^[:space:]]' OR length(p_body) > 4000 THEN
        RAISE EXCEPTION 'Mensagem: informe de 1 a 4000 caracteres.' USING ERRCODE = 'P0001'; END IF;
    IF p_title IS NULL OR p_title !~ '[^[:space:]]' OR length(trim(p_title)) > 160 THEN
        RAISE EXCEPTION 'Título: informe de 1 a 160 caracteres.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO forum_topics(course_id, author_id, title) VALUES (p_course, p_user, trim(p_title)) RETURNING id INTO p_topic;
    INSERT INTO forum_posts(topic_id, author_id, body, content_format) VALUES (p_topic, p_user, p_body, p_content_format);
END $$;

CREATE PROCEDURE sp_forum_reply(p_user uuid, p_topic uuid, p_body text, p_content_format text, INOUT p_post uuid)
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
    IF p_content_format IS NULL OR p_content_format NOT IN ('plain', 'markdown') THEN
        RAISE EXCEPTION 'Formato do conteúdo inválido.' USING ERRCODE = 'P0001'; END IF;
    IF p_content_format = 'plain' THEN p_body := trim(p_body); END IF;
    IF p_body IS NULL OR p_body !~ '[^[:space:]]' OR length(p_body) > 4000 THEN
        RAISE EXCEPTION 'Mensagem: informe de 1 a 4000 caracteres.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO forum_posts(topic_id, author_id, body, content_format) VALUES (p_topic, p_user, p_body, p_content_format) RETURNING id INTO p_post;
    UPDATE forum_topics SET last_post_at = clock_timestamp() WHERE id = p_topic;
END $$;

CREATE PROCEDURE sp_forum_edit_post(p_user uuid, p_post uuid, p_body text, p_content_format text)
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
    IF p_content_format IS NULL OR p_content_format NOT IN ('plain', 'markdown') THEN
        RAISE EXCEPTION 'Formato do conteúdo inválido.' USING ERRCODE = 'P0001'; END IF;
    IF p_content_format = 'plain' THEN p_body := trim(p_body); END IF;
    IF p_body IS NULL OR p_body !~ '[^[:space:]]' OR length(p_body) > 4000 THEN
        RAISE EXCEPTION 'Mensagem: informe de 1 a 4000 caracteres.' USING ERRCODE = 'P0001'; END IF;
    UPDATE forum_posts SET body = p_body, content_format = p_content_format, edited_at = clock_timestamp() WHERE id = p_post;
END $$;

REVOKE EXECUTE ON PROCEDURE sp_forum_create_topic(uuid, uuid, text, text, text, uuid),
    sp_forum_reply(uuid, uuid, text, text, uuid), sp_forum_edit_post(uuid, uuid, text, text) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_forum_create_topic(uuid, uuid, text, text, text, uuid),
    sp_forum_reply(uuid, uuid, text, text, uuid), sp_forum_edit_post(uuid, uuid, text, text) TO educatech_app;

INSERT INTO schema_versions(version) VALUES (22);
COMMIT;
