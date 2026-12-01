namespace EducaTech.Application;

public sealed record LessonAttachmentDto(Guid Id, Guid LessonId, string FileName, int ByteLength, bool Archived, DateTimeOffset CreatedAt);
public sealed record AttachmentListDto(bool CanManage, IReadOnlyList<LessonAttachmentDto> Items);
public sealed record AttachmentContent(string FileName, byte[] Content);

public interface IAttachmentRepository
{
    Task<AttachmentListDto> List(Guid actor, Guid lesson, int page, CancellationToken ct);
    Task DemandUpload(Guid actor, Guid lesson, CancellationToken ct);
    Task<Guid> Create(Guid actor, Guid lesson, string fileName, byte[] content, CancellationToken ct);
    Task<AttachmentContent> Content(Guid actor, Guid attachment, CancellationToken ct);
    Task Archive(Guid actor, Guid attachment, CancellationToken ct);
}
