namespace EducaTech.Application;

public sealed record MeetingInput(DateTimeOffset? StartsAt, string Title, string Content);
public sealed record MeetingDto(Guid Id, Guid CohortId, string CohortTitle, bool CohortArchived, Guid CourseId,
    string CourseTitle, DateTimeOffset StartsAt, string Title, string Content, bool Archived, bool CanManage,
    bool? Present, DateTimeOffset? RecordedAt);
public sealed record AttendanceRowDto(Guid UserId, string Name, string RegistrationNumber, bool ActiveMember,
    bool? Present, string? Reason, DateTimeOffset? RecordedAt);
public sealed record AttendanceEntryInput(Guid UserId, bool? Present, string Reason);
public sealed record AttendanceBatchInput(IReadOnlyList<AttendanceEntryInput?>? Records);
public sealed record PersonalAttendanceDto(Guid Id, Guid MeetingId, Guid CohortId, Guid CourseId,
    DateTimeOffset StartsAt, string Title, bool Present, string Reason, DateTimeOffset CreatedAt);
public sealed record PersonalMeetingDto(Guid Id, Guid CohortId, DateTimeOffset StartsAt, string Title,
    string Content, bool Archived, DateTimeOffset CreatedAt);

public interface IDiaryRepository
{
    Task<IReadOnlyList<MeetingDto>> Meetings(Guid actor, Guid cohort, int page, CancellationToken ct);
    Task<MeetingDto> Meeting(Guid actor, Guid meeting, CancellationToken ct);
    Task<IReadOnlyList<AttendanceRowDto>> Attendance(Guid actor, Guid meeting, int page, CancellationToken ct);
    Task<IReadOnlyList<PersonalAttendanceDto>> MyAttendance(Guid actor, int page, CancellationToken ct);
    Task<Guid> Create(Guid actor, Guid cohort, DateTimeOffset startsAt, string title, string content, CancellationToken ct);
    Task Update(Guid actor, Guid meeting, DateTimeOffset startsAt, string title, string content, CancellationToken ct);
    Task Archive(Guid actor, Guid meeting, CancellationToken ct);
    Task RecordAttendance(Guid actor, Guid meeting, IReadOnlyList<AttendanceEntryInput> records, CancellationToken ct);
}
