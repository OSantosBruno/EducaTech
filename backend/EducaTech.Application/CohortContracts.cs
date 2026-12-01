namespace EducaTech.Application;

public sealed record CohortInput(string Title, string Description);
public sealed record CohortMemberInput(Guid UserId);
public sealed record CohortDto(Guid Id, Guid CourseId, string CourseTitle, string Title, string Description,
    bool Archived, bool CanManage, bool ActiveMember, int ActiveMembers);
public sealed record CohortMemberDto(Guid UserId, string Name, string RegistrationNumber, bool Active,
    DateTimeOffset JoinedAt, DateTimeOffset? LeftAt);
// Projeção mínima de candidato: o DTO da gestão acadêmica também contém e-mail e não deve ser reutilizado aqui.
public sealed record CohortCandidateDto(Guid Id, string Name, string Role, string RegistrationNumber);
public sealed record PersonalCohortMembershipDto(Guid CohortId, Guid CourseId, string Title, bool Archived,
    DateTimeOffset JoinedAt, DateTimeOffset? LeftAt);

public interface ICohortRepository
{
    Task<IReadOnlyList<CohortDto>> CourseCohorts(Guid actor, Guid course, int page, CancellationToken ct);
    Task<IReadOnlyList<CohortDto>> MyCohorts(Guid actor, int page, CancellationToken ct);
    Task<CohortDto> Cohort(Guid actor, Guid cohort, CancellationToken ct);
    Task<IReadOnlyList<CohortMemberDto>> Members(Guid actor, Guid cohort, int page, CancellationToken ct);
    Task<IReadOnlyList<CohortCandidateDto>> Candidates(Guid actor, Guid cohort, int page, CancellationToken ct);
    Task<Guid> Create(Guid actor, Guid course, string title, string description, CancellationToken ct);
    Task Update(Guid actor, Guid cohort, string title, string description, CancellationToken ct);
    Task Archive(Guid actor, Guid cohort, CancellationToken ct);
    Task AddMember(Guid actor, Guid cohort, Guid user, CancellationToken ct);
    Task RemoveMember(Guid actor, Guid cohort, Guid user, CancellationToken ct);
}
