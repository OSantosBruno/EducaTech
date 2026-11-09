using EducaTech.Application;
using EducaTech.Domain;

namespace EducaTech.Infrastructure;

// Tokens de uso único (só o hash fica no banco) e pedidos de envio de e-mail.
public sealed class AccountRepository(Database db, IUserRepository users) : IAccountRepository
{
    public Task<int> RecentLoginFailures(string emailHash, TimeSpan window, CancellationToken ct) => db.Read(async c =>
    {
        await using var cmd = Database.Command(c,
            "SELECT count(*)::integer FROM saai.login_failures WHERE email_hash=$1 AND failed_at>clock_timestamp()-$2::interval",
            emailHash, $"{(int)window.TotalSeconds} seconds");
        return (int)(await cmd.ExecuteScalarAsync(ct))!;
    }, ct);

    // Registra a falha e descarta as antigas da mesma chave, para a tabela não crescer sem limite.
    public Task RecordLoginFailure(string emailHash, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using (var old = Database.Command(c,
            "DELETE FROM saai.login_failures WHERE email_hash=$1 AND failed_at<clock_timestamp()-interval '1 day'", emailHash))
            await old.ExecuteNonQueryAsync(ct);
        await using var cmd = Database.Command(c, "INSERT INTO saai.login_failures(email_hash) VALUES($1)", emailHash);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task ClearLoginFailures(string emailHash, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c, "DELETE FROM saai.login_failures WHERE email_hash=$1", emailHash);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task<bool> ConfirmEmail(string tokenHash, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c, """
            WITH used AS (
                UPDATE saai.email_tokens SET used_at=clock_timestamp()
                WHERE token_hash=$1 AND purpose='confirm' AND used_at IS NULL AND expires_at>clock_timestamp()
                RETURNING user_id)
            UPDATE saai.users u SET email_confirmed_at=coalesce(u.email_confirmed_at,clock_timestamp())
            FROM used WHERE u.id=used.user_id RETURNING u.id
            """, tokenHash);
        return await cmd.ExecuteScalarAsync(ct) is Guid;
    }, ct);

    public async Task<User?> FindByOpenToken(string tokenHash, string purpose, CancellationToken ct)
    {
        var user = await db.Read<Guid?>(async c =>
        {
            await using var cmd = Database.Command(c, """
                SELECT u.id FROM saai.email_tokens t JOIN saai.users u ON u.id=t.user_id
                WHERE t.token_hash=$1 AND t.purpose=$2 AND t.used_at IS NULL AND t.expires_at>clock_timestamp() AND u.active
                """, tokenHash, purpose);
            return await cmd.ExecuteScalarAsync(ct) as Guid?;
        }, ct);
        return user is null ? null : await users.FindById(user.Value, ct);
    }
    // Consome o token e troca a senha na mesma transação; sessões antigas deixam de valer.
    public Task<bool> ResetPassword(string tokenHash, Guid user, string passwordHash, CancellationToken ct) => db.Write(user, async c =>
    {
        await using (var use = Database.Command(c, """
            UPDATE saai.email_tokens SET used_at=clock_timestamp()
            WHERE token_hash=$1 AND purpose='reset' AND user_id=$2 AND used_at IS NULL AND expires_at>clock_timestamp()
            """, tokenHash, user))
            if (await use.ExecuteNonQueryAsync(ct) != 1) return false;
        await using (var update = Database.Command(c, """
            UPDATE saai.users SET password_hash=$2,token_version=token_version+1,
            email_confirmed_at=coalesce(email_confirmed_at,clock_timestamp()) WHERE id=$1
            """, user, passwordHash))
            await update.ExecuteNonQueryAsync(ct);
        await using (var revoke = Database.Command(c, "UPDATE saai.refresh_tokens SET revoked_at=now() WHERE user_id=$1 AND revoked_at IS NULL", user))
            await revoke.ExecuteNonQueryAsync(ct);
        return true;
    }, ct);

    // E-mail desconhecido não gera nada; pedidos repetidos em menos de 1 minuto são ignorados.
    public Task RequestEmail(string email, string template, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c, """
            INSERT INTO saai.email_outbox(user_id,template)
            SELECT u.id,$2 FROM saai.users u
            WHERE u.email=$1 AND u.active
            AND (CASE WHEN $2='confirm_email' THEN u.email_confirmed_at IS NULL ELSE true END)
            AND NOT EXISTS(SELECT 1 FROM saai.email_outbox o WHERE o.user_id=u.id AND o.template=$2
                AND o.created_at>clock_timestamp()-interval '1 minute')
            """, email, template);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);
}
