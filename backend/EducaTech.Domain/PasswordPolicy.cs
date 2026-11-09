using System.Text.RegularExpressions;

namespace EducaTech.Domain;

// Política de senha alinhada ao NIST SP 800-63B: tamanho mínimo, sem exigir mistura de tipos de caractere,
// e bloqueio de senhas comuns, repetitivas, sequenciais ou baseadas no contexto (serviço, nome, e-mail).
// A lista de senhas comuns é local para o sistema funcionar sem internet.
public static class PasswordPolicy
{
    public const int MinLength = 15;
    public const int MaxLength = 128;
    private const int MinDistinctiveLength = 8;
    private static readonly string[] ServiceTerms = ["educatech", "saai"];
    private static readonly HashSet<string> Common = LoadCommon();

    public static void Validate(string? password, params string?[] context)
    {
        if (password is null || password.Length < MinLength || password.Length > MaxLength)
            throw new BusinessException($"Senha: use de {MinLength} a {MaxLength} caracteres. Uma frase fácil de lembrar funciona bem.");
        var normalized = Normalize(password);
        if (Common.Contains(normalized) || IsRepetitive(normalized) || IsSequential(normalized) || DependsOnContext(normalized, context))
            throw new BusinessException("Essa senha é comum ou fácil de adivinhar. Escolha outra, de preferência uma frase.");
    }

    private static string Normalize(string value) =>
        new(value.ToLowerInvariant().Where(c => !char.IsWhiteSpace(c)).ToArray());

    // Um bloco curto repetido: "aaaa...", "abab...", "123123...".
    private static bool IsRepetitive(string value)
    {
        for (var period = 1; period <= 4; period++)
        {
            var repeats = true;
            for (var i = period; i < value.Length && repeats; i++) repeats = value[i] == value[i % period];
            if (repeats) return true;
        }
        return false;
    }

    // Sequência crescente ou decrescente de letras ou dígitos (dígitos podem dar a volta: ...890123).
    private static bool IsSequential(string value)
    {
        bool Step(int direction)
        {
            for (var i = 1; i < value.Length; i++)
            {
                var (previous, current) = (value[i - 1], value[i]);
                var next = char.IsDigit(previous) ? (char)('0' + (previous - '0' + direction + 10) % 10) : (char)(previous + direction);
                if (current != next) return false;
            }
            return true;
        }
        return Step(1) || Step(-1);
    }

    // Recusa senhas que, sem o nome do serviço e partes do nome ou e-mail, ficam curtas demais.
    private static bool DependsOnContext(string value, string?[] context)
    {
        var terms = context
            .SelectMany(item => Regex.Split((item ?? "").ToLowerInvariant(), @"[^\p{L}\p{Nd}]+"))
            .Where(term => term.Length >= 4)
            .Concat(ServiceTerms)
            .Distinct()
            .OrderByDescending(term => term.Length);
        var remaining = value;
        foreach (var term in terms) remaining = remaining.Replace(term, "", StringComparison.Ordinal);
        return remaining.Length < MinDistinctiveLength;
    }

    private static HashSet<string> LoadCommon()
    {
        using var stream = typeof(PasswordPolicy).Assembly.GetManifestResourceStream("EducaTech.Domain.CommonPasswords.txt")
            ?? throw new InvalidOperationException("Lista de senhas comuns não encontrada.");
        using var reader = new StreamReader(stream);
        HashSet<string> result = new(StringComparer.Ordinal);
        while (reader.ReadLine() is { } line)
            if (line.Length > 0 && !line.StartsWith('#')) result.Add(Normalize(line));
        return result;
    }
}
