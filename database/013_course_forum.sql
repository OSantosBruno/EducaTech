-- Fórum por disciplina (requisito do PIM III). Participam os alunos matriculados (disciplina publicada) e a equipe
-- da disciplina. Nada é apagado: mensagens e tópicos são ocultados, com autor, data e motivo registrados, e cada
-- edição guarda o texto anterior. Decisão do grupo: o autor edita por 15 minutos e oculta o que é seu a qualquer
-- momento; a equipe da disciplina oculta qualquer mensagem informando o motivo. Texto puro (sem Markdown).
BEGIN;
SET LOCAL search_path = saai, public;

CREATE TABLE forum_topics (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    course_id uuid NOT NULL REFERENCES courses(id),
    author_id uuid NOT NULL REFERENCES users(id),
    title varchar(160) NOT NULL CHECK (length(trim(title)) > 0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    last_post_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    hidden_at timestamptz,
    hidden_by uuid REFERENCES users(id),
    hidden_reason varchar(300),
    CHECK ((hidden_at IS NULL) = (hidden_by IS NULL))
);
CREATE INDEX ix_forum_topics_course ON forum_topics(course_id, last_post_at DESC, id);

CREATE TABLE forum_posts (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    topic_id uuid NOT NULL REFERENCES forum_topics(id),
    author_id uuid NOT NULL REFERENCES users(id),
    body varchar(4000) NOT NULL CHECK (length(trim(body)) > 0),
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    edited_at timestamptz,
    hidden_at timestamptz,
    hidden_by uuid REFERENCES users(id),
    hidden_reason varchar(300),
    CHECK ((hidden_at IS NULL) = (hidden_by IS NULL))
);
CREATE INDEX ix_forum_posts_topic ON forum_posts(topic_id, created_at, id);

-- Texto anterior de cada edição, imutável.
CREATE TABLE forum_post_revisions (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    post_id uuid NOT NULL REFERENCES forum_posts(id),
    body varchar(4000) NOT NULL,
    replaced_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX ix_forum_revisions_post ON forum_post_revisions(post_id);

CREATE FUNCTION forum_keep_revision() RETURNS trigger LANGUAGE plpgsql SET search_path = saai, pg_temp AS $$
BEGIN
    IF NEW.body IS DISTINCT FROM OLD.body THEN
        INSERT INTO forum_post_revisions(post_id, body) VALUES (OLD.id, OLD.body);
    END IF;
    RETURN NEW;
END $$;
CREATE TRIGGER tr_forum_posts_revision BEFORE UPDATE ON forum_posts FOR EACH ROW EXECUTE FUNCTION forum_keep_revision();
CREATE TRIGGER tr_forum_posts_no_delete BEFORE DELETE ON forum_posts FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_forum_topics_no_delete BEFORE DELETE ON forum_topics FOR EACH ROW EXECUTE FUNCTION protect_history();
CREATE TRIGGER tr_forum_revisions_immutable BEFORE UPDATE OR DELETE ON forum_post_revisions FOR EACH ROW EXECUTE FUNCTION protect_history();

-- Quem participa: equipe da disciplina, ou aluno ativo matriculado em disciplina publicada.
CREATE FUNCTION fn_forum_member(p_user uuid, p_course uuid) RETURNS boolean LANGUAGE sql STABLE
SET search_path = saai, pg_temp AS $$
SELECT fn_can_manage_course(p_user, p_course) OR EXISTS(
    SELECT 1 FROM users u JOIN enrollments e ON e.user_id = u.id JOIN courses c ON c.id = e.course_id
    WHERE u.id = p_user AND u.active AND c.id = p_course AND c.published);
$$;

CREATE PROCEDURE sp_forum_create_topic(p_user uuid, p_course uuid, p_title text, p_body text, INOUT p_topic uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF NOT fn_forum_member(p_user, p_course) THEN
        RAISE EXCEPTION 'Matricule-se na disciplina para participar do fórum.' USING ERRCODE = 'ET403'; END IF;
    INSERT INTO forum_topics(course_id, author_id, title) VALUES (p_course, p_user, trim(p_title)) RETURNING id INTO p_topic;
    INSERT INTO forum_posts(topic_id, author_id, body) VALUES (p_topic, p_user, trim(p_body));
END $$;

CREATE PROCEDURE sp_forum_reply(p_user uuid, p_topic uuid, p_body text, INOUT p_post uuid)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE topic forum_topics%ROWTYPE;
BEGIN
    SELECT * INTO topic FROM forum_topics WHERE id = p_topic FOR UPDATE;
    IF NOT FOUND OR NOT fn_forum_member(p_user, topic.course_id) THEN
        RAISE EXCEPTION 'Tópico indisponível.' USING ERRCODE = 'ET404'; END IF;
    IF topic.hidden_at IS NOT NULL THEN
        RAISE EXCEPTION 'Este tópico foi ocultado e não aceita respostas.' USING ERRCODE = 'P0001'; END IF;
    INSERT INTO forum_posts(topic_id, author_id, body) VALUES (p_topic, p_user, trim(p_body)) RETURNING id INTO p_post;
    UPDATE forum_topics SET last_post_at = clock_timestamp() WHERE id = p_topic;
END $$;

-- Só o autor, em até 15 minutos, e enquanto a mensagem estiver visível.
CREATE PROCEDURE sp_forum_edit_post(p_user uuid, p_post uuid, p_body text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE post forum_posts%ROWTYPE; course uuid;
BEGIN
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

-- Autor oculta o que é seu a qualquer momento; equipe da disciplina oculta qualquer mensagem, com motivo.
CREATE PROCEDURE sp_forum_hide_post(p_user uuid, p_post uuid, p_reason text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE post forum_posts%ROWTYPE; course uuid; staff boolean;
BEGIN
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

CREATE PROCEDURE sp_forum_hide_topic(p_user uuid, p_topic uuid, p_reason text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE topic forum_topics%ROWTYPE;
BEGIN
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

-- A aplicação só lê; toda escrita passa pelas procedures acima (que executam como proprietárias).
GRANT SELECT ON forum_topics, forum_posts TO educatech_app;
REVOKE EXECUTE ON FUNCTION fn_forum_member(uuid, uuid), forum_keep_revision() FROM PUBLIC;
REVOKE EXECUTE ON PROCEDURE sp_forum_create_topic(uuid, uuid, text, text, uuid), sp_forum_reply(uuid, uuid, text, uuid),
    sp_forum_edit_post(uuid, uuid, text), sp_forum_hide_post(uuid, uuid, text), sp_forum_hide_topic(uuid, uuid, text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fn_forum_member(uuid, uuid) TO educatech_app;
GRANT EXECUTE ON PROCEDURE sp_forum_create_topic(uuid, uuid, text, text, uuid), sp_forum_reply(uuid, uuid, text, uuid),
    sp_forum_edit_post(uuid, uuid, text), sp_forum_hide_post(uuid, uuid, text), sp_forum_hide_topic(uuid, uuid, text) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (13);
COMMIT;
