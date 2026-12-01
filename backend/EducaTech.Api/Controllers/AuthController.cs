using System.Security.Claims;
using EducaTech.Application;
using EducaTech.Domain;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace EducaTech.Api.Controllers;

[ApiController, Route("api/v1/auth")]
public sealed class AuthController(AuthService service, AccountDeletionService deletion, IUserRepository users, IWebHostEnvironment environment, ILogger<AuthController> logger) : ControllerBase
{
    private const string CookieName = "educatech.refresh";
    private string Client()
    {
        var client = Request.Headers["X-EducaTech-Client"].ToString();
        if (client is not ("web" or "native")) throw new BusinessException("Informe X-EducaTech-Client: web ou native.");
        // Custom header + JSON exigem preflight; não há CORS habilitado. Cookies são SameSite=Strict.
        if (Request.Headers.TryGetValue("Origin", out var origin) && origin.ToString() != $"{Request.Scheme}://{Request.Host}")
            throw new BusinessException("Origem não autorizada.", 403);
        if (Request.Headers["Sec-Fetch-Site"] == "cross-site") throw new BusinessException("Origem não autorizada.", 403);
        return client;
    }
    private string? RefreshToken(RefreshRequest? input, string client) => client == "web" ? Request.Cookies[CookieName] : input?.RefreshToken;
    private SessionDto Result(SessionResult session, string client)
    {
        if (client == "web") Response.Cookies.Append(CookieName, session.RefreshToken, new CookieOptions
        {
            HttpOnly = true,
            Secure = !environment.IsDevelopment() || Request.IsHttps,
            SameSite = SameSiteMode.Strict,
            Path = "/api/v1/auth",
            MaxAge = TimeSpan.FromDays(7),
            IsEssential = true
        });
        return new(session.AccessToken, client == "native" ? session.RefreshToken : null, session.ExpiresAt, session.User);
    }

    // Aluno novo entra direto (200, sessão como no login); e-mail já cadastrado ou conta institucional pendente
    // recebem a mesma resposta 202, sem sessão.
    [HttpPost("register"), AllowAnonymous, EnableRateLimiting("auth")]
    [ProducesResponseType<SessionDto>(200)]
    [ProducesResponseType<PendingRegistrationDto>(202)]
    public async Task<IActionResult> Register(RegisterRequest input, CancellationToken ct)
    {
        var client = Client();
        var session = await service.Register(input, ct);
        return session is null
            ? StatusCode(202, new PendingRegistrationDto(true, AuthService.RegisteredMessage))
            : Ok(Result(session, client));
    }
    [HttpPost("confirm-email"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<IActionResult> ConfirmEmail(ConfirmEmailRequest input, CancellationToken ct)
    {
        Client(); await service.ConfirmEmail(input, ct); return NoContent();
    }
    // Respostas idênticas para e-mail existente ou não, para não revelar quem tem conta.
    [HttpPost("confirm-email/resend"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<IActionResult> ResendConfirmation(EmailRequest input, CancellationToken ct)
    {
        Client(); await service.ResendConfirmation(input, ct); return Accepted();
    }
    [HttpPost("password-reset"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<IActionResult> PasswordReset(EmailRequest input, CancellationToken ct)
    {
        Client(); await service.RequestPasswordReset(input, ct); return Accepted();
    }
    [HttpPost("password-reset/confirm"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<IActionResult> PasswordResetConfirm(PasswordResetConfirmRequest input, CancellationToken ct)
    {
        Client(); await service.ResetPassword(input, ct); return NoContent();
    }
    [HttpPost("login"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<ActionResult<SessionDto>> Login(LoginRequest input, CancellationToken ct)
    {
        var client = Client(); return Ok(Result(await service.Login(input, ct), client));
    }
    [HttpPost("refresh"), AllowAnonymous, EnableRateLimiting("auth")]
    public async Task<ActionResult<SessionDto>> Refresh(RefreshRequest? input, CancellationToken ct)
    {
        var client = Client(); return Ok(Result(await service.Refresh(RefreshToken(input, client), ct), client));
    }
    [HttpPost("logout"), AllowAnonymous]
    public async Task<IActionResult> Logout(RefreshRequest? input, CancellationToken ct)
    {
        var client = Client(); await service.Logout(RefreshToken(input, client), ct);
        DeleteRefreshCookie();
        return NoContent();
    }
    // LGPD: o titular exclui a própria conta (anonimização imediata), confirmando com a senha.
    // Fica em /auth para exigir o cabeçalho do cliente e a mesma origem, e para apagar o cookie de sessão.
    [HttpPost("delete-account"), Authorize, EnableRateLimiting("auth")]
    public async Task<IActionResult> DeleteAccount(DeleteAccountRequest input, CancellationToken ct)
    {
        Client();
        var user = Guid.Parse(User.FindFirstValue("sub")!);
        await deletion.DeleteOwn(user, input, ct);
        DeleteRefreshCookie();
        logger.LogInformation("Conta {UserId} excluída (anonimizada) pelo próprio titular", user);
        return NoContent();
    }
    private void DeleteRefreshCookie() =>
        Response.Cookies.Delete(CookieName, new CookieOptions { Path = "/api/v1/auth", Secure = !environment.IsDevelopment() || Request.IsHttps, SameSite = SameSiteMode.Strict });
    [HttpGet("me"), Authorize]
    public async Task<ActionResult<UserDto>> Me(CancellationToken ct)
    {
        var user = await users.FindById(Guid.Parse(User.FindFirstValue("sub")!), ct);
        return user is null ? NotFound() : Ok(AuthService.ToDto(user));
    }
}
