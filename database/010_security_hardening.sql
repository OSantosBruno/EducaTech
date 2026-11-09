-- Endurecimento de segurança (auditoria de 08/11/2026). Evolução aditiva: nenhum dado existente é alterado.
BEGIN;
SET LOCAL search_path = saai, public;

-- Limite de tentativas de login por conta (NIST SP 800-63B §5.2.2), independente do IP.
-- A chave é o hash SHA-256 do e-mail normalizado: vale igual para e-mails com e sem conta, sem guardar o endereço.
CREATE TABLE login_failures (
    email_hash char(64) NOT NULL,
    failed_at timestamptz NOT NULL DEFAULT clock_timestamp()
);
CREATE INDEX ix_login_failures_key ON login_failures(email_hash, failed_at DESC);

-- Aviso para quem tenta se cadastrar com um e-mail que já tem conta (o cadastro responde igual nos dois casos).
ALTER TABLE email_outbox DROP CONSTRAINT email_outbox_template_check;
ALTER TABLE email_outbox ADD CONSTRAINT email_outbox_template_check
    CHECK (template IN ('confirm_email', 'password_reset', 'account_exists'));

-- A nota só pode nascer da correção no banco: a conta da aplicação perde a escrita direta em tentativas e respostas,
-- e a procedure de correção passa a executar como proprietária (com search_path fixo, definido na 009).
ALTER PROCEDURE sp_submit_timed_assessment(uuid, uuid, uuid, jsonb, uuid, uuid) SECURITY DEFINER;
REVOKE INSERT, UPDATE ON attempts, answers FROM educatech_app;

-- Relatório antigo sem filtro de vínculo do professor: a API usa a versão com usuário.
REVOKE EXECUTE ON FUNCTION fn_management_report(integer, integer) FROM educatech_app;
REVOKE EXECUTE ON PROCEDURE sp_management_report(jsonb, integer, integer) FROM educatech_app;

GRANT SELECT, INSERT, DELETE ON login_failures TO educatech_app;
INSERT INTO schema_versions(version) VALUES (10);
COMMIT;
