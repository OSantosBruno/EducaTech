using System.Net;
using System.Net.Mail;
using System.Net.Mime;
using System.Text;
using EducaTech.Application;
using Microsoft.Extensions.Options;

namespace EducaTech.Infrastructure;

public sealed class EmailSettings
{
    // SMTP (por exemplo, Mailpit na apresentação) ou pasta local de arquivos .eml. Sem nenhum dos dois, nada é enviado.
    public string SmtpHost { get; set; } = "";
    public int SmtpPort { get; set; } = 1025;
    public bool EnableSsl { get; set; }
    public string User { get; set; } = "";
    public string Password { get; set; } = "";
    public string PickupDirectory { get; set; } = "";
    public string From { get; set; } = "nao-responda@educatech.local";
    public string FromName { get; set; } = "EducaTech";
    public string PublicUrl { get; set; } = "http://localhost:5080";
    public int PollSeconds { get; set; } = 5;
}

// Fila no PostgreSQL. A reserva usa SKIP LOCKED e um prazo, então várias instâncias da API não enviam o mesmo e-mail.
public sealed class EmailOutboxRepository(Database db) : IEmailOutboxRepository
{
    private static readonly TimeSpan[] Backoff = [TimeSpan.FromMinutes(1), TimeSpan.FromMinutes(5), TimeSpan.FromMinutes(15), TimeSpan.FromMinutes(60)];
    private const int MaxAttempts = 5;

    public Task<IReadOnlyList<OutboxEmail>> Lease(int limit, CancellationToken ct) => db.Write<IReadOnlyList<OutboxEmail>>(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c, """
            UPDATE saai.email_outbox o SET next_attempt_at=clock_timestamp()+interval '2 minutes'
            FROM saai.users u
            WHERE o.id IN (SELECT id FROM saai.email_outbox WHERE sent_at IS NULL AND failed_at IS NULL
                AND next_attempt_at<=clock_timestamp() ORDER BY next_attempt_at LIMIT $1 FOR UPDATE SKIP LOCKED)
            AND u.id=o.user_id
            RETURNING o.id,o.user_id,o.template,u.email,
                CASE WHEN o.template='confirm_email' THEN u.email_confirmed_at IS NULL AND u.active ELSE u.active END
            """, limit);
        await using var r = await cmd.ExecuteReaderAsync(ct);
        List<OutboxEmail> result = [];
        while (await r.ReadAsync(ct))
            result.Add(new(r.GetGuid(0), r.GetGuid(1), r.GetString(2), r.GetString(3), r.GetBoolean(4)));
        return result;
    }, ct);

    public Task<Guid> IssueToken(OutboxEmail item, string tokenHash, DateTimeOffset expiresAt, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c,
            "INSERT INTO saai.email_tokens(user_id,purpose,token_hash,expires_at) VALUES($1,$2,$3,$4) RETURNING id",
            item.UserId, item.Template == "password_reset" ? "reset" : "confirm", tokenHash, expiresAt.UtcDateTime);
        return (Guid)(await cmd.ExecuteScalarAsync(ct))!;
    }, ct);

    // Só o link mais recente vale: tokens anteriores do mesmo tipo são encerrados depois do envio.
    public Task MarkSent(Guid item, Guid? token, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using (var sent = Database.Command(c, "UPDATE saai.email_outbox SET sent_at=clock_timestamp() WHERE id=$1", item))
            await sent.ExecuteNonQueryAsync(ct);
        if (token is null) return 0;
        await using var revoke = Database.Command(c, """
            UPDATE saai.email_tokens t SET used_at=clock_timestamp() FROM saai.email_tokens issued
            WHERE issued.id=$1 AND t.user_id=issued.user_id AND t.purpose=issued.purpose AND t.id<>issued.id AND t.used_at IS NULL
            """, token.Value);
        return await revoke.ExecuteNonQueryAsync(ct);
    }, ct);

    // Novas tentativas em 1, 5, 15 e 60 minutos; depois de 5 falhas a mensagem fica marcada como falha.
    public Task MarkFailed(Guid item, string error, CancellationToken ct) => db.Write(Guid.Empty, async c =>
    {
        await using var cmd = Database.Command(c, """
            UPDATE saai.email_outbox SET attempts=attempts+1,last_error=left($2,200),
            failed_at=CASE WHEN attempts+1>=$3 THEN clock_timestamp() END,
            next_attempt_at=clock_timestamp()+make_interval(mins=>($4::int[])[least(attempts+1,4)])
            WHERE id=$1
            """, item, error, MaxAttempts, Backoff.Select(x => (int)x.TotalMinutes).ToArray());
        return await cmd.ExecuteNonQueryAsync(ct);
    }, ct);
}

// System.Net.Mail, sem pacote externo: SMTP quando configurado; senão grava .eml na pasta local.
public sealed class SmtpEmailSender(IOptions<EmailSettings> options) : IEmailSender
{
    private readonly EmailSettings settings = options.Value;

    public bool Configured => settings.SmtpHost.Length > 0 || settings.PickupDirectory.Length > 0;

    public async Task Send(EmailMessage message, CancellationToken ct)
    {
        using var mail = new MailMessage(new MailAddress(settings.From, settings.FromName, Encoding.UTF8), new MailAddress(message.To))
        {
            Subject = message.Subject,
            SubjectEncoding = Encoding.UTF8,
            Body = message.Body,
            BodyEncoding = Encoding.UTF8,
            BodyTransferEncoding = TransferEncoding.Base64,
            IsBodyHtml = false,
        };
        using var client = settings.SmtpHost.Length > 0
            ? new SmtpClient(settings.SmtpHost, settings.SmtpPort)
            {
                EnableSsl = settings.EnableSsl,
                Credentials = settings.User.Length > 0 ? new NetworkCredential(settings.User, settings.Password) : null,
            }
            : new SmtpClient
            {
                DeliveryMethod = SmtpDeliveryMethod.SpecifiedPickupDirectory,
                PickupDirectoryLocation = Directory.CreateDirectory(settings.PickupDirectory).FullName,
            };
        await client.SendMailAsync(mail, ct);
    }
}
