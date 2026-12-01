using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class AuthService(IUserRepository users, ISessionRepository sessions,
    IPasswordService passwords, ITokenService tokens, IEmailDomainRepository domains, IAccountRepository accounts)
{
    // Hash válido também para usuários inexistentes: evita desvio trivial no custo de verificação.
    private static readonly User Dummy = new(Guid.Empty, "Dummy", "dummy@invalid.local", "", UserRole.Student);
    private static string? cachedDummyHash;
    private static readonly object DummyLock = new();
    private readonly string dummyHash = GetDummyHash(passwords);
    private static string GetDummyHash(IPasswordService passwords)
    {
        lock (DummyLock) return cachedDummyHash ??= passwords.Hash(Dummy, Guid.NewGuid().ToString());
    }

    public const string RegisteredMessage = "Enviamos um link de confirmação para o seu e-mail. Abra o link para ativar a conta.";

    // Limite por conta (NIST SP 800-63B §5.2.2): complementa o limite por IP, que um atacante distribui.
    public const int MaxLoginFailures = 20;
    public static readonly TimeSpan LoginFailureWindow = TimeSpan.FromMinutes(15);

    // Aluno novo entra direto (a confirmação só é exigida para emitir certificado); conta institucional é criada
    // sem sessão e depende de aprovação e confirmação. O link de confirmação sai pela fila de e-mail na mesma transação.
    // E-mail já cadastrado recebe a mesma resposta (sem revelar quem tem conta) e o dono é avisado por e-mail.
    public async Task<SessionResult?> Register(RegisterRequest input, CancellationToken ct)
    {
        Guard.Password(input.Password, input.Email, input.Name);
        if (input.Profile is not null) AcademicService.ValidateProfile(input.Profile);
        var user = User.Register(input.Name, input.Email, new EmailAccessPolicy(await domains.List(ct)));
        // O hash é calculado nos dois casos para o tempo de resposta não indicar se o e-mail existe.
        user.SetPasswordHash(passwords.Hash(user, input.Password));
        if (await users.FindByEmail(user.Email, ct) is { } existing)
        {
            // Conta ainda não confirmada recebe de novo o link; conta ativa recebe o aviso de tentativa de cadastro.
            await accounts.RequestEmail(user.Email, existing.EmailConfirmed ? "account_exists" : "confirm_email", ct);
            return null;
        }
        await users.Create(user, ct, input.Profile);
        return user is { Role: UserRole.Student, Active: true } ? await CreateSession(user, ct) : null;
    }

    public async Task<SessionResult> Login(LoginRequest input, CancellationToken ct)
    {
        var email = Guard.Email(input.Email);
        if (input.Password is null || input.Password.Length > 128)
            throw new BusinessException("Credenciais inválidas.", 401);
        var key = tokens.HashToken(email);
        if (await accounts.RecentLoginFailures(key, LoginFailureWindow, ct) >= MaxLoginFailures)
            throw new BusinessException("Muitas tentativas para esta conta. Aguarde 15 minutos ou use \"Esqueci minha senha\".", 429, "account_throttled");
        var user = await users.FindByEmail(email, ct);
        var candidate = user ?? new User(Guid.Empty, "Dummy", "dummy@invalid.local", dummyHash, UserRole.Student);
        var valid = passwords.Verify(candidate, input.Password);
        if (user is null || !valid)
        {
            await accounts.RecordLoginFailure(key, ct);
            throw new BusinessException("Credenciais inválidas.", 401);
        }
        await accounts.ClearLoginFailures(key, ct);
        // A situação da conta só é revelada a quem provou conhecer a senha.
        if (user.PendingApproval)
            throw new BusinessException("Sua conta institucional aguarda a aprovação da administração.", 403, "approval_pending");
        if (!user.Active)
            throw new BusinessException("Credenciais inválidas.", 401);
        // Aluno entra sem confirmar (a confirmação só é exigida para emitir certificado); demais perfis precisam confirmar.
        if (!user.EmailConfirmed && user.Role != UserRole.Student)
            throw new BusinessException("Confirme seu e-mail pelo link que enviamos. Se não encontrar a mensagem, peça um novo envio.", 403, "email_not_confirmed");
        return await CreateSession(user, ct);
    }

    public async Task ConfirmEmail(ConfirmEmailRequest input, CancellationToken ct)
    {
        if (!await accounts.ConfirmEmail(tokens.HashToken(OneTimeToken(input.Token)), ct))
            throw new BusinessException("Link de confirmação inválido, expirado ou já usado. Peça um novo envio.");
    }

    // Resposta sempre igual: não revela se o e-mail existe ou se já foi confirmado.
    public Task ResendConfirmation(EmailRequest input, CancellationToken ct) =>
        accounts.RequestEmail(Guard.Email(input.Email), "confirm_email", ct);

    public Task RequestPasswordReset(EmailRequest input, CancellationToken ct) =>
        accounts.RequestEmail(Guard.Email(input.Email), "password_reset", ct);

    // A nova senha é validada antes de consumir o token; trocar a senha revoga todas as sessões.
    public async Task ResetPassword(PasswordResetConfirmRequest input, CancellationToken ct)
    {
        const string invalid = "Link de recuperação inválido, expirado ou já usado. Peça um novo.";
        var hash = tokens.HashToken(OneTimeToken(input.Token));
        var user = await accounts.FindByOpenToken(hash, "reset", ct) ?? throw new BusinessException(invalid);
        Guard.Password(input.Password, user.Email, user.Name);
        if (!await accounts.ResetPassword(hash, user.Id, passwords.Hash(user, input.Password), ct))
            throw new BusinessException(invalid);
    }

    private static string OneTimeToken(string? token) =>
        token is { Length: > 0 and <= 128 } ? token : throw new BusinessException("Link inválido.");

    public async Task<SessionResult> Refresh(string? token, CancellationToken ct)
    {
        if (string.IsNullOrWhiteSpace(token) || token.Length > 256)
            throw new BusinessException("Sessão inválida. Entre novamente.", 401);
        var next = tokens.NewRefreshToken();
        var session = await sessions.Rotate(tokens.HashToken(token), tokens.HashToken(next), ct);
        var user = session is null ? null : await users.FindById(session.UserId, ct);
        if (user is null || !user.Active)
            throw new BusinessException("Sessão expirada. Entre novamente.", 401);
        var access = tokens.Issue(user);
        return new(access.Token, next, access.ExpiresAt, ToDto(user));
    }

    public Task Logout(string? token, CancellationToken ct) => string.IsNullOrWhiteSpace(token)
        ? Task.CompletedTask : sessions.Revoke(tokens.HashToken(token), ct);

    private async Task<SessionResult> CreateSession(User user, CancellationToken ct)
    {
        var refresh = tokens.NewRefreshToken();
        await sessions.Create(user.Id, tokens.HashToken(refresh), Guid.NewGuid(), ct);
        var access = tokens.Issue(user);
        return new(access.Token, refresh, access.ExpiresAt, ToDto(user));
    }

    public static UserDto ToDto(User user) => new(user.Id, user.Name, user.Email, user.Role.ToString(), user.Active, user.EmailConfirmed, user.PendingApproval);
}

// Exclusão de conta a pedido (LGPD, art. 18, VI), por anonimização imediata.
// A senha da conta é trocada pelo hash de uma senha aleatória que ninguém conhece.
public sealed class AccountDeletionService(IUserRepository users, IPasswordService passwords, ITokenService tokens)
{
    // O titular confirma com a senha atual; a mensagem não usa 401 para o cliente não tentar renovar a sessão.
    public async Task DeleteOwn(Guid user, DeleteAccountRequest input, CancellationToken ct)
    {
        var account = await users.FindById(user, ct) ?? throw new BusinessException("Usuário não encontrado.", 404);
        if (input.Password is not { Length: > 0 and <= 128 } || !passwords.Verify(account, input.Password))
            throw new BusinessException("Senha incorreta. A conta não foi excluída.");
        await users.Anonymize(user, user, UnusableHash(account), ct);
    }

    public async Task DeleteByAdmin(Guid actor, Guid target, CancellationToken ct)
    {
        if (actor == target) throw new BusinessException("Para excluir a própria conta, use Meus dados.", 409);
        var account = await users.FindById(target, ct) ?? throw new BusinessException("Usuário não encontrado.", 404);
        await users.Anonymize(actor, target, UnusableHash(account), ct);
    }

    private string UnusableHash(User account) => passwords.Hash(account, tokens.NewOneTimeToken());
}

// Lista de domínios de e-mail que definem o perfil inicial do cadastro público.
public sealed class EmailDomainService(IEmailDomainRepository repository)
{
    public async Task<IReadOnlyList<EmailDomainDto>> List(CancellationToken ct) => ToDto(await repository.List(ct));

    public async Task<IReadOnlyList<EmailDomainDto>> Replace(Guid actor, IReadOnlyList<EmailDomainDto>? input, CancellationToken ct)
    {
        if (input is null || input.Any(x => x is null)) throw new BusinessException("Informe a lista de domínios.");
        var policy = new EmailAccessPolicy(input.Select(x => new EmailDomainRule(x.Domain, ParseRole(x.Role))));
        await repository.Replace(actor, policy.Rules, ct);
        return ToDto(policy.Rules);
    }

    private static UserRole ParseRole(string? role) =>
        Enum.TryParse<UserRole>(role, out var parsed) && Enum.IsDefined(parsed) && role == parsed.ToString()
            ? parsed : throw new BusinessException("Perfil inválido para o domínio.");

    private static IReadOnlyList<EmailDomainDto> ToDto(IEnumerable<EmailDomainRule> rules) =>
        rules.OrderBy(rule => rule.Domain, StringComparer.Ordinal).Select(rule => new EmailDomainDto(rule.Domain, rule.Role.ToString())).ToList();
}

// Monta e envia os e-mails da fila. O token é gerado no envio e só o hash fica no banco.
public sealed class AccountEmailService(IEmailOutboxRepository outbox, IEmailSender sender, ITokenService tokens, EmailLinkSettings links)
{
    public static readonly TimeSpan ConfirmValidity = TimeSpan.FromHours(24);
    public static readonly TimeSpan ResetValidity = TimeSpan.FromMinutes(30);

    public async Task<int> DeliverPending(CancellationToken ct)
    {
        var delivered = 0;
        foreach (var item in await outbox.Lease(10, ct))
        {
            if (!item.StillNeeded) { await outbox.MarkSent(item.Id, null, ct); continue; }
            try
            {
                if (item.Template == "account_exists")
                {
                    // Aviso sem link: nada a confirmar, só orientar o dono da conta.
                    await sender.Send(Compose(item, null), ct);
                    await outbox.MarkSent(item.Id, null, ct);
                    delivered++;
                    continue;
                }
                var reset = item.Template == "password_reset";
                var token = tokens.NewOneTimeToken();
                var tokenId = await outbox.IssueToken(item, tokens.HashToken(token), DateTimeOffset.UtcNow + (reset ? ResetValidity : ConfirmValidity), ct);
                await sender.Send(Compose(item, token), ct);
                await outbox.MarkSent(item.Id, tokenId, ct);
                delivered++;
            }
            catch (Exception ex) when (ex is not OperationCanceledException)
            {
                // Só o tipo do erro é guardado: mensagens de SMTP podem conter o endereço.
                await outbox.MarkFailed(item.Id, ex.GetType().Name, ct);
            }
        }
        return delivered;
    }

    // Os textos não incluem o nome informado no cadastro (ver OutboxEmail).
    private EmailMessage Compose(OutboxEmail item, string? token)
    {
        var baseUrl = links.PublicUrl.TrimEnd('/');
        return item.Template switch
        {
            "password_reset" => new(item.Email, "Recuperação de senha da EducaTech",
                $"Olá!\n\nRecebemos um pedido para criar uma nova senha. Abra o link abaixo em até 30 minutos:\n\n{baseUrl}/#nova-senha/{token}\n\nO link só funciona uma vez. Se você não fez o pedido, ignore esta mensagem: sua senha continua a mesma.\n\nEducaTech"),
            "account_exists" => new(item.Email, "Tentativa de cadastro na EducaTech",
                $"Olá!\n\nAlguém tentou criar uma conta na EducaTech com este e-mail, que já está cadastrado.\n\nSe foi você, entre normalmente em {baseUrl}/#login ou use \"Esqueci minha senha\" na tela de acesso para criar uma nova senha.\n\nSe não foi você, ignore esta mensagem: nada foi alterado na sua conta.\n\nEducaTech"),
            _ => new(item.Email, "Confirme seu e-mail na EducaTech",
                $"Olá!\n\nPara confirmar seu e-mail na EducaTech, abra o link abaixo em até 24 horas:\n\n{baseUrl}/#confirmar/{token}\n\nA confirmação libera a emissão de certificados (e, nas contas institucionais, o acesso).\n\nO link só funciona uma vez. Se você não criou esta conta, ignore esta mensagem.\n\nEducaTech"),
        };
    }
}

// Endereço público usado nos links dos e-mails (a Web servida pela API).
public sealed record EmailLinkSettings(string PublicUrl);

public sealed class LearningService(ILearningRepository repository, GradingPolicy grading)
{
    public Task<Guid> SaveCourse(Guid actor, Guid? id, CourseInput input, CancellationToken ct) =>
        repository.SaveCourse(actor, id, new Course(input.Title, input.Description, input.Published, input.Sequential, input.WorkloadHours,
            input.Color, input.Icon), ct);

    public Task<Guid> SaveLesson(Guid actor, Guid course, LessonInput input, CancellationToken ct)
    {
        Guard.Text(input.ModuleTitle, 160, "Módulo");
        Guard.Text(input.Title, 160, "Aula");
        ContentText.Validate(input.Content, input.ContentFormat, 40000, "Conteúdo");
        if (input.Position < 1 || input.Position > 10000) throw new BusinessException("Posição inválida.");
        return repository.SaveLesson(actor, course, input, ct);
    }

    public Task<Guid> CreateAssessment(Guid actor, Guid course, AssessmentInput input, CancellationToken ct)
    {
        ValidateConfig(input.Title, input.TimeLimitMinutes, input.DrawCount, input.MaxAttempts);
        if (input.Questions is null || input.Questions.Count is < 1 or > 50)
            throw new BusinessException("Informe de 1 a 50 questões.");
        foreach (var question in input.Questions) ValidateQuestion(question);
        if (input.DrawCount > input.Questions.Count)
            throw new BusinessException("O sorteio não pode ser maior que o banco de questões.");
        return repository.CreateAssessment(actor, course, input, ct);
    }

    public Task ConfigureAssessment(Guid actor, Guid assessment, AssessmentConfigInput input, CancellationToken ct)
    {
        ValidateConfig(input.Title, input.TimeLimitMinutes, input.DrawCount, input.MaxAttempts);
        return repository.ConfigureAssessment(actor, assessment, input, ct);
    }

    // Criar (assessment informado) ou editar (replaces informado) gera sempre uma linha nova: versionamento.
    public Task<Guid> SaveQuestion(Guid actor, Guid? assessment, Guid? replaces, QuestionInput input, CancellationToken ct)
    {
        ValidateQuestion(input);
        return repository.SaveQuestion(actor, assessment, replaces, input, ct);
    }

    private static void ValidateConfig(string title, int timeLimit, int? drawCount, int maxAttempts)
    {
        Guard.Text(title, 160, "Avaliação");
        if (timeLimit is < 1 or > 180) throw new BusinessException("Duração deve estar entre 1 e 180 minutos.");
        if (drawCount is < 1 or > 50) throw new BusinessException("Sorteie de 1 a 50 questões, ou deixe vazio para usar todas.");
        if (maxAttempts is < 1 or > 20) throw new BusinessException("Permita de 1 a 20 tentativas por aluno.");
    }

    private static void ValidateQuestion(QuestionInput? question)
    {
        if (question is null) throw new BusinessException("Questão inválida.");
        Guard.Text(question.Prompt, 4000, "Enunciado");
        if (question.Explanation is { Length: > 2000 }) throw new BusinessException("Explicação: até 2000 caracteres.");
        if (question.Options is null || question.Options.Count is < 2 or > 6
            || question.Options.Any(x => x is null) || question.Options.Count(x => x.Correct) != 1)
            throw new BusinessException("Cada questão deve ter de 2 a 6 alternativas e uma correta.");
        foreach (var option in question.Options) Guard.Text(option.Text, 2000, "Alternativa");
    }

    public async Task<AttemptDto> Submit(Guid user, Guid assessment, SubmitAttemptRequest input, CancellationToken ct)
    {
        if (input.OperationId == Guid.Empty || input.Answers is null || input.Answers.Count > 50
            || input.Answers.Any(x => x is null)
            || input.Answers.Select(x => x.QuestionId).Distinct().Count() != input.Answers.Count)
            throw new BusinessException("Respostas ou identificador de operação inválidos.");
        var attempt = await repository.Submit(user, assessment, input, ct);
        return attempt with { Passed = grading.IsPassing(attempt.Score) };
    }

    public async Task<IReadOnlyList<AttemptDto>> Attempts(Guid user, CancellationToken ct, int limit = 100) =>
        (await repository.Attempts(user, ct, limit)).Select(attempt => attempt with { Passed = grading.IsPassing(attempt.Score) }).ToList();

    public async Task<SyncResult> Sync(Guid user, SyncRequest input, CancellationToken ct)
    {
        if (input.Operations is null || input.Operations.Count > 100 || input.Operations.Any(x => x is null))
            throw new BusinessException("Envie até 100 operações por sincronização.");
        List<SyncItem> results = [];
        foreach (var operation in input.Operations)
        {
            try
            {
                if (operation.OperationId == Guid.Empty || operation.LessonId == Guid.Empty)
                    throw new BusinessException("Identificador inválido.");
                if (operation.Kind == "undo") await repository.Undo(user, operation, ct);
                else if (operation.Kind == "complete") await repository.Complete(user, operation, ct);
                else throw new BusinessException("Tipo de operação inválido.");
                results.Add(new(operation.OperationId, true, null));
            }
            catch (BusinessException ex) { results.Add(new(operation.OperationId, false, ex.Message)); }
        }
        return new(results, await repository.Enrollments(user, false, ct), DateTimeOffset.UtcNow);
    }
}

// Exportação dos dados do próprio titular (LGPD). Reaproveita as consultas já filtradas pelo usuário logado.
public sealed class PersonalDataService(IAcademicRepository academic, ILearningRepository learning, LearningService learningService,
    INotificationRepository notifications, IPersonalDataRepository personalData)
{
    public Task<IReadOnlyList<PersonalEnrollmentChangeDto>> EnrollmentChanges(Guid user, CancellationToken ct) =>
        personalData.EnrollmentChanges(user, ct);

    public async Task<PersonalDataExport> Export(Guid user, CancellationToken ct) => new(
        DateTimeOffset.UtcNow,
        await academic.Profile(user, ct),
        await learning.Enrollments(user, true, ct),
        await academic.Performance(user, user, ct),
        await learningService.Attempts(user, ct, int.MaxValue),
        await academic.Certificates(user, ct),
        await notifications.All(user, ct),
        await personalData.History(user, ct));
}
