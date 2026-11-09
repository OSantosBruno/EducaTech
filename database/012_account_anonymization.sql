-- Exclusão de conta a pedido (LGPD, art. 18, VI) por anonimização: os dados pessoais saem do sistema,
-- e o histórico acadêmico (matrículas, progresso, tentativas, notas, certificados) é mantido sem identificação
-- (art. 16, I e IV). Decisões do grupo: o certificado já emitido mantém o nome (comprova a conclusão);
-- o próprio titular ou um administrador podem pedir; a anonimização é imediata.
-- Nenhum dado existente é alterado por esta migração.
BEGIN;
SET LOCAL search_path = saai, public;

ALTER TABLE users ADD COLUMN anonymized_at timestamptz;
-- Conta anonimizada nunca volta a ficar ativa.
ALTER TABLE users ADD CONSTRAINT ck_users_anonymized_inactive CHECK (anonymized_at IS NULL OR NOT active);

-- p_password_hash: hash de uma senha aleatória descartada, gerado pela aplicação (formato válido, ninguém a conhece).
CREATE PROCEDURE sp_anonymize_user(p_actor uuid, p_target uuid, p_password_hash text)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
DECLARE target users%ROWTYPE;
BEGIN
    -- Mesmo lock da troca de perfil: serializa com mudanças de acesso e outras exclusões.
    PERFORM pg_advisory_xact_lock(918232);
    IF p_actor <> p_target AND NOT EXISTS(SELECT 1 FROM users WHERE id = p_actor AND active AND role = 'Admin') THEN
        RAISE EXCEPTION 'Seu perfil não permite excluir contas.' USING ERRCODE = 'ET403'; END IF;
    SELECT * INTO target FROM users WHERE id = p_target FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Usuário não encontrado.' USING ERRCODE = 'ET404'; END IF;
    IF target.anonymized_at IS NOT NULL THEN
        RAISE EXCEPTION 'Esta conta já foi excluída.' USING ERRCODE = 'P0001'; END IF;
    IF target.active AND target.role = 'Admin'
        AND NOT EXISTS(SELECT 1 FROM users WHERE active AND role = 'Admin' AND id <> p_target) THEN
        RAISE EXCEPTION 'O sistema precisa manter ao menos um administrador ativo.' USING ERRCODE = 'P0001'; END IF;

    -- Dados de contato opcionais (CPF, telefone, endereço): eliminados.
    DELETE FROM user_profiles WHERE user_id = p_target;
    -- Contagem de falhas de login guardada pelo hash do e-mail (mesmo cálculo da API).
    DELETE FROM login_failures WHERE email_hash = upper(encode(sha256(convert_to(target.email, 'UTF8')), 'hex'));
    -- Nome e e-mail substituídos; o e-mail original fica livre para um novo cadastro.
    UPDATE users SET name = 'Conta removida',
        email = 'removido-' || replace(gen_random_uuid()::text, '-', '') || '@anonimo.invalid',
        password_hash = p_password_hash, active = false, pending_approval = false,
        token_version = token_version + 1, anonymized_at = clock_timestamp()
    WHERE id = p_target;
    -- Sessões, links e e-mails pendentes deixam de valer (registros mantidos, sem endereço).
    UPDATE refresh_tokens SET revoked_at = coalesce(revoked_at, now()) WHERE user_id = p_target;
    UPDATE email_tokens SET used_at = coalesce(used_at, clock_timestamp()) WHERE user_id = p_target;
    UPDATE email_outbox SET failed_at = clock_timestamp(), last_error = 'Conta excluída'
    WHERE user_id = p_target AND sent_at IS NULL AND failed_at IS NULL;
END $$;

-- Igual à versão 011, recusando reativar ou mudar o perfil de uma conta excluída.
CREATE OR REPLACE PROCEDURE sp_set_user_access(p_actor uuid, p_target uuid, p_role varchar, p_active boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path = saai, pg_temp AS $$
BEGIN
    IF p_actor = p_target THEN
        RAISE EXCEPTION 'Altere outra conta para evitar remover seu próprio acesso.' USING ERRCODE = 'P0001'; END IF;
    PERFORM pg_advisory_xact_lock(918232);
    IF NOT EXISTS(SELECT 1 FROM users WHERE id = p_actor AND active AND role = 'Admin') THEN
        RAISE EXCEPTION 'Seu perfil não permite alterar acessos.' USING ERRCODE = 'ET403'; END IF;
    IF EXISTS(SELECT 1 FROM users WHERE id = p_target AND anonymized_at IS NOT NULL) THEN
        RAISE EXCEPTION 'Esta conta foi excluída e não pode ser alterada.' USING ERRCODE = 'P0001'; END IF;
    UPDATE users SET role = p_role, active = p_active, pending_approval = pending_approval AND NOT p_active,
        token_version = token_version + 1
    WHERE id = p_target;
    IF NOT FOUND THEN RAISE EXCEPTION 'Usuário não encontrado.' USING ERRCODE = 'ET404'; END IF;
    UPDATE refresh_tokens SET revoked_at = now() WHERE user_id = p_target AND revoked_at IS NULL;
END $$;

REVOKE EXECUTE ON PROCEDURE sp_anonymize_user(uuid, uuid, text) FROM PUBLIC;
GRANT EXECUTE ON PROCEDURE sp_anonymize_user(uuid, uuid, text) TO educatech_app;
INSERT INTO schema_versions(version) VALUES (12);
COMMIT;
