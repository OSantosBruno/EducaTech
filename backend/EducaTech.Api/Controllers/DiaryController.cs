using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1"), Authorize]
public sealed class DiaryController(IDiaryRepository repository, DiaryService service) : ControllerBase
{
    private Guid Actor => Guid.Parse(User.FindFirstValue("sub")!);
    private static int Page(int page) => page is > 0 and <= 10000 ? page : throw new BusinessException("Página deve estar entre 1 e 10000.");
    private static Guid Id(Guid id) => id != Guid.Empty ? id : throw new BusinessException("Identificador inválido.");

    [HttpGet("cohorts/{id}/meetings")]
    public async Task<ActionResult<IReadOnlyList<MeetingDto>>> Meetings(Guid id, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.Meetings(Actor, Id(id), Page(page), ct));

    [HttpPost("cohorts/{id}/meetings"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Create(Guid id, MeetingInput input, CancellationToken ct) =>
        StatusCode(201, new { id = await service.Create(Actor, Id(id), input, ct) });

    [HttpGet("meetings/{id}")]
    public async Task<ActionResult<MeetingDto>> Meeting(Guid id, CancellationToken ct) =>
        Ok(await repository.Meeting(Actor, Id(id), ct));

    [HttpPut("meetings/{id}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Update(Guid id, MeetingInput input, CancellationToken ct)
    {
        await service.Update(Actor, Id(id), input, ct); return NoContent();
    }

    [HttpDelete("meetings/{id}"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> Archive(Guid id, CancellationToken ct)
    {
        await repository.Archive(Actor, Id(id), ct); return NoContent();
    }

    [HttpGet("meetings/{id}/attendance"), Authorize(Policy = "Staff")]
    public async Task<ActionResult<IReadOnlyList<AttendanceRowDto>>> Attendance(Guid id, [FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.Attendance(Actor, Id(id), Page(page), ct));

    [HttpPut("meetings/{id}/attendance"), Authorize(Policy = "Staff")]
    public async Task<IActionResult> RecordAttendance(Guid id, AttendanceBatchInput input, CancellationToken ct)
    {
        await service.RecordAttendance(Actor, Id(id), input, ct); return NoContent();
    }

    [HttpGet("me/attendance")]
    public async Task<ActionResult<IReadOnlyList<PersonalAttendanceDto>>> Mine([FromQuery] int page = 1, CancellationToken ct = default) =>
        Ok(await repository.MyAttendance(Actor, Page(page), ct));
}
