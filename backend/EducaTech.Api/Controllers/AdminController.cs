using System.Security.Claims;
using EducaTech.Application;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1/admin"), Authorize(Policy = "Admin")]
public sealed class AdminController(EmailDomainService domains) : ControllerBase
{
    [HttpGet("email-domains")]
    public async Task<ActionResult<IReadOnlyList<EmailDomainDto>>> EmailDomains(CancellationToken ct) => Ok(await domains.List(ct));

    [HttpPut("email-domains")]
    public async Task<ActionResult<IReadOnlyList<EmailDomainDto>>> SaveEmailDomains(IReadOnlyList<EmailDomainDto> input, CancellationToken ct) =>
        Ok(await domains.Replace(Guid.Parse(User.FindFirstValue("sub")!), input, ct));
}
