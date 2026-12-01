-- Exportação dos próprios textos anteriores do fórum, sem liberar SELECT irrestrito nas revisões.
-- Evolução aditiva: não altera conteúdo nem a política de retenção dos registros existentes.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE FUNCTION fn_personal_forum_revisions(p_user uuid)
RETURNS TABLE(id bigint, post_id uuid, body text, replaced_at timestamptz)
LANGUAGE sql STABLE SECURITY DEFINER SET search_path = saai, pg_temp AS $$
    SELECT r.id, r.post_id, r.body::text, r.replaced_at
    FROM saai.forum_post_revisions r
    JOIN saai.forum_posts p ON p.id = r.post_id
    WHERE p.author_id = p_user
    ORDER BY r.replaced_at, r.id;
$$;
REVOKE EXECUTE ON FUNCTION fn_personal_forum_revisions(uuid) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION fn_personal_forum_revisions(uuid) TO educatech_app;

INSERT INTO schema_versions(version) VALUES (15);
COMMIT;
