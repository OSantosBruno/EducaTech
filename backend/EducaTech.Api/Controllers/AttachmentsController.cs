using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1"), Authorize]
public sealed class AttachmentsController(IAttachmentRepository repository, AttachmentService service,
    ILogger<AttachmentsController> logger) : ControllerBase
{
    // O limite do pedido inclui cabeçalhos/boundaries; o limite do arquivo é conferido antes da alocação.
    private const long MaxRequestBytes = AttachmentPolicy.MaxByteLength + 64 * 1024;
    private Guid Actor => Guid.Parse(User.FindFirstValue("sub")!);
    private static Guid Id(Guid id) => id != Guid.Empty ? id : throw new BusinessException("Identificador inválido.");

    [HttpGet("lessons/{id:guid}/attachments")]
    public async Task<ActionResult<AttachmentListDto>> List(Guid id, [FromQuery] int page = 1, CancellationToken ct = default)
    {
        if (page is < 1 or > 10000) throw new BusinessException("Página deve estar entre 1 e 10000.");
        return Ok(await repository.List(Actor, Id(id), page, ct));
    }

    [HttpPost("lessons/{id:guid}/attachments"), Authorize(Policy = "Staff")]
    [RequestSizeLimit(MaxRequestBytes)]
    [RequestFormLimits(MultipartBodyLengthLimit = MaxRequestBytes, MemoryBufferThreshold = 64 * 1024,
        MultipartHeadersLengthLimit = 16 * 1024, ValueCountLimit = 1)]
    public async Task<IActionResult> Create(Guid id, CancellationToken ct)
    {
        await repository.DemandUpload(Actor, Id(id), ct);
        if (Request.ContentLength > MaxRequestBytes) throw new BusinessException("O PDF deve ter até 10 MiB.", 413);
        if (Request.ContentType?.StartsWith("multipart/form-data;", StringComparison.OrdinalIgnoreCase) != true)
            throw new BusinessException("Envie o PDF em multipart/form-data.", 415);
        IFormCollection form;
        try { form = await Request.ReadFormAsync(ct); }
        catch (BadHttpRequestException ex) when (ex.StatusCode == 413)
        { throw new BusinessException("O PDF deve ter até 10 MiB.", 413); }
        catch (InvalidDataException ex)
        {
            if (ex.Message.Contains("length limit", StringComparison.OrdinalIgnoreCase))
                throw new BusinessException("O pedido excede o limite permitido.", 413);
            throw new BusinessException("Envie somente um arquivo PDF no campo file.");
        }
        if (form.Count != 0 || form.Files.Count != 1 || form.Files[0].Name != "file")
            throw new BusinessException("Envie somente um arquivo PDF no campo file.");
        IFormFile file = form.Files[0];
        AttachmentPolicy.ValidateLength(file.Length);
        // Uma única matriz canônica, entregue ao Npgsql sem MemoryStream/ToArray ou cópia intermediária.
        var content = GC.AllocateUninitializedArray<byte>((int)file.Length);
        await using (var stream = file.OpenReadStream()) await stream.ReadExactlyAsync(content, ct);
        var attachment = await service.Create(Actor, id, file.FileName, content, ct);
        logger.LogInformation("Material {AttachmentId} anexado pela conta {ActorId}", attachment, Actor);
        return StatusCode(201, new { id = attachment });
    }

    [HttpGet("attachments/{id:guid}/content")]
    public async Task<IActionResult> Content(Guid id, CancellationToken ct)
    {
        var attachment = await repository.Content(Actor, Id(id), ct);
        Response.Headers["X-Content-Type-Options"] = "nosniff";
        Response.Headers["X-Frame-Options"] = "DENY";
        Response.Headers.ContentSecurityPolicy = "sandbox; default-src 'none'; base-uri 'none'; form-action 'none'";
        Response.Headers.CacheControl = "no-store";
        logger.LogInformation("Material {AttachmentId} baixado pela conta {ActorId}", id, Actor);
        return File(attachment.Content, "application/octet-stream", AttachmentPolicy.FileName(attachment.FileName));
    }

    [HttpDelete("attachments/{id:guid}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Archive(Guid id, CancellationToken ct)
    {
        await repository.Archive(Actor, Id(id), ct);
        logger.LogInformation("Material {AttachmentId} arquivado pela conta {ActorId}", id, Actor);
        return NoContent();
    }
}
