using EducaTech.Application;
using EducaTech.Domain;
using Npgsql;

namespace EducaTech.Infrastructure;

// Leituras preservam o escopo e o histórico; as únicas escritas são as procedures da migração 017.
public sealed class CohortRepository(Database db) : ICohortRepository
{
    private const string Projection = """
        SELECT h.id,h.course_id,c.title,h.title,h.description,h.archived,
            saai.fn_can_manage_course($1,h.course_id),
            EXISTS(SELECT 1 FROM saai.cohort_members mine WHERE mine.cohort_id=h.id AND mine.user_id=$1 AND mine.left_at IS NULL),
            (SELECT count(*)::int FROM saai.cohort_members cm JOIN saai.users student ON student.id=cm.user_id
             WHERE cm.cohort_id=h.id AND cm.left_at IS NULL AND student.active AND student.role='Student')
        FROM saai.cohorts h JOIN saai.courses c ON c.id=h.course_id
        """;

    public Task<IReadOnlyList<CohortDto>> CourseCohorts(Guid actor, Guid course, int page, CancellationToken ct) => db.Read<IReadOnlyList<CohortDto>>(async c =>
    {
        await CourseAccess(c, actor, course, ct);
        await using var command = Database.Command(c, Projection + """

            WHERE h.course_id=$2 AND (saai.fn_can_manage_course($1,h.course_id) OR EXISTS(
                SELECT 1 FROM saai.cohort_members mine JOIN saai.users viewer ON viewer.id=mine.user_id
                WHERE mine.cohort_id=h.id AND mine.user_id=$1 AND viewer.active AND viewer.role='Student'
                    AND saai.fn_active_enrollment($1,h.course_id)))
            ORDER BY h.title,h.id LIMIT 50 OFFSET $3
            """, actor, course, (page - 1) * 50);
        return await ReadCohorts(command, ct);
    }, ct);

    public Task<IReadOnlyList<CohortDto>> MyCohorts(Guid actor, int page, CancellationToken ct) => db.Read<IReadOnlyList<CohortDto>>(async c =>
    {
        await using var command = Database.Command(c, Projection + """

            WHERE EXISTS(SELECT 1 FROM saai.cohort_members mine JOIN saai.users viewer ON viewer.id=mine.user_id
                WHERE mine.cohort_id=h.id AND mine.user_id=$1 AND viewer.active AND saai.fn_active_enrollment($1,h.course_id))
            ORDER BY h.title,h.id LIMIT 50 OFFSET $2
            """, actor, (page - 1) * 50);
        return await ReadCohorts(command, ct);
    }, ct);

    public Task<CohortDto> Cohort(Guid actor, Guid cohort, CancellationToken ct) => db.Read(async c =>
    {
        await CohortAccess(c, actor, cohort, false, ct);
        await using var command = Database.Command(c, Projection + """

            WHERE h.id=$2 AND (saai.fn_can_manage_course($1,h.course_id) OR EXISTS(
                SELECT 1 FROM saai.cohort_members mine JOIN saai.users viewer ON viewer.id=mine.user_id
                WHERE mine.cohort_id=h.id AND mine.user_id=$1 AND viewer.active AND viewer.role='Student'
                    AND saai.fn_active_enrollment($1,h.course_id)))
            """, actor, cohort);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Turma não encontrada.", 404);
        return MapCohort(reader);
    }, ct);

    public Task<IReadOnlyList<CohortMemberDto>> Members(Guid actor, Guid cohort, int page, CancellationToken ct) => db.Read<IReadOnlyList<CohortMemberDto>>(async c =>
    {
        await CohortAccess(c, actor, cohort, true, ct);
        await using var command = Database.Command(c, """
            WITH latest AS (
                SELECT DISTINCT ON (user_id) user_id,joined_at,left_at
                FROM saai.cohort_members WHERE cohort_id=$2 ORDER BY user_id,joined_at DESC,id DESC
            )
            SELECT u.id,u.name,u.registration_number,(m.left_at IS NULL AND u.active AND u.role='Student'),m.joined_at,m.left_at
            FROM latest m JOIN saai.users u ON u.id=m.user_id
            JOIN saai.cohorts h ON h.id=$2
            WHERE saai.fn_can_manage_course($1,h.course_id)
            ORDER BY u.name,u.id LIMIT 50 OFFSET $3
            """, actor, cohort, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<CohortMemberDto> result = [];
        while (await reader.ReadAsync(ct))
            result.Add(new(reader.GetGuid(0), reader.GetString(1), reader.GetString(2), reader.GetBoolean(3),
                reader.GetFieldValue<DateTimeOffset>(4), reader.IsDBNull(5) ? null : reader.GetFieldValue<DateTimeOffset>(5)));
        return result;
    }, ct);

    public Task<IReadOnlyList<CohortCandidateDto>> Candidates(Guid actor, Guid cohort, int page, CancellationToken ct) => db.Read<IReadOnlyList<CohortCandidateDto>>(async c =>
    {
        await CohortAccess(c, actor, cohort, true, ct);
        await using var command = Database.Command(c, """
            SELECT u.id,u.name,u.role,u.registration_number
            FROM saai.cohorts h JOIN saai.enrollments e ON e.course_id=h.course_id
            JOIN saai.users u ON u.id=e.user_id
            WHERE h.id=$2 AND saai.fn_can_manage_course($1,h.course_id) AND u.active AND u.role='Student' AND e.cancelled_at IS NULL
                AND NOT EXISTS(SELECT 1 FROM saai.cohort_members m WHERE m.cohort_id=h.id AND m.user_id=u.id AND m.left_at IS NULL)
            ORDER BY u.name,u.id LIMIT 50 OFFSET $3
            """, actor, cohort, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<CohortCandidateDto> result = [];
        while (await reader.ReadAsync(ct))
            result.Add(new(reader.GetGuid(0), reader.GetString(1), reader.GetString(2), reader.GetString(3)));
        return result;
    }, ct);

    public Task<Guid> Create(Guid actor, Guid course, string title, string description, CancellationToken ct) => db.Write(actor, async c =>
    {
        await using var command = Database.Command(c, "CALL saai.sp_cohort_create($1,$2,$3,$4,NULL::uuid)", actor, course, title, description);
        await using var reader = await command.ExecuteReaderAsync(ct);
        await reader.ReadAsync(ct);
        return reader.GetGuid(0);
    }, ct);

    public Task Update(Guid actor, Guid cohort, string title, string description, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_cohort_update($1,$2,$3,$4)", ct, actor, cohort, title, description);

    public Task Archive(Guid actor, Guid cohort, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_cohort_archive($1,$2)", ct, actor, cohort);

    public Task AddMember(Guid actor, Guid cohort, Guid user, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_cohort_add_member($1,$2,$3)", ct, actor, cohort, user);

    public Task RemoveMember(Guid actor, Guid cohort, Guid user, CancellationToken ct) =>
        Write(actor, "CALL saai.sp_cohort_remove_member($1,$2,$3)", ct, actor, cohort, user);

    private Task Write(Guid actor, string sql, CancellationToken ct, params object[] values) => db.Write(actor, async c =>
    {
        await using var command = Database.Command(c, sql, values);
        return await command.ExecuteNonQueryAsync(ct);
    }, ct);

    private static async Task<IReadOnlyList<CohortDto>> ReadCohorts(NpgsqlCommand command, CancellationToken ct)
    {
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<CohortDto> result = [];
        while (await reader.ReadAsync(ct)) result.Add(MapCohort(reader));
        return result;
    }

    private static CohortDto MapCohort(NpgsqlDataReader reader) => new(reader.GetGuid(0), reader.GetGuid(1), reader.GetString(2),
        reader.GetString(3), reader.GetString(4), reader.GetBoolean(5), reader.GetBoolean(6), reader.GetBoolean(7), reader.GetInt32(8));

    private static async Task CourseAccess(NpgsqlConnection connection, Guid actor, Guid course, CancellationToken ct)
    {
        await using var command = Database.Command(connection, """
            SELECT u.role,saai.fn_can_manage_course($1,c.id),saai.fn_active_enrollment($1,c.id)
            FROM saai.courses c LEFT JOIN saai.users u ON u.id=$1 AND u.active WHERE c.id=$2
            """, actor, course);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Disciplina não encontrada.", 404);
        if (reader.IsDBNull(0) || (!reader.GetBoolean(1) && (reader.GetString(0) != "Student" || !reader.GetBoolean(2))))
            throw new BusinessException("Sem permissão para consultar esta disciplina.", 403);
    }

    private static async Task CohortAccess(NpgsqlConnection connection, Guid actor, Guid cohort, bool staffOnly, CancellationToken ct)
    {
        await using var command = Database.Command(connection, """
            SELECT u.role,saai.fn_can_manage_course($1,h.course_id),
                EXISTS(SELECT 1 FROM saai.cohort_members m WHERE m.cohort_id=h.id AND m.user_id=$1),
                saai.fn_active_enrollment($1,h.course_id)
            FROM saai.cohorts h LEFT JOIN saai.users u ON u.id=$1 AND u.active WHERE h.id=$2
            """, actor, cohort);
        await using var reader = await command.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) throw new BusinessException("Turma não encontrada.", 404);
        if (reader.IsDBNull(0)) throw new BusinessException("Conta sem acesso.", 403);
        if (reader.GetBoolean(1)) return;
        if (staffOnly || reader.GetString(0) != "Student")
            throw new BusinessException("Sem permissão para gerenciar esta disciplina.", 403);
        if (!reader.GetBoolean(3)) throw new BusinessException("Matrícula cancelada ou inexistente.", 403);
        if (!reader.GetBoolean(2)) throw new BusinessException("Turma não encontrada.", 404);
    }
}
