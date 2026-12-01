using EducaTech.Domain;

namespace EducaTech.Application;

// EmailConfirmed: alunos entram sem confirmar, mas só emitem certificado depois da confirmação.
// Anonymized: conta excluída a pedido (LGPD); nome e e-mail já são substitutos.
public sealed record UserDto(Guid Id, string Name, string Email, string Role, bool Active, bool EmailConfirmed, bool Pending = false, bool Anonymized = false);
public sealed record LoginRequest(string Email, string Password);
public sealed record RegisterRequest(string Name, string Email, string Password, ProfileInput? Profile = null);
public sealed record RefreshRequest(string? RefreshToken);
public sealed record SessionDto(string AccessToken, string? RefreshToken, DateTimeOffset ExpiresAt, UserDto User);
public sealed record SessionResult(string AccessToken, string RefreshToken, DateTimeOffset ExpiresAt, UserDto User);
// Resposta 202 do cadastro sem sessão: e-mail já cadastrado (resposta genérica) ou conta institucional pendente.
public sealed record PendingRegistrationDto(bool Pending, string Message);
public sealed record ConfirmEmailRequest(string Token);
public sealed record EmailRequest(string Email);
public sealed record PasswordResetConfirmRequest(string Token, string Password);
// Exclusão da própria conta: a senha atual confirma que é o titular.
public sealed record DeleteAccountRequest(string Password);
// Color e Icon: chaves de CourseAppearance; null mantém a atual na edição (padrão violet/book-open na criação).
public sealed record CourseInput(string Title, string Description, bool Published, bool Sequential = false, int WorkloadHours = 2,
    string? Color = null, string? Icon = null);
public sealed record CourseDto(Guid Id, string Title, string Description, bool Published, int LessonCount, bool Sequential = false, int WorkloadHours = 2, bool CanManage = false,
    string Color = CourseAppearance.DefaultColor, string Icon = CourseAppearance.DefaultIcon);
public sealed record LessonInput(Guid? ModuleId, string ModuleTitle, string Title, string Content, int Position, DateTimeOffset? AvailableFrom = null,
    string ContentFormat = "plain");
public sealed record LessonDto(Guid Id, Guid ModuleId, string ModuleTitle, string Title, string Content, string ContentFormat, string? ContentHtml,
    int Position, bool Completed, bool Available = true, int LearningCycle = 1, int ModulePosition = 1, DateTimeOffset? AvailableFrom = null);
// Tela própria da atividade: conteúdo só quando liberada; anterior/próxima seguem a ordem da disciplina.
public sealed record LessonDetailDto(Guid Id, Guid CourseId, string CourseTitle, bool Sequential, Guid ModuleId, string ModuleTitle, int ModulePosition,
    string Title, string Content, string ContentFormat, string? ContentHtml, int Position, bool Completed, bool Available, DateTimeOffset? AvailableFrom, int LearningCycle,
    Guid? PreviousId, Guid? NextId, bool CanUndo, string? UndoBlockedReason);
public sealed record EnrollmentDto(Guid Id, Guid CourseId, string CourseTitle, int TotalLessons, int CompletedLessons, decimal Progress, int LearningCycle = 1, DateTimeOffset? CancelledAt = null);
public sealed record OptionInput(string Text, bool Correct);
public sealed record QuestionInput(string Prompt, IReadOnlyList<OptionInput> Options, string? Explanation = null);
// DrawCount vazio = todas as questões ativas a cada sessão. MaxAttempts: tentativas por aluno (1 a 20; vale a maior nota).
public sealed record AssessmentInput(string Title, IReadOnlyList<QuestionInput> Questions, int TimeLimitMinutes = 30, int? DrawCount = null, bool ShuffleOptions = false, int MaxAttempts = 3);
public sealed record AssessmentConfigInput(string Title, int TimeLimitMinutes, int? DrawCount, bool ShuffleOptions, int MaxAttempts = 3);
public sealed record OptionDto(Guid Id, string Text);
public sealed record QuestionDto(Guid Id, string Prompt, IReadOnlyList<OptionDto> Options, string? ImagePath = null, string? ImageAlt = null);
// Para o aluno, Questions traz só as questões sorteadas na sessão aberta (vazio antes de iniciar a sessão).
// AttemptsUsed: tentativas já enviadas pelo próprio aluno (0 para a equipe).
public sealed record AssessmentDto(Guid Id, Guid CourseId, string Title, IReadOnlyList<QuestionDto> Questions, int TimeLimitMinutes = 30, int? DrawCount = null, bool ShuffleOptions = false, int MaxAttempts = 3, int AttemptsUsed = 0);
public sealed record AssessmentSummary(Guid Id, string Title, int Questions, bool Available = true);
// Banco de questões com gabarito: somente equipe com vínculo na disciplina.
public sealed record BankOptionDto(Guid Id, string Text, bool Correct);
public sealed record BankQuestionDto(Guid Id, string Prompt, string? Explanation, int Position, int Version, IReadOnlyList<BankOptionDto> Options, string? ImagePath);
public sealed record QuestionBankDto(Guid AssessmentId, Guid CourseId, string Title, int TimeLimitMinutes, int? DrawCount, bool ShuffleOptions, IReadOnlyList<BankQuestionDto> Questions, int MaxAttempts = 3);
public sealed record AnswerInput(Guid QuestionId, Guid OptionId);
public sealed record SubmitAttemptRequest(Guid OperationId, IReadOnlyList<AnswerInput> Answers, Guid? SessionId = null);
// Correção comentada: existe só na resposta do envio, para as questões sorteadas daquela tentativa.
public sealed record ReviewItemDto(Guid QuestionId, Guid? SelectedOptionId, Guid CorrectOptionId, bool Correct, string? Explanation);
public sealed record AttemptDto(Guid Id, Guid AssessmentId, decimal Score, DateTimeOffset SubmittedAt, bool Passed = false, IReadOnlyList<ReviewItemDto>? Review = null);
// Kind: "complete" (padrão, clientes antigos) ou "undo" (desfazer conclusão pela fila offline).
public sealed record ProgressOperation(Guid OperationId, Guid LessonId, int LearningCycle = 1, string Kind = "complete");
public sealed record SyncRequest(IReadOnlyList<ProgressOperation> Operations);
public sealed record SyncItem(Guid OperationId, bool Success, string? Error);
public sealed record SyncResult(IReadOnlyList<SyncItem> Results, IReadOnlyList<EnrollmentDto> Enrollments, DateTimeOffset ServerTime);
public sealed record ReportDto(Guid CourseId, string CourseTitle, long Students, decimal AverageProgress, decimal? AverageScore);
public sealed record UserAccessInput(string Role, bool Active);
public sealed record EmailDomainDto(string Domain, string Role);
public sealed record TokenIssue(string Token, DateTimeOffset ExpiresAt);

public interface IPasswordService
{
    string Hash(User user, string password);
    bool Verify(User user, string password);
}
public interface ITokenService
{
    TokenIssue Issue(User user);
    string NewRefreshToken();
    // Token de uso único para links enviados por e-mail (base64url, sem caracteres especiais na URL).
    string NewOneTimeToken();
    // SHA-256 usado para guardar refresh tokens e tokens de e-mail sem o valor original.
    string HashToken(string token);
}
public interface IUserRepository
{
    Task<User?> FindByEmail(string email, CancellationToken ct);
    Task<User?> FindById(Guid id, CancellationToken ct);
    Task Create(User user, CancellationToken ct, ProfileInput? profile = null);
    Task<IReadOnlyList<UserDto>> List(int page, CancellationToken ct);
    Task SetAccess(Guid actor, Guid target, UserRole role, bool active, CancellationToken ct);
    // Anonimiza a conta (LGPD): dados pessoais substituídos ou eliminados, histórico acadêmico mantido.
    Task Anonymize(Guid actor, Guid target, string unusablePasswordHash, CancellationToken ct);
}
public interface IEmailDomainRepository
{
    Task<IReadOnlyList<EmailDomainRule>> List(CancellationToken ct);
    Task Replace(Guid actor, IReadOnlyCollection<EmailDomainRule> rules, CancellationToken ct);
}
// Tokens de e-mail e pedidos de envio. Respostas não revelam se o e-mail existe.
public interface IAccountRepository
{
    // Falhas de login por conta (chave = hash do e-mail normalizado), para limitar tentativas sem depender do IP.
    Task<int> RecentLoginFailures(string emailHash, TimeSpan window, CancellationToken ct);
    Task RecordLoginFailure(string emailHash, CancellationToken ct);
    Task ClearLoginFailures(string emailHash, CancellationToken ct);
    Task<bool> ConfirmEmail(string tokenHash, CancellationToken ct);
    Task<User?> FindByOpenToken(string tokenHash, string purpose, CancellationToken ct);
    Task<bool> ResetPassword(string tokenHash, Guid user, string passwordHash, CancellationToken ct);
    Task RequestEmail(string email, string template, CancellationToken ct);
}
// Mensagem reservada para envio. O endereço é lido do cadastro só na hora de enviar. O nome informado
// no cadastro não entra no e-mail: quem cadastra um endereço alheio não escolhe o texto da mensagem.
public sealed record OutboxEmail(Guid Id, Guid UserId, string Template, string Email, bool StillNeeded);
public sealed record EmailMessage(string To, string Subject, string Body);
public interface IEmailOutboxRepository
{
    Task<IReadOnlyList<OutboxEmail>> Lease(int limit, CancellationToken ct);
    Task<Guid> IssueToken(OutboxEmail item, string tokenHash, DateTimeOffset expiresAt, CancellationToken ct);
    Task MarkSent(Guid item, Guid? token, CancellationToken ct);
    Task MarkFailed(Guid item, string error, CancellationToken ct);
}
public interface IEmailSender
{
    bool Configured { get; }
    Task Send(EmailMessage message, CancellationToken ct);
}
public sealed record RefreshSession(Guid UserId, Guid FamilyId);
public interface ISessionRepository
{
    Task Create(Guid userId, string hash, Guid familyId, CancellationToken ct);
    Task<RefreshSession?> Rotate(string oldHash, string newHash, CancellationToken ct);
    Task Revoke(string hash, CancellationToken ct);
}
public interface ILearningRepository
{
    Task<IReadOnlyList<CourseDto>> Courses(bool includeDrafts, int page, CancellationToken ct, Guid? actor = null);
    Task<Guid> SaveCourse(Guid actor, Guid? id, Course course, CancellationToken ct);
    Task<Guid> SaveLesson(Guid actor, Guid course, LessonInput input, CancellationToken ct);
    Task<IReadOnlyList<LessonDto>> Lessons(Guid user, Guid course, bool staff, CancellationToken ct);
    Task<LessonDetailDto?> Lesson(Guid user, Guid lesson, bool staff, CancellationToken ct);
    Task Enroll(Guid user, Guid course, CancellationToken ct);
    Task<IReadOnlyList<EnrollmentDto>> Enrollments(Guid user, bool includeCancelled, CancellationToken ct);
    Task CancelEnrollment(Guid actor, Guid user, Guid course, CancellationToken ct);
    Task Complete(Guid user, ProgressOperation operation, CancellationToken ct);
    Task Undo(Guid user, ProgressOperation operation, CancellationToken ct);
    Task UndoCompletion(Guid user, Guid lesson, CancellationToken ct);
    Task<IReadOnlyList<AssessmentSummary>> Assessments(Guid user, Guid course, bool staff, CancellationToken ct);
    Task<AssessmentDto?> Assessment(Guid user, Guid id, bool staff, CancellationToken ct);
    Task<Guid> CreateAssessment(Guid actor, Guid course, AssessmentInput input, CancellationToken ct);
    Task ConfigureAssessment(Guid actor, Guid assessment, AssessmentConfigInput input, CancellationToken ct);
    Task<QuestionBankDto?> QuestionBank(Guid actor, Guid assessment, CancellationToken ct);
    Task<Guid> SaveQuestion(Guid actor, Guid? assessment, Guid? replaces, QuestionInput input, CancellationToken ct);
    Task ArchiveQuestion(Guid actor, Guid question, CancellationToken ct);
    Task<AttemptDto> Submit(Guid user, Guid assessment, SubmitAttemptRequest input, CancellationToken ct);
    // A tela usa as 100 mais recentes; a exportação de dados (LGPD) pede todas.
    Task<IReadOnlyList<AttemptDto>> Attempts(Guid user, CancellationToken ct, int limit = 100);
    Task<IReadOnlyList<ReportDto>> Reports(int page, CancellationToken ct, Guid? actor = null);
}
