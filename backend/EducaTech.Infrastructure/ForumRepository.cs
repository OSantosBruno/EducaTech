using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

// Leitura com filtros de participação; toda escrita passa pelas procedures sp_forum_* (SECURITY DEFINER).
public sealed class ForumRepository(Database db, IRichTextRenderer richText) : IForumRepository
{
    private static readonly TimeSpan EditWindow = TimeSpan.FromMinutes(15);

    public Task<IReadOnlyList<ForumTopicSummary>> Topics(Guid actor, Guid course, int page, CancellationToken ct) => db.Read<IReadOnlyList<ForumTopicSummary>>(async c =>
    {
        var staff = await Access(c, actor, course, ct);
        // Tópicos ocultos só aparecem para a equipe da disciplina (marcados como ocultos).
        await using var cmd = Database.Command(c, """
            SELECT t.id,t.title,u.name,t.created_at,t.last_post_at,
                greatest((SELECT count(*) FROM saai.forum_posts p WHERE p.topic_id=t.id AND p.hidden_at IS NULL)-1,0)::integer,
                t.hidden_at IS NOT NULL
            FROM saai.forum_topics t JOIN saai.users u ON u.id=t.author_id
            WHERE t.course_id=$1 AND ($2 OR t.hidden_at IS NULL)
            ORDER BY t.last_post_at DESC,t.id LIMIT 50 OFFSET $3
            """, course, staff, (page - 1) * 50);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<ForumTopicSummary> result = [];
        while (await r.ReadAsync(ct))
            result.Add(new(r.GetGuid(0), r.GetString(1), r.GetString(2), r.GetFieldValue<DateTimeOffset>(3), r.GetFieldValue<DateTimeOffset>(4), r.GetInt32(5), r.GetBoolean(6)));
        return result;
    }, ct);

    public Task<ForumTopicDto?> Topic(Guid actor, Guid topic, CancellationToken ct) => db.Read<ForumTopicDto?>(async c =>
    {
        Guid course; string courseTitle; string title; Guid author; bool hidden; string? reason;
        await using (var find = Database.Command(c, """
            SELECT t.course_id,c.title,t.title,t.author_id,t.hidden_at IS NOT NULL,t.hidden_reason
            FROM saai.forum_topics t JOIN saai.courses c ON c.id=t.course_id WHERE t.id=$1
            """, topic))
        {
            await using var r = await find.ExecuteReaderAsync(ct);
            if (!await r.ReadAsync(ct)) return null;
            course = r.GetGuid(0); courseTitle = r.GetString(1); title = r.GetString(2); author = r.GetGuid(3);
            hidden = r.GetBoolean(4); reason = r.IsDBNull(5) ? null : r.GetString(5);
        }
        bool member, staff;
        await using (var check = Database.Command(c, "SELECT saai.fn_forum_member($1,$2),saai.fn_can_manage_course($1,$2)", actor, course))
        {
            await using var r = await check.ExecuteReaderAsync(ct);
            await r.ReadAsync(ct); member = r.GetBoolean(0); staff = r.GetBoolean(1);
        }
        // Sem participação, ou tópico oculto para quem não é da equipe: responde como inexistente.
        if (!member || (hidden && !staff)) return null;
        await using var cmd = Database.Command(c, """
            SELECT p.id,p.author_id,u.name,u.role,p.body,p.created_at,p.edited_at,p.hidden_at IS NOT NULL,p.hidden_by=p.author_id,p.hidden_reason,
                clock_timestamp(),p.content_format
            FROM saai.forum_posts p JOIN saai.users u ON u.id=p.author_id
            WHERE p.topic_id=$1 ORDER BY p.created_at,p.id
            """, topic);
        await using var rows = await cmd.ExecuteReaderAsync(ct);
        List<ForumPostDto> posts = [];
        while (await rows.ReadAsync(ct))
        {
            var mine = rows.GetGuid(1) == actor;
            var postHidden = rows.GetBoolean(7);
            var created = rows.GetFieldValue<DateTimeOffset>(5);
            var now = rows.GetFieldValue<DateTimeOffset>(10);
            var body = postHidden && !(mine || staff) ? null : rows.GetString(4);
            var format = rows.GetString(11);
            var html = body is not null && format == "markdown" ? richText.RenderMarkdown(body) : null;
            posts.Add(new(rows.GetGuid(0), rows.GetString(2), rows.GetString(3),
                body, created,
                rows.IsDBNull(6) ? null : rows.GetFieldValue<DateTimeOffset>(6), postHidden,
                postHidden && !rows.IsDBNull(8) && rows.GetBoolean(8), rows.IsDBNull(9) ? null : rows.GetString(9),
                mine, mine && !postHidden && now <= created + EditWindow, !postHidden && (mine || staff), format, html));
        }
        return new ForumTopicDto(topic, course, courseTitle, title, hidden, reason, !hidden && (author == actor || staff), staff, posts);
    }, ct);

    public Task<Guid> CreateTopic(Guid actor, Guid course, string title, string body, string contentFormat, CancellationToken ct) => db.Write(actor, c =>
        Call(c, "CALL saai.sp_forum_create_topic($1,$2,$3,$4,$5,NULL::uuid)", ct, actor, course, title, body, contentFormat), ct);

    public Task<Guid> Reply(Guid actor, Guid topic, string body, string contentFormat, CancellationToken ct) => db.Write(actor, c =>
        Call(c, "CALL saai.sp_forum_reply($1,$2,$3,$4,NULL::uuid)", ct, actor, topic, body, contentFormat), ct);

    public Task EditPost(Guid actor, Guid post, string body, string contentFormat, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_forum_edit_post($1,$2,$3,$4)", actor, post, body, contentFormat);
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task HidePost(Guid actor, Guid post, string? reason, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_forum_hide_post($1,$2,NULLIF($3,''))", actor, post, reason ?? "");
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task HideTopic(Guid actor, Guid topic, string? reason, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var cmd = Database.Command(c, "CALL saai.sp_forum_hide_topic($1,$2,NULLIF($3,''))", actor, topic, reason ?? "");
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);

    // Procedures com parâmetro INOUT devolvem o id gerado como uma linha.
    private static async Task<Guid> Call(NpgsqlConnection c, string sql, CancellationToken ct, params object[] values)
    {
        await using var cmd = Database.Command(c, sql, values);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        await r.ReadAsync(ct);
        return r.GetGuid(0);
    }

    // Retorna se o usuário é da equipe da disciplina; recusa quem não participa do fórum.
    private static async Task<bool> Access(NpgsqlConnection c, Guid actor, Guid course, CancellationToken ct)
    {
        await using var cmd = Database.Command(c, "SELECT saai.fn_forum_member($1,$2),saai.fn_can_manage_course($1,$2)", actor, course);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        await r.ReadAsync(ct);
        if (!r.GetBoolean(0)) throw new BusinessException("Matricule-se na disciplina para participar do fórum.", 403);
        return r.GetBoolean(1);
    }
}
