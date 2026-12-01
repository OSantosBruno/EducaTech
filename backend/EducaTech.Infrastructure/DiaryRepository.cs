using System.Text.Json;
using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

public sealed class DiaryRepository(Database db) : IDiaryRepository
{
    private const string Scope = """
        (saai.fn_can_manage_course($1,h.course_id) OR (viewer.role='Student' AND EXISTS(
            SELECT 1 FROM saai.cohort_members membership WHERE membership.cohort_id=h.id AND membership.user_id=$1)
            AND saai.fn_active_enrollment($1,h.course_id)))
        """;
    private const string Projection = """
        SELECT m.id,h.id,h.title,h.archived,h.course_id,c.title,m.starts_at,m.title,m.content,m.archived,
            saai.fn_can_manage_course($1,h.course_id),own.present,own.created_at
        FROM saai.class_meetings m JOIN saai.cohorts h ON h.id=m.cohort_id
        JOIN saai.courses c ON c.id=h.course_id JOIN saai.users viewer ON viewer.id=$1 AND viewer.active
        LEFT JOIN LATERAL (
            SELECT r.present,r.created_at FROM saai.class_attendance_records r
            WHERE r.meeting_id=m.id AND r.user_id=$1 ORDER BY r.created_at DESC,r.id DESC LIMIT 1
        ) own ON true
        """;

    public Task<IReadOnlyList<MeetingDto>> Meetings(Guid actor, Guid cohort, int page, CancellationToken ct) => db.Read<IReadOnlyList<MeetingDto>>(async c =>
    {
        await Access(c, actor, cohort, false, false, ct);
        await using var command = Database.Command(c, Projection + "\nWHERE h.id=$2 AND " + Scope +
            " ORDER BY m.starts_at,m.id LIMIT 50 OFFSET $3", actor, cohort, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<MeetingDto> result = [];
        while (await reader.ReadAsync(ct)) result.Add(MapMeeting(reader));
        return result;
    }, ct);

    public Task<MeetingDto> Meeting(Guid actor, Guid meeting, CancellationToken ct) => db.Read(async c =>
    {
        await Access(c, actor, meeting, true, false, ct);
        await using var command = Database.Command(c, Projection + "\nWHERE m.id=$2 AND " + Scope, actor, meeting);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Aula não encontrada.", 404);
        return MapMeeting(reader);
    }, ct);

    public Task<IReadOnlyList<AttendanceRowDto>> Attendance(Guid actor, Guid meeting, int page, CancellationToken ct) => db.Read<IReadOnlyList<AttendanceRowDto>>(async c =>
    {
        await Access(c, actor, meeting, true, true, ct);
        await using var command = Database.Command(c, """
            WITH latest AS (
                SELECT DISTINCT ON (user_id) user_id,present,reason,created_at
                FROM saai.class_attendance_records WHERE meeting_id=$2 ORDER BY user_id,created_at DESC,id DESC
            ), current_members AS (
                SELECT cm.user_id FROM saai.cohort_members cm
                JOIN saai.class_meetings m ON m.cohort_id=cm.cohort_id AND m.id=$2
                JOIN saai.users u ON u.id=cm.user_id AND u.active AND u.role='Student'
                WHERE cm.left_at IS NULL
            ), roster AS (
                SELECT user_id FROM current_members UNION SELECT user_id FROM latest
            )
            SELECT u.id,u.name,u.registration_number,(cm.user_id IS NOT NULL),r.present,r.reason,r.created_at
            FROM roster JOIN saai.users u ON u.id=roster.user_id
            LEFT JOIN current_members cm ON cm.user_id=u.id LEFT JOIN latest r ON r.user_id=u.id
            JOIN saai.class_meetings m ON m.id=$2 JOIN saai.cohorts h ON h.id=m.cohort_id
            WHERE saai.fn_can_manage_course($1,h.course_id)
            ORDER BY u.name,u.id LIMIT 50 OFFSET $3
            """, actor, meeting, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<AttendanceRowDto> result = [];
        while (await reader.ReadAsync(ct))
            result.Add(new(reader.GetGuid(0), reader.GetString(1), reader.GetString(2), reader.GetBoolean(3),
                reader.IsDBNull(4) ? null : reader.GetBoolean(4), reader.IsDBNull(5) ? null : reader.GetString(5), Date(reader, 6)));
        return result;
    }, ct);

    public Task<IReadOnlyList<PersonalAttendanceDto>> MyAttendance(Guid actor, int page, CancellationToken ct) => db.Read<IReadOnlyList<PersonalAttendanceDto>>(async c =>
    {
        await using var command = Database.Command(c, """
            SELECT r.id,m.id,h.id,h.course_id,m.starts_at,m.title,r.present,r.reason,r.created_at
            FROM saai.class_attendance_records r JOIN saai.class_meetings m ON m.id=r.meeting_id
            JOIN saai.cohorts h ON h.id=m.cohort_id JOIN saai.users viewer ON viewer.id=r.user_id AND viewer.active
            WHERE r.user_id=$1 ORDER BY r.created_at,r.id LIMIT 50 OFFSET $2
            """, actor, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<PersonalAttendanceDto> result = [];
        while (await reader.ReadAsync(ct))
            result.Add(new(reader.GetGuid(0), reader.GetGuid(1), reader.GetGuid(2), reader.GetGuid(3),
                reader.GetFieldValue<DateTimeOffset>(4), reader.GetString(5), reader.GetBoolean(6), reader.GetString(7),
                reader.GetFieldValue<DateTimeOffset>(8)));
        return result;
    }, ct);

    public Task<Guid> Create(Guid actor, Guid cohort, DateTimeOffset startsAt, string title, string content, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var command = Database.Command(c, "CALL saai.sp_diary_create($1,$2,$3,$4,$5,NULL::uuid)", actor, cohort, startsAt, title, content);
        await using var reader = await command.ExecuteReaderAsync(ct);
        await reader.ReadAsync(ct);
        return reader.GetGuid(0);
    }, ct);

    public Task Update(Guid actor, Guid meeting, DateTimeOffset startsAt, string title, string content, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_diary_update($1,$2,$3,$4,$5)", ct, actor, meeting, startsAt, title, content);

    public Task Archive(Guid actor, Guid meeting, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_diary_archive($1,$2)", ct, actor, meeting);

    public Task RecordAttendance(Guid actor, Guid meeting, IReadOnlyList<AttendanceEntryInput> records, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_diary_attendance($1,$2,$3::jsonb)", ct, actor, meeting,
            JsonSerializer.Serialize(records.Select(r => new { userId = r.UserId, present = r.Present, reason = r.Reason })));

    private Task Write(Guid actor, string sql, CancellationToken ct, params object[] values) => db.Write(actor, async c =>
    {
        await using var command = Database.Command(c, sql, values);
        return await command.ExecuteNonQueryAsync(ct);
    }, ct);

    private static MeetingDto MapMeeting(NpgsqlDataReader reader) => new(reader.GetGuid(0), reader.GetGuid(1), reader.GetString(2),
        reader.GetBoolean(3), reader.GetGuid(4), reader.GetString(5), reader.GetFieldValue<DateTimeOffset>(6), reader.GetString(7),
        reader.GetString(8), reader.GetBoolean(9), reader.GetBoolean(10), reader.IsDBNull(11) ? null : reader.GetBoolean(11), Date(reader, 12));

    private static DateTimeOffset? Date(NpgsqlDataReader reader, int ordinal) =>
        reader.IsDBNull(ordinal) ? null : reader.GetFieldValue<DateTimeOffset>(ordinal);

    private static async Task Access(NpgsqlConnection connection, Guid actor, Guid id, bool meeting, bool staffOnly, CancellationToken ct)
    {
        var from = meeting
            ? "FROM saai.class_meetings m JOIN saai.cohorts h ON h.id=m.cohort_id LEFT JOIN saai.users u ON u.id=$1 AND u.active WHERE m.id=$2"
            : "FROM saai.cohorts h LEFT JOIN saai.users u ON u.id=$1 AND u.active WHERE h.id=$2";
        await using var command = Database.Command(connection, """
            SELECT u.role,saai.fn_can_manage_course($1,h.course_id),
                EXISTS(SELECT 1 FROM saai.cohort_members cm WHERE cm.cohort_id=h.id AND cm.user_id=$1),
                saai.fn_active_enrollment($1,h.course_id)
            """ + "\n" + from, actor, id);
        await using var reader = await command.ExecuteReaderAsync(ct);
        var notFound = meeting ? "Aula não encontrada." : "Turma não encontrada.";
        if (!await reader.ReadAsync(ct)) throw new BusinessException(notFound, 404);
        if (reader.IsDBNull(0)) throw new BusinessException("Conta sem acesso.", 403);
        if (reader.GetBoolean(1)) return;
        if (staffOnly || reader.GetString(0) != "Student")
            throw new BusinessException("Sem permissão para gerenciar esta disciplina.", 403);
        if (!reader.GetBoolean(3)) throw new BusinessException("Matrícula cancelada ou inexistente.", 403);
        if (!reader.GetBoolean(2)) throw new BusinessException(notFound, 404);
    }
}
