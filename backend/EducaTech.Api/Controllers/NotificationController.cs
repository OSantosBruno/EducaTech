using System.Security.Claims;
using EducaTech.Application;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

// Notificações internas (sino) e busca global. Cada usuário só vê e altera o que é seu ou o que pode acessar.
[ApiController, Route("api/v1"), Authorize]
public sealed class NotificationController(NotificationService notifications, SearchService search) : ControllerBase
{
    private Guid Actor => Guid.Parse(User.FindFirstValue("sub")!);

    [HttpGet("me/notifications")]
    public async Task<ActionResult<NotificationPage>> Notifications([FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await notifications.Page(Actor, page, ct));

    // Ids de outra conta são ignorados; sem ids, marca todas as do usuário como lidas.
    [HttpPost("me/notifications/read")]
    public async Task<IActionResult> MarkRead(NotificationReadInput input, CancellationToken ct)
    {
        await notifications.MarkRead(Actor, input, ct); return NoContent();
    }

    [HttpGet("search")]
    public async Task<ActionResult<SearchResultDto>> Search([FromQuery] string? q, CancellationToken ct) =>
        Ok(await search.Search(Actor, q, ct));
}
