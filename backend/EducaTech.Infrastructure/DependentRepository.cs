using EducaTech.Application;

namespace EducaTech.Infrastructure;

public sealed class DependentRepository(Database db) : IDependentRepository
{
    public Task<IReadOnlyList<DependentDto>> List(Guid owner, int page, CancellationToken ct) => db.Read<IReadOnlyList<DependentDto>>(async c =>
    {
        await using var command = Database.Command(c, "SELECT id,name,relationship,archived,created_at,updated_at FROM saai.fn_personal_dependents($1) ORDER BY created_at,id LIMIT 50 OFFSET $2", owner, (page - 1) * 50);
        await using var reader = await command.ExecuteReaderAsync(ct);
        List<DependentDto> result = [];
        while (await reader.ReadAsync(ct)) result.Add(new(reader.GetGuid(0), reader.GetString(1), reader.IsDBNull(2) ? null : reader.GetString(2),
            reader.GetBoolean(3), reader.GetFieldValue<DateTimeOffset>(4), reader.GetFieldValue<DateTimeOffset>(5)));
        return result;
    }, ct);

    public Task<Guid> Create(Guid owner, string name, string? relationship, CancellationToken ct) => db.Write(owner, async c =>
    {
        await using var command = Database.Command(c, "CALL saai.sp_dependent_create($1,$2,NULLIF($3,''),NULL::uuid)", owner, name, relationship ?? "");
        await using var reader = await command.ExecuteReaderAsync(ct);
        await reader.ReadAsync(ct);
        return reader.GetGuid(0);
    }, ct);

    public Task Update(Guid owner, Guid id, string name, string? relationship, CancellationToken ct) => db.Write(owner, async c =>
    {
        await using var command = Database.Command(c, "CALL saai.sp_dependent_update($1,$2,$3,NULLIF($4,''))", owner, id, name, relationship ?? "");
        return await command.ExecuteNonQueryAsync(ct);
    }, ct);

    public Task Archive(Guid owner, Guid id, CancellationToken ct) => db.Write(owner, async c =>
    {
        await using var command = Database.Command(c, "CALL saai.sp_dependent_archive($1,$2)", owner, id);
        return await command.ExecuteNonQueryAsync(ct);
    }, ct);
}
