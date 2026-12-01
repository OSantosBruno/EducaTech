using System.Text.Json.Serialization;

namespace EducaTech.Application;

[JsonUnmappedMemberHandling(JsonUnmappedMemberHandling.Disallow)]
public sealed record DependentInput(string Name, string? Relationship = null);
public sealed record DependentDto(Guid Id, string Name, string? Relationship, bool Archived, DateTimeOffset CreatedAt, DateTimeOffset UpdatedAt);

public interface IDependentRepository
{
    Task<IReadOnlyList<DependentDto>> List(Guid owner, int page, CancellationToken ct);
    Task<Guid> Create(Guid owner, string name, string? relationship, CancellationToken ct);
    Task Update(Guid owner, Guid id, string name, string? relationship, CancellationToken ct);
    Task Archive(Guid owner, Guid id, CancellationToken ct);
}
