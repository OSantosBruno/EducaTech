using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

// Fórum por disciplina: alunos matriculados e equipe da disciplina (conferido no banco).
[ApiController, Route("api/v1"), Authorize]
public sealed class ForumController(IForumRepository repository, ForumService service) : ControllerBase
{
    private Guid Actor => Guid.Parse(User.FindFirstValue("sub")!);
    private static int Page(int page) => page is > 0 and <= 10000 ? page : throw new BusinessException("Página deve estar entre 1 e 10000.");

    [HttpGet("courses/{id:guid}/forum")]
    public async Task<ActionResult<IReadOnlyList<ForumTopicSummary>>> Topics(Guid id, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.Topics(Actor, id, Page(page), ct));

    [HttpPost("courses/{id:guid}/forum")]
    public async Task<IActionResult> CreateTopic(Guid id, ForumTopicInput input, CancellationToken ct) =>
        StatusCode(201, new { id = await service.CreateTopic(Actor, id, input, ct) });

    [HttpGet("forum/topics/{id:guid}")]
    public async Task<ActionResult<ForumTopicDto>> Topic(Guid id, CancellationToken ct) =>
        await repository.Topic(Actor, id, ct) is { } topic ? Ok(topic) : NotFound();

    [HttpPost("forum/topics/{id:guid}/posts")]
    public async Task<IActionResult> Reply(Guid id, ForumPostInput input, CancellationToken ct) =>
        StatusCode(201, new { id = await service.Reply(Actor, id, input, ct) });

    [HttpPut("forum/posts/{id:guid}")]
    public async Task<IActionResult> Edit(Guid id, ForumPostInput input, CancellationToken ct)
    {
        await service.EditPost(Actor, id, input, ct); return NoContent();
    }

    [HttpPost("forum/posts/{id:guid}/hide")]
    public async Task<IActionResult> HidePost(Guid id, ForumHideInput input, CancellationToken ct)
    {
        await service.HidePost(Actor, id, input, ct); return NoContent();
    }

    [HttpPost("forum/topics/{id:guid}/hide")]
    public async Task<IActionResult> HideTopic(Guid id, ForumHideInput input, CancellationToken ct)
    {
        await service.HideTopic(Actor, id, input, ct); return NoContent();
    }
}
