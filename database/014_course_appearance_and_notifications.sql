-- M3: aparência da disciplina (cor e ícone de listas fixas), chave de busca sem acentos e notificações internas.
-- Decisões do grupo: as disciplinas existentes recebem cores distintas (ordem do título, ciclo das 8 cores) e um
-- ícone pela palavra-chave do título; as notificações são só internas (sem e-mail), geradas por triggers nos
-- eventos aprovados, nunca para contas inativas ou anonimizadas, sem notas, CPF ou e-mail no texto. Nada é apagado.
BEGIN;
SET LOCAL search_path = saai, public;

-- Comparação sem maiúsculas e sem acentos (busca e palavras-chave). lower() não converte letras acentuadas em
-- bancos com locale C; por isso translate() cobre as maiúsculas e as minúsculas acentuadas do português.
CREATE FUNCTION fn_search_key(p_text text) RETURNS text LANGUAGE sql IMMUTABLE PARALLEL SAFE
SET search_path = pg_catalog, pg_temp AS $$
SELECT translate(lower(p_text),
    'ÁÀÂÃÄÉÈÊËÍÌÎÏÓÒÔÕÖÚÙÛÜÇÑáàâãäéèêëíìîïóòôõöúùûüçñ',
    'aaaaaeeeeiiiiooooouuuucnaaaaaeeeeiiiiooooouuuucn');
$$;

-- ===== Aparência da disciplina =====
ALTER TABLE courses
    ADD COLUMN color varchar(16) NOT NULL DEFAULT 'violet'
        CONSTRAINT ck_courses_color CHECK (color IN ('violet','indigo','blue','teal','green','amber','rose','slate')),
    ADD COLUMN icon varchar(16) NOT NULL DEFAULT 'book-open'
        CONSTRAINT ck_courses_icon CHECK (icon IN ('book-open','code-xml','database','palette','cpu','cloud','network','brain'));

-- Disciplinas já cadastradas: cores distintas pela ordem do título e ícone pela palavra-chave (aprovado pelo grupo).
WITH ordered AS (
    SELECT id, ((row_number() OVER (ORDER BY title, id) - 1) % 8)::integer + 1 AS n, fn_search_key(title) AS k
    FROM courses
)
UPDATE courses c SET
    color = (ARRAY['violet','indigo','blue','teal','green','amber','rose','slate'])[o.n],
    icon = CASE
        WHEN o.k LIKE '%computacao%' THEN 'cpu'
        WHEN o.k LIKE '%design%' THEN 'palette'
        WHEN o.k ~ '\m(dados|banco)\M' THEN 'database'
        WHEN o.k ~ '\m(sistemas|programacao)\M' THEN 'code-xml'
        WHEN o.k ~ '\m(redes|t\.i|tecnologia da informacao)\M' THEN 'network'
        WHEN o.k LIKE '%nuvem%' THEN 'cloud'
        WHEN o.k LIKE '%inteligencia%' THEN 'brain'
        ELSE 'book-open' END
FROM ordered o WHERE o.id = c.id;

-- ===== Notificações internas =====
CREATE TABLE notifications (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id uuid NOT NULL REFERENCES users(id),
    kind varchar(16) NOT NULL CHECK (kind IN ('notice','forum_reply','grade','certificate','calendar')),
    title varchar(160) NOT NULL CHECK (length(trim(title)) > 0),
    body varchar(300) NOT NULL,
    -- Rota da Web (hash), por exemplo #topico/{id}; o app traduz para a própria navegação.
    link varchar(200) NOT NULL,
    target_id uuid,
    created_at timestamptz NOT NULL DEFAULT clock_timestamp(),
    read_at timestamptz
);
CREATE INDEX ix_notifications_user ON notifications(user_id, created_at DESC, id);
CREATE INDEX ix_notifications_unread ON notifications(user_id) WHERE read_at IS NULL;
CREATE TRIGGER tr_notifications_no_delete BEFORE DELETE ON notifications FOR EACH ROW EXECUTE FUNCTION protect_history();

-- Novo aviso: todas as contas ativas, menos quem publicou.
CREATE FUNCTION notify_announcement() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
BEGIN
    INSERT INTO notifications(user_id, kind, title, body, link)
    SELECT u.id, 'notice', left('Novo aviso: ' || NEW.title, 160),
        'Um novo aviso foi publicado pela coordenação. Abra Avisos para ler.', '#avisos'
    FROM users u WHERE u.active AND u.anonymized_at IS NULL AND u.id <> NEW.author_id;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_announcements_notify AFTER INSERT ON announcements FOR EACH ROW EXECUTE FUNCTION notify_announcement();

-- Novo evento no calendário: todas as contas ativas, menos quem cadastrou.
CREATE FUNCTION notify_calendar_event() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
BEGIN
    INSERT INTO notifications(user_id, kind, title, body, link)
    SELECT u.id, 'calendar', left('Novo evento: ' || NEW.title, 160),
        'Um novo evento foi incluído no calendário acadêmico.', '#calendario'
    FROM users u WHERE u.active AND u.anonymized_at IS NULL AND u.id <> NEW.author_id;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_calendar_notify AFTER INSERT ON calendar_events FOR EACH ROW EXECUTE FUNCTION notify_calendar_event();

-- Resposta no fórum (não a mensagem que abre o tópico): autor do tópico e quem já respondeu, sem repetir,
-- menos quem respondeu agora; só quem ainda participa do fórum da disciplina.
CREATE FUNCTION notify_forum_reply() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
DECLARE topic forum_topics%ROWTYPE; course_title varchar;
BEGIN
    IF NOT EXISTS(SELECT 1 FROM forum_posts p WHERE p.topic_id = NEW.topic_id AND p.id <> NEW.id) THEN RETURN NULL; END IF;
    SELECT * INTO topic FROM forum_topics WHERE id = NEW.topic_id;
    SELECT c.title INTO course_title FROM courses c WHERE c.id = topic.course_id;
    INSERT INTO notifications(user_id, kind, title, body, link, target_id)
    SELECT u.id, 'forum_reply', left('Nova resposta em: ' || topic.title, 160),
        left('Há uma nova resposta no fórum de ' || course_title || '.', 300), '#topico/' || topic.id, topic.id
    FROM users u
    WHERE u.id IN (SELECT topic.author_id
                   UNION SELECT p.author_id FROM forum_posts p WHERE p.topic_id = NEW.topic_id AND p.id <> NEW.id)
        AND u.id <> NEW.author_id AND u.active AND u.anonymized_at IS NULL AND fn_forum_member(u.id, topic.course_id);
    RETURN NULL;
END $$;
CREATE TRIGGER tr_forum_posts_notify AFTER INSERT ON forum_posts FOR EACH ROW EXECUTE FUNCTION notify_forum_reply();

-- Nota ou frequência lançada pela equipe: o próprio aluno (o valor não entra no texto).
CREATE FUNCTION notify_academic_record() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
BEGIN
    INSERT INTO notifications(user_id, kind, title, body, link, target_id)
    SELECT u.id, 'grade', left('Nota lançada em ' || c.title, 160),
        'A equipe da disciplina registrou sua nota ou frequência. Confira em Desempenho.', '#desempenho', c.id
    FROM users u JOIN courses c ON c.id = NEW.course_id
    WHERE u.id = NEW.user_id AND u.active AND u.anonymized_at IS NULL;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_adjustments_notify AFTER INSERT ON academic_adjustments FOR EACH ROW EXECUTE FUNCTION notify_academic_record();

-- Certificado emitido: o próprio aluno.
CREATE FUNCTION notify_certificate() RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path = saai, pg_temp AS $$
BEGIN
    INSERT INTO notifications(user_id, kind, title, body, link, target_id)
    SELECT u.id, 'certificate', left('Certificado emitido: ' || NEW.course_title, 160),
        'Você concluiu a disciplina. O certificado já pode ser consultado e compartilhado.', '#certificado/' || NEW.id, NEW.id
    FROM users u WHERE u.id = NEW.user_id AND u.active AND u.anonymized_at IS NULL;
    RETURN NULL;
END $$;
CREATE TRIGGER tr_certificates_notify AFTER INSERT ON certificates FOR EACH ROW EXECUTE FUNCTION notify_certificate();

-- A aplicação lê as próprias notificações e só pode marcar a leitura; quem escreve são os triggers acima.
GRANT SELECT ON notifications TO educatech_app;
GRANT UPDATE (read_at) ON notifications TO educatech_app;
REVOKE EXECUTE ON FUNCTION fn_search_key(text), notify_announcement(), notify_calendar_event(), notify_forum_reply(),
    notify_academic_record(), notify_certificate() FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fn_search_key(text) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (14);
COMMIT;
