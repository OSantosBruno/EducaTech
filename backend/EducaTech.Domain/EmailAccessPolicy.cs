using System.Text.RegularExpressions;

namespace EducaTech.Domain;

// Domínio de e-mail conhecido e o perfil inicial que ele concede.
// Coordenador e administrador nunca vêm do domínio: essa promoção continua manual.
public sealed class EmailDomainRule
{
    private static readonly Regex Pattern = new(@"^([a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,63}$",
        RegexOptions.CultureInvariant);

    public string Domain { get; }
    public UserRole Role { get; }

    public EmailDomainRule(string? domain, UserRole role)
    {
        var normalized = (domain ?? "").Trim().ToLowerInvariant();
        if (normalized.Length is 0 or > 253 || !Pattern.IsMatch(normalized))
            throw new BusinessException("Domínio inválido. Use o formato instituicao.edu.br.");
        if (role is not (UserRole.Student or UserRole.Teacher))
            throw new BusinessException("O domínio só pode conceder o perfil de aluno ou de professor.");
        Domain = normalized;
        Role = role;
    }
}

// Define o perfil do cadastro público a partir do domínio do e-mail.
public sealed class EmailAccessPolicy
{
    public const int MaxRules = 50;
    private readonly Dictionary<string, EmailDomainRule> rules;

    public EmailAccessPolicy(IEnumerable<EmailDomainRule> domainRules)
    {
        rules = [];
        foreach (var rule in domainRules)
            if (!rules.TryAdd(rule.Domain, rule))
                throw new BusinessException($"Domínio repetido: {rule.Domain}.");
        if (rules.Count > MaxRules) throw new BusinessException($"Cadastre até {MaxRules} domínios.");
    }

    public IReadOnlyCollection<EmailDomainRule> Rules => rules.Values;

    // Domínio fora da lista recebe o menor privilégio (aluno). Domínio institucional gera professor sem
    // disciplinas atribuídas; o acesso só começa depois da confirmação do e-mail.
    public UserRole Resolve(string normalizedEmail)
    {
        var domain = normalizedEmail[(normalizedEmail.LastIndexOf('@') + 1)..];
        return rules.TryGetValue(domain, out var rule) ? rule.Role : UserRole.Student;
    }
}
