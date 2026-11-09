using EducaTech.Domain;

namespace EducaTech.Application;

public sealed record ProfileInput(string Name, string? Cpf = null, string? Phone = null, string? Address = null, string? City = null, string? State = null, string? PostalCode = null);
public sealed record ProfileDto(Guid Id, string Name, string Email, string Role, string RegistrationNumber, string? Cpf, string? Phone, string? Address, string? City, string? State, string? PostalCode);
public sealed record AcademicUserDto(Guid Id, string Name, string Email, string Role, string RegistrationNumber);
public sealed record PerformanceDto(Guid CourseId, string CourseTitle, decimal Progress, decimal? Grade, decimal? Attendance, int CompletedLessons, int TotalLessons, int LearningCycle);
public sealed record AcademicRecordInput(decimal Grade, decimal? Attendance, string Reason);
public sealed record TeacherCoursesInput(IReadOnlyList<Guid> CourseIds);
public sealed record ModuleInput(string Title, int Position, DateTimeOffset? AvailableFrom);
public sealed record QuizSessionDto(Guid Id, Guid AssessmentId, DateTimeOffset Deadline, DateTimeOffset ServerTime, IReadOnlyList<AnswerInput> Answers);
public sealed record DraftInput(IReadOnlyList<AnswerInput> Answers);
public sealed record NoticeInput(string Title, string Content);
public sealed record NoticeDto(Guid Id, string Title, string Content, string AuthorName, DateTimeOffset CreatedAt);
public sealed record CalendarInput(string Title, string Description, DateTimeOffset StartsAt, DateTimeOffset EndsAt);
public sealed record CalendarDto(Guid Id, string Title, string Description, DateTimeOffset StartsAt, DateTimeOffset EndsAt);
public sealed record CertificateDto(Guid Id, string StudentName, string CourseTitle, int WorkloadHours, DateTimeOffset IssuedAt, int LearningCycle);
// Cópia dos dados pessoais do titular (LGPD): cadastro, matrículas, desempenho, tentativas, certificados e notificações.
public sealed record PersonalDataExport(DateTimeOffset GeneratedAt, ProfileDto Profile, IReadOnlyList<EnrollmentDto> Enrollments,
    IReadOnlyList<PerformanceDto> Performance, IReadOnlyList<AttemptDto> Attempts, IReadOnlyList<CertificateDto> Certificates,
    IReadOnlyList<NotificationDto> Notifications);

// Indicador de risco por aluno (somente equipe da disciplina). Grade de 0 a 10; Level: "high", "medium" ou "low".
public sealed record RiskDto(Guid UserId, string StudentName, string RegistrationNumber, decimal Progress, int DaysInactive,
    decimal? Grade, decimal? Attendance, int Points, string Level, IReadOnlyList<string> Reasons);
public sealed record RiskRow(Guid UserId, string StudentName, string RegistrationNumber, RiskFactors Factors);

// Visão geral da equipe: alunos ativos de todas as disciplinas que o usuário pode gerenciar. AverageScore de 0 a 100.
public sealed record RiskCounts(int High, int Medium, int Low);
public sealed record WeeklyCount(DateOnly WeekStart, int Count);
public sealed record CourseRiskCount(Guid CourseId, string CourseTitle, int High, int Medium);
public sealed record OverviewDto(int Students, int Enrollments, decimal AverageProgress, decimal? AverageScore, RiskCounts Risk,
    IReadOnlyList<WeeklyCount> CompletionsByWeek, IReadOnlyList<CourseRiskCount> CoursesAtRisk);
// Dados brutos de uma matrícula para a visão geral; a classificação de risco é feita por RiskPolicy.
public sealed record OverviewRow(Guid UserId, Guid CourseId, string CourseTitle, RiskFactors Factors);
public sealed record OverviewSource(IReadOnlyList<OverviewRow> Rows, IReadOnlyList<WeeklyCount> CompletionsByWeek);

// Busca global por título (disciplinas, atividades e tópicos do fórum), respeitando o que cada usuário pode ver.
public sealed record SearchCourseHit(Guid Id, string Title, string Color, string Icon);
public sealed record SearchItemHit(Guid Id, Guid CourseId, string CourseTitle, string Title);
public sealed record SearchResultDto(IReadOnlyList<SearchCourseHit> Courses, IReadOnlyList<SearchItemHit> Lessons, IReadOnlyList<SearchItemHit> Topics);
public interface ISearchRepository
{
    // pattern: termo digitado com \, % e _ escapados (normalizado no banco); cada lista traz até `limit` itens.
    Task<SearchResultDto> Search(Guid actor, string pattern, int limit, CancellationToken ct);
}

// Notificações internas geradas pelos triggers da migração 014. Kind: notice, forum_reply, grade, certificate ou calendar.
// Link: rota da Web (#avisos, #topico/{id}, #desempenho, #certificado/{id}, #calendario).
public sealed record NotificationDto(Guid Id, string Kind, string Title, string Body, string Link, Guid? TargetId,
    DateTimeOffset CreatedAt, bool Read);
public sealed record NotificationPage(int Unread, IReadOnlyList<NotificationDto> Items);
// Ids vazio ou null: marca todas como lidas.
public sealed record NotificationReadInput(IReadOnlyList<Guid>? Ids);
public interface INotificationRepository
{
    Task<NotificationPage> Page(Guid user, int page, int size, CancellationToken ct);
    // Exportação LGPD: todas as notificações do titular.
    Task<IReadOnlyList<NotificationDto>> All(Guid user, CancellationToken ct);
    // Só as notificações do próprio usuário são alteradas; ids de outra conta são ignorados.
    Task MarkRead(Guid user, IReadOnlyList<Guid>? ids, CancellationToken ct);
}

// Fórum por disciplina. Texto puro; o cliente sempre escapa ao exibir.
public sealed record ForumTopicInput(string Title, string Body);
public sealed record ForumPostInput(string Body);
public sealed record ForumHideInput(string? Reason);
public sealed record ForumTopicSummary(Guid Id, string Title, string AuthorName, DateTimeOffset CreatedAt, DateTimeOffset LastPostAt,
    int Replies, bool Hidden);
// Body vem null quando a mensagem está oculta e quem lê não é o autor nem a equipe.
public sealed record ForumPostDto(Guid Id, string AuthorName, string AuthorRole, string? Body, DateTimeOffset CreatedAt,
    DateTimeOffset? EditedAt, bool Hidden, bool HiddenByAuthor, string? HiddenReason, bool Mine, bool CanEdit, bool CanHide);
public sealed record ForumTopicDto(Guid Id, Guid CourseId, string CourseTitle, string Title, bool Hidden, string? HiddenReason,
    bool CanHide, bool CanModerate, IReadOnlyList<ForumPostDto> Posts);

// Regras de participação e moderação ficam nas procedures do banco (migração 013).
public interface IForumRepository
{
    Task<IReadOnlyList<ForumTopicSummary>> Topics(Guid actor, Guid course, int page, CancellationToken ct);
    Task<ForumTopicDto?> Topic(Guid actor, Guid topic, CancellationToken ct);
    Task<Guid> CreateTopic(Guid actor, Guid course, string title, string body, CancellationToken ct);
    Task<Guid> Reply(Guid actor, Guid topic, string body, CancellationToken ct);
    Task EditPost(Guid actor, Guid post, string body, CancellationToken ct);
    Task HidePost(Guid actor, Guid post, string? reason, CancellationToken ct);
    Task HideTopic(Guid actor, Guid topic, string? reason, CancellationToken ct);
}

public interface IAcademicRepository
{
    // Dados brutos do indicador de risco; a pontuação é calculada por RiskPolicy (Domain).
    Task<IReadOnlyList<RiskRow>> RiskFactors(Guid actor, Guid course, CancellationToken ct);
    // Mesmos fatores para todas as disciplinas que o usuário pode gerenciar, e conclusões por semana ISO.
    Task<OverviewSource> Overview(Guid actor, int weeks, CancellationToken ct);
    Task<ProfileDto> Profile(Guid user, CancellationToken ct);
    Task SaveProfile(Guid user, ProfileInput input, CancellationToken ct);
    Task<IReadOnlyList<AcademicUserDto>> Users(Guid actor, int page, CancellationToken ct);
    Task<IReadOnlyList<PerformanceDto>> Performance(Guid actor, Guid user, CancellationToken ct);
    Task RecordGrade(Guid actor, Guid user, Guid course, AcademicRecordInput input, CancellationToken ct);
    Task<IReadOnlyList<Guid>> TeacherCourses(Guid actor, Guid teacher, CancellationToken ct);
    Task AssignTeacher(Guid actor, Guid teacher, TeacherCoursesInput input, CancellationToken ct);
    Task UpdateLesson(Guid actor, Guid lesson, LessonInput input, CancellationToken ct);
    Task ArchiveLesson(Guid actor, Guid lesson, CancellationToken ct);
    Task UpdateModule(Guid actor, Guid module, ModuleInput input, CancellationToken ct);
    Task Restart(Guid user, Guid course, CancellationToken ct);
    Task<QuizSessionDto> StartQuiz(Guid user, Guid assessment, CancellationToken ct);
    Task SaveDraft(Guid user, Guid session, DraftInput input, CancellationToken ct);
    Task<IReadOnlyList<NoticeDto>> Notices(CancellationToken ct);
    Task CreateNotice(Guid actor, NoticeInput input, CancellationToken ct);
    Task<IReadOnlyList<CalendarDto>> Events(DateTimeOffset from, DateTimeOffset until, CancellationToken ct);
    Task CreateEvent(Guid actor, CalendarInput input, CancellationToken ct);
    Task<IReadOnlyList<CertificateDto>> Certificates(Guid user, CancellationToken ct);
    Task<CertificateDto?> Certificate(Guid code, CancellationToken ct);
}
