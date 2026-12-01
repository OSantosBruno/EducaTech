using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class AttachmentService(IAttachmentRepository repository)
{
    public Task<Guid> Create(Guid actor, Guid lesson, string fileName, byte[] content, CancellationToken ct)
    {
        AttachmentPolicy.ValidateContent(content);
        return repository.Create(actor, lesson, AttachmentPolicy.FileName(fileName), content, ct);
    }
}
