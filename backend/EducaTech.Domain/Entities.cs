namespace EducaTech.Domain;

public enum UserRole { Student, Teacher, Coordinator, Admin }

// Code: identificador estável para casos que os clientes tratam de forma especial (o texto pode mudar).
public sealed class BusinessException(string message, int status = 400, string? code = null) : Exception(message)
{
    public int Status { get; } = status;
    public string? Code { get; } = code;
}

public abstract class Entity
{
    public Guid Id { get; protected init; } = Guid.NewGuid();
    public DateTimeOffset CreatedAt { get; protected init; } = DateTimeOffset.UtcNow;
}

public sealed class User : Entity
{
    public string Name { get; private set; }
    public string Email { get; private set; }
    public string PasswordHash { get; private set; }
    public UserRole Role { get; private set; }
    public bool Active { get; private set; }
    public int TokenVersion { get; private set; }
    // Conta institucional criada na V1.3: inativa até a aprovação da administração.
    public bool PendingApproval { get; private set; }
    // Confirmação pelo link de uso único (V1.4). O aluno entra sem confirmar e só precisa da confirmação para
    // emitir certificado (regra do banco); contas institucionais só entram depois de confirmar.
    public bool EmailConfirmed { get; private set; }

    public User(Guid id, string name, string email, string passwordHash, UserRole role,
        bool active = true, int tokenVersion = 0, bool pendingApproval = false, bool emailConfirmed = true)
    {
        if (pendingApproval && active) throw new BusinessException("Conta pendente não pode estar ativa.");
        Id = id;
        Name = Guard.Text(name, 120, "Nome");
        Email = Guard.Email(email);
        PasswordHash = passwordHash;
        Role = role;
        Active = active;
        TokenVersion = tokenVersion;
        PendingApproval = pendingApproval;
        EmailConfirmed = emailConfirmed;
    }

    // Cadastro público: o perfil vem da política de e-mail, nunca de dados enviados pelo cliente.
    // A conta nasce sem confirmação de e-mail; o aluno já entra, a conta institucional aguarda aprovação.
    public static User Register(string name, string email, EmailAccessPolicy policy) =>
        new(Guid.NewGuid(), name, email, "", policy.Resolve(Guard.Email(email)), emailConfirmed: false);

    public void SetPasswordHash(string hash) => PasswordHash = hash;
}

public sealed class Course : Entity
{
    public string Title { get; private set; }
    public string Description { get; private set; }
    public bool Published { get; private set; }
    public bool Sequential { get; private set; }
    public int WorkloadHours { get; private set; }
    // null: mantém a aparência atual ao editar; ao criar, vale o padrão de CourseAppearance.
    public string? Color { get; private set; }
    public string? Icon { get; private set; }
    public Course(string title, string description, bool published, bool sequential = false, int workloadHours = 2,
        string? color = null, string? icon = null)
    {
        Title = Guard.Text(title, 160, "Título");
        Description = Guard.Text(description, 4000, "Descrição");
        Published = published;
        Sequential = sequential;
        if (workloadHours is < 1 or > 10000) throw new BusinessException("Carga horária inválida.");
        WorkloadHours = workloadHours;
        Color = CourseAppearance.Color(color);
        Icon = CourseAppearance.Icon(icon);
    }
}

// Estratégias polimórficas. A API nunca aceita nota ou percentual calculado pelo cliente.
public abstract class GradingPolicy
{
    public abstract decimal Calculate(int correct, int total);
    public abstract bool IsPassing(decimal score);
}

public sealed class PercentageGradingPolicy : GradingPolicy
{
    public override bool IsPassing(decimal score) => score >= 70m && score <= 100m;
    public override decimal Calculate(int correct, int total)
    {
        if (total <= 0 || correct < 0 || correct > total)
            throw new BusinessException("Contagem de respostas inválida.");
        return decimal.Round(correct * 100m / total, 2, MidpointRounding.AwayFromZero);
    }
}

public static class Guard
{
    public static string Text(string? value, int max, string label)
    {
        var result = value?.Trim() ?? "";
        if (result.Length == 0 || result.Length > max)
            throw new BusinessException($"{label}: informe de 1 a {max} caracteres.");
        return result;
    }
    public static string Email(string? value)
    {
        var email = Text(value, 254, "E-mail").ToLowerInvariant();
        if (!System.Net.Mail.MailAddress.TryCreate(email, out var parsed) || parsed.Address != email)
            throw new BusinessException("E-mail inválido.");
        return email;
    }
    public static void Password(string? value, params string?[] context) => PasswordPolicy.Validate(value, context);
}
