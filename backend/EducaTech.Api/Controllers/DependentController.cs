using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1/me/dependents"), Authorize]
public sealed class DependentController(IDependentRepository repository, DependentService service) : ControllerBase
{
    private Guid Owner => Guid.Parse(User.FindFirstValue("sub")!);

    [HttpGet]
    public async Task<ActionResult<IReadOnlyList<DependentDto>>> List([FromQuery] int page = 1, CancellationToken ct = default)
    {
        if (page is < 1 or > 10000) throw new BusinessException("Página inválida.");
        return Ok(await repository.List(Owner, page, ct));
    }

    [HttpPost]
    public async Task<IActionResult> Create(DependentInput input, CancellationToken ct) =>
        StatusCode(201, new { id = await service.Create(Owner, input, ct) });

    [HttpPut("{id:guid}")]
    public async Task<IActionResult> Update(Guid id, DependentInput input, CancellationToken ct)
    {
        await service.Update(Owner, id, input, ct);
        return NoContent();
    }

    [HttpDelete("{id:guid}")]
    public async Task<IActionResult> Archive(Guid id, CancellationToken ct)
    {
        await repository.Archive(Owner, id, ct);
        return NoContent();
    }
}
