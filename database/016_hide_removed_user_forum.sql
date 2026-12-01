-- Decisão aprovada: exclusões futuras ocultam publicações do titular para os alunos.
-- Não apaga conteúdo/revisões nem modifica contas excluídas anteriormente.
BEGIN;
SET LOCAL search_path = saai, public;

CREATE FUNCTION hide_removed_user_forum() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    UPDATE forum_posts
    SET hidden_at = clock_timestamp(), hidden_by = NEW.id,
        hidden_reason = 'Conta excluída a pedido do titular.'
    WHERE author_id = NEW.id AND hidden_at IS NULL;
    UPDATE forum_topics
    SET hidden_at = clock_timestamp(), hidden_by = NEW.id,
        hidden_reason = 'Conta excluída a pedido do titular.'
    WHERE author_id = NEW.id AND hidden_at IS NULL;
    RETURN NEW;
END;
$$;
CREATE TRIGGER tr_users_hide_removed_forum
AFTER UPDATE OF anonymized_at ON users
FOR EACH ROW
WHEN (OLD.anonymized_at IS NULL AND NEW.anonymized_at IS NOT NULL)
EXECUTE FUNCTION hide_removed_user_forum();
REVOKE EXECUTE ON FUNCTION hide_removed_user_forum() FROM PUBLIC;

INSERT INTO schema_versions(version) VALUES (16);
COMMIT;
