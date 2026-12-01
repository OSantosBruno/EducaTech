using EducaTech.Domain;

namespace EducaTech.Application;

public sealed class AcademicService(IAcademicRepository repository, RiskPolicy risk)
{
    public static void ValidateProfile(ProfileInput input)
    {
        Guard.Text(input.Name, 120, "Nome");
        if (input.Cpf is { Length: > 0 } cpf)
        {
            if (cpf.Length != 11 || !cpf.All(char.IsAsciiDigit) || cpf.Distinct().Count() == 1)
                throw new BusinessException("CPF inválido.");
            for (var check = 9; check <= 10; check++)
            {
                var sum = 0;
                for (var i = 0; i < check; i++) sum += (cpf[i] - '0') * (check + 1 - i);
                var digit = sum * 10 % 11; if (digit == 10) digit = 0;
                if (cpf[check] - '0' != digit) throw new BusinessException("CPF inválido.");
            }
        }
        if (input.Phone?.Length > 24 || input.Address?.Length > 240 || input.City?.Length > 120
            || input.State is { Length: > 0 } state && (state.Length != 2 || !state.All(char.IsAsciiLetter))
            || input.PostalCode is { Length: > 0 } postal && (postal.Length != 8 || !postal.All(char.IsAsciiDigit)))
            throw new BusinessException("Telefone, endereço, estado ou CEP inválidos.");
    }
    public Task SaveProfile(Guid user, ProfileInput input, CancellationToken ct)
    {
        ValidateProfile(input); return repository.SaveProfile(user, input, ct);
    }
    public Task RecordGrade(Guid actor, Guid user, Guid course, AcademicRecordInput input, CancellationToken ct)
    {
        if (input.Grade is < 0 or > 10 || input.Attendance is < 0 or > 100)
            throw new BusinessException("Nota deve estar entre 0 e 10; frequência entre 0 e 100.");
        if (Guard.Text(input.Reason, 500, "Justificativa").Length < 5) throw new BusinessException("Justifique a alteração com pelo menos 5 caracteres.");
        return repository.RecordGrade(actor, user, course, input, ct);
    }
    public Task SaveDraft(Guid user, Guid session, DraftInput input, CancellationToken ct)
    {
        if (input.Answers is null || input.Answers.Count > 50 || input.Answers.Any(a => a is null)
            || input.Answers.Select(a => a.QuestionId).Distinct().Count() != input.Answers.Count)
            throw new BusinessException("Respostas inválidas.");
        return repository.SaveDraft(user, session, input, ct);
    }
    public Task CreateNotice(Guid actor, NoticeInput input, CancellationToken ct)
    {
        Guard.Text(input.Title, 160, "Título"); Guard.Text(input.Content, 4000, "Aviso");
        return repository.CreateNotice(actor, input, ct);
    }
    public Task CreateEvent(Guid actor, CalendarInput input, CancellationToken ct)
    {
        Guard.Text(input.Title, 160, "Título"); Guard.Text(input.Description, 2000, "Descrição");
        if (input.EndsAt < input.StartsAt) throw new BusinessException("Fim deve ser posterior ao início.");
        return repository.CreateEvent(actor, input, ct);
    }
    // Lista os alunos da disciplina do maior para o menor risco, com os motivos de cada pontuação (50 por página).
    public async Task<IReadOnlyList<RiskDto>> Risk(Guid actor, Guid course, int page, CancellationToken ct) =>
        (await repository.RiskFactors(actor, course, ct))
            .Select(row =>
            {
                var result = risk.Evaluate(row.Factors);
                return new RiskDto(row.UserId, row.StudentName, row.RegistrationNumber, row.Factors.Progress, row.Factors.DaysInactive,
                    row.Factors.Score is { } score ? decimal.Round(score / 10m, 1) : null, row.Factors.Attendance,
                    result.Points, result.Level.ToString().ToLowerInvariant(), result.Reasons);
            })
            .OrderByDescending(item => item.Points).ThenBy(item => item.StudentName, StringComparer.Ordinal)
            .Skip((page - 1) * 50).Take(50)
            .ToList();

    public const int OverviewWeeks = 8;

    // Números da equipe no escopo das disciplinas que pode gerenciar. O risco usa a mesma RiskPolicy da lista por disciplina.
    public async Task<OverviewDto> Overview(Guid actor, CancellationToken ct)
    {
        var source = await repository.Overview(actor, OverviewWeeks, ct);
        var rows = source.Rows.Select(row => (row, level: risk.Evaluate(row.Factors).Level)).ToList();
        var scores = rows.Where(x => x.row.Factors.Score.HasValue).Select(x => x.row.Factors.Score!.Value).ToList();
        var atRisk = rows
            .GroupBy(x => (x.row.CourseId, x.row.CourseTitle))
            .Select(g => new CourseRiskCount(g.Key.CourseId, g.Key.CourseTitle,
                g.Count(x => x.level == RiskLevel.High), g.Count(x => x.level == RiskLevel.Medium)))
            .Where(c => c.High + c.Medium > 0)
            .OrderByDescending(c => c.High).ThenByDescending(c => c.Medium).ThenBy(c => c.CourseTitle, StringComparer.Ordinal)
            .Take(5)
            .ToList();
        return new OverviewDto(
            rows.Select(x => x.row.UserId).Distinct().Count(),
            rows.Count,
            rows.Count == 0 ? 0m : decimal.Round(rows.Average(x => x.row.Factors.Progress), 2),
            scores.Count == 0 ? null : decimal.Round(scores.Average(), 2),
            new RiskCounts(rows.Count(x => x.level == RiskLevel.High), rows.Count(x => x.level == RiskLevel.Medium),
                rows.Count(x => x.level == RiskLevel.Low)),
            source.CompletionsByWeek,
            atRisk);
    }
}

// Busca global: valida o termo e escapa os curingas do LIKE; a comparação sem acentos é feita no banco (fn_search_key).
public sealed class SearchService(ISearchRepository repository)
{
    public const int Limit = 8;

    public Task<SearchResultDto> Search(Guid actor, string? query, CancellationToken ct)
    {
        var term = query?.Trim() ?? "";
        if (term.Length is < 2 or > 80) throw new BusinessException("Digite de 2 a 80 caracteres para buscar.");
        var pattern = term.Replace("\\", "\\\\", StringComparison.Ordinal).Replace("%", "\\%", StringComparison.Ordinal)
            .Replace("_", "\\_", StringComparison.Ordinal);
        return repository.Search(actor, pattern, Limit, ct);
    }
}

// Notificações internas: 30 por página, mais recentes primeiro.
public sealed class NotificationService(INotificationRepository repository)
{
    public const int PageSize = 30;

    public Task<NotificationPage> Page(Guid user, int page, CancellationToken ct) =>
        page is < 1 or > 10000 ? throw new BusinessException("Página deve estar entre 1 e 10000.") : repository.Page(user, page, PageSize, ct);

    public Task MarkRead(Guid user, NotificationReadInput? input, CancellationToken ct)
    {
        var ids = input?.Ids;
        if (ids is { Count: > 100 }) throw new BusinessException("Marque até 100 notificações por vez.");
        return repository.MarkRead(user, ids is { Count: > 0 } ? ids.Distinct().ToList() : null, ct);
    }
}

// Fórum por disciplina: valida o texto; permissões e moderação são conferidas no banco.
public sealed class ForumService(IForumRepository repository)
{
    public Task<Guid> CreateTopic(Guid actor, Guid course, ForumTopicInput input, CancellationToken ct) =>
        repository.CreateTopic(actor, course, Guard.Text(input.Title, 160, "Título"),
            ContentText.Normalize(input.Body, input.ContentFormat, 4000, "Mensagem"), input.ContentFormat, ct);

    public Task<Guid> Reply(Guid actor, Guid topic, ForumPostInput input, CancellationToken ct) =>
        repository.Reply(actor, topic, ContentText.Normalize(input.Body, input.ContentFormat, 4000, "Mensagem"), input.ContentFormat, ct);

    public Task EditPost(Guid actor, Guid post, ForumPostInput input, CancellationToken ct) =>
        repository.EditPost(actor, post, ContentText.Normalize(input.Body, input.ContentFormat, 4000, "Mensagem"), input.ContentFormat, ct);

    public Task HidePost(Guid actor, Guid post, ForumHideInput input, CancellationToken ct) =>
        repository.HidePost(actor, post, Reason(input), ct);

    public Task HideTopic(Guid actor, Guid topic, ForumHideInput input, CancellationToken ct) =>
        repository.HideTopic(actor, topic, Reason(input), ct);

    // Motivo opcional para o autor e obrigatório para a equipe (conferido na procedure).
    private static string? Reason(ForumHideInput input) =>
        string.IsNullOrWhiteSpace(input.Reason) ? null : Guard.Text(input.Reason, 300, "Motivo");
}
