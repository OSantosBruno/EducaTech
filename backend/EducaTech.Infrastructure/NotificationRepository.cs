using EducaTech.Application;
using Npgsql;

namespace EducaTech.Infrastructure;

// Notificações são criadas pelos triggers da migração 014. A aplicação só lê as do próprio usuário e marca a leitura
// (a conta da API tem apenas SELECT e UPDATE de read_at).
public sealed class NotificationRepository(Database db) : INotificationRepository
{
    private const string Columns = "id,kind,title,body,link,target_id,created_at,read_at IS NOT NULL";

    public Task<NotificationPage> Page(Guid user, int page, int size, CancellationToken ct) => db.Read(async c =>
    {
        int unread;
        await using (var count = Database.Command(c, "SELECT count(*)::integer FROM saai.notifications WHERE user_id=$1 AND read_at IS NULL", user))
            unread = (int)(await count.ExecuteScalarAsync(ct))!;
        await using var cmd = Database.Command(c,
            $"SELECT {Columns} FROM saai.notifications WHERE user_id=$1 ORDER BY created_at DESC,id LIMIT $2 OFFSET $3",
            user, size, (page - 1) * size);
        return new NotificationPage(unread, await Items(cmd, ct));
    }, ct);

    public Task<IReadOnlyList<NotificationDto>> All(Guid user, CancellationToken ct) => db.Read(async c =>
    {
        await using var cmd = Database.Command(c, $"SELECT {Columns} FROM saai.notifications WHERE user_id=$1 ORDER BY created_at DESC,id", user);
        return await Items(cmd, ct);
    }, ct);

    public Task MarkRead(Guid user, IReadOnlyList<Guid>? ids, CancellationToken ct) => db.Write(user, async c =>
    {
        await using var cmd = Database.Command(c, """
            UPDATE saai.notifications SET read_at=clock_timestamp()
            WHERE user_id=$1 AND read_at IS NULL AND ($2::uuid[] IS NULL OR id=ANY($2::uuid[]))
            """, user, (object?)ids?.ToArray() ?? DBNull.Value);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    private static async Task<IReadOnlyList<NotificationDto>> Items(NpgsqlCommand cmd, CancellationToken ct)
    {
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<NotificationDto> result = [];
        while (await r.ReadAsync(ct))
            result.Add(new(r.GetGuid(0), r.GetString(1), r.GetString(2), r.GetString(3), r.GetString(4),
                r.IsDBNull(5) ? null : r.GetGuid(5), r.GetFieldValue<DateTimeOffset>(6), r.GetBoolean(7)));
        return result;
    }
}
