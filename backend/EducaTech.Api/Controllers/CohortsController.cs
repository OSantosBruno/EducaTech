using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1"), Authorize]
public sealed class CohortsController(ICohortRepository repository, CohortService service) : ControllerBase
{
    private Guid Actor => Guid.Parse(User.FindFirstValue("sub")!);
    private static int Page(int page) => page is > 0 and <= 10000 ? page : throw new BusinessException("Página deve estar entre 1 e 10000.");
    private static Guid Id(Guid id) => id != Guid.Empty ? id : throw new BusinessException("Identificador inválido.");

    [HttpGet("courses/{courseId}/cohorts")]
    public async Task<ActionResult<IReadOnlyList<CohortDto>>> CourseCohorts(Guid courseId, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.CourseCohorts(Actor, Id(courseId), Page(page), ct));

    [HttpGet("me/cohorts")]
    public async Task<ActionResult<IReadOnlyList<CohortDto>>> Mine([FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.MyCohorts(Actor, Page(page), ct));

    [HttpPost("courses/{courseId}/cohorts"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Create(Guid courseId, CohortInput input, CancellationToken ct) =>
        StatusCode(201, new { id = await service.Create(Actor, Id(courseId), input, ct) });

    [HttpGet("cohorts/{id}")]
    public async Task<ActionResult<CohortDto>> Cohort(Guid id, CancellationToken ct) =>
        Ok(await repository.Cohort(Actor, Id(id), ct));

    [HttpPut("cohorts/{id}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Update(Guid id, CohortInput input, CancellationToken ct)
    {
        await service.Update(Actor, Id(id), input, ct); return NoContent();
    }

    [HttpDelete("cohorts/{id}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Archive(Guid id, CancellationToken ct)
    {
        await repository.Archive(Actor, Id(id), ct); return NoContent();
    }

    [HttpGet("cohorts/{id}/members"), Authorize(Policy = "Staff")]
    public async Task<ActionResult<IReadOnlyList<CohortMemberDto>>> Members(Guid id, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.Members(Actor, Id(id), Page(page), ct));

    [HttpGet("cohorts/{id}/candidates"), Authorize(Policy = "Staff")]
    public async Task<ActionResult<IReadOnlyList<CohortCandidateDto>>> Candidates(Guid id, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.Candidates(Actor, Id(id), Page(page), ct));

    [HttpPost("cohorts/{id}/members"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> AddMember(Guid id, CohortMemberInput input, CancellationToken ct)
    {
        await repository.AddMember(Actor, Id(id), Id(input.UserId), ct); return NoContent();
    }

    [HttpDelete("cohorts/{id}/members/{userId}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> RemoveMember(Guid id, Guid userId, CancellationToken ct)
    {
        await repository.RemoveMember(Actor, Id(id), Id(userId), ct); return NoContent();
    }
}
