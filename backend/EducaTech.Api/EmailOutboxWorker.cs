using EducaTech.Application;
using EducaTech.Infrastructure;
using Microsoft.Extensions.Options;

namespace EducaTech.Api;

// Processa a fila de e-mails (outbox) dentro da API. Sem SMTP nem pasta configurados, as mensagens ficam pendentes.
public sealed class EmailOutboxWorker(IServiceScopeFactory scopes, IEmailSender sender, IOptions<EmailSettings> options,
    ILogger<EmailOutboxWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (!sender.Configured)
        {
            logger.LogWarning("Envio de e-mail não configurado (Email__SmtpHost ou Email__PickupDirectory). Confirmações e recuperações ficam pendentes.");
            return;
        }
        var delay = TimeSpan.FromSeconds(Math.Clamp(options.Value.PollSeconds, 1, 300));
        while (!stoppingToken.IsCancellationRequested)
        {
            try
            {
                using var scope = scopes.CreateScope();
                var delivered = await scope.ServiceProvider.GetRequiredService<AccountEmailService>().DeliverPending(stoppingToken);
                if (delivered > 0) logger.LogInformation("E-mails enviados: {Count}", delivered);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { return; }
            catch (Exception ex)
            {
                // Sem dados pessoais no log: só o tipo do erro.
                logger.LogError("Falha ao processar a fila de e-mails: {Error}", ex.GetType().Name);
            }
            await Task.Delay(delay, stoppingToken).ContinueWith(_ => { }, TaskScheduler.Default);
        }
    }
}
