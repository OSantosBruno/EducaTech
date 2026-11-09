using EducaTech.Application;

namespace EducaTech.Infrastructure;

public sealed class SessionRepository(Database db) : ISessionRepository
{
    public Task Create(Guid userId, string hash, Guid familyId, CancellationToken ct) => db.Write(userId, async c =>
    {
        await using var cmd = Database.Command(c,
            "INSERT INTO saai.refresh_tokens(user_id,token_hash,family_id) VALUES($1,$2,$3)", userId, hash, familyId);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task<RefreshSession?> Rotate(string oldHash, string newHash, CancellationToken ct) => db.Write<RefreshSession?>(Guid.Empty, async c =>
    {
        Guid user; Guid family; bool invalid;
        // Serializa a família inteira, inclusive quando um token antigo é reapresentado.
        await using (var familyLock = Database.Command(c,
            "SELECT pg_advisory_xact_lock(hashtextextended(family_id::text,0)) FROM saai.refresh_tokens WHERE token_hash=$1", oldHash))
            await familyLock.ExecuteNonQueryAsync(ct);
        await using (var find = Database.Command(c,
            "SELECT user_id,family_id,revoked_at IS NOT NULL OR expires_at<=now() FROM saai.refresh_tokens WHERE token_hash=$1 FOR UPDATE", oldHash))
        {
            await using var r = await find.ExecuteReaderAsync(ct);
            if (!await r.ReadAsync(ct)) return null;
            user = r.GetGuid(0); family = r.GetGuid(1); invalid = r.GetBoolean(2);
        }
        if (invalid)
        {
            // Reuso detectado: revoga a família e invalida também o access token já emitido (token_version).
            // Retorna null após commit para preservar a revogação em caso de replay.
            await using (var revoke = Database.Command(c,
                "UPDATE saai.refresh_tokens SET revoked_at=coalesce(revoked_at,now()) WHERE family_id=$1", family))
                await revoke.ExecuteNonQueryAsync(ct);
            await using var bump = Database.Command(c, "UPDATE saai.users SET token_version=token_version+1 WHERE id=$1", user);
            await bump.ExecuteNonQueryAsync(ct);
            return null;
        }
        await using (var revoke = Database.Command(c, "UPDATE saai.refresh_tokens SET revoked_at=now() WHERE token_hash=$1", oldHash))
            await revoke.ExecuteNonQueryAsync(ct);
        // O token novo herda o prazo do anterior: a sessão vale no máximo 7 dias desde o login, não desde o último uso.
        await using (var create = Database.Command(c, """
            INSERT INTO saai.refresh_tokens(user_id,token_hash,family_id,expires_at)
            SELECT $1,$2,$3,(SELECT expires_at FROM saai.refresh_tokens WHERE token_hash=$4)
            WHERE EXISTS(SELECT 1 FROM saai.users WHERE id=$1 AND active)
            """, user, newHash, family, oldHash))
        {
            if (await create.ExecuteNonQueryAsync(ct) == 0) return null;
        }
        return new(user, family);
    }, ct);

    public Task Revoke(string hash, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using (var guard = Database.Command(c,
            "SELECT pg_advisory_xact_lock(hashtextextended(family_id::text,0)) FROM saai.refresh_tokens WHERE token_hash=$1", hash))
            await guard.ExecuteNonQueryAsync(ct);
        await using var cmd = Database.Command(c,
            "UPDATE saai.refresh_tokens SET revoked_at=coalesce(revoked_at,now()) WHERE family_id=(SELECT family_id FROM saai.refresh_tokens WHERE token_hash=$1)", hash);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);
}
