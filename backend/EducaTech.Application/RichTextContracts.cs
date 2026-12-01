using EducaTech.Domain;

namespace EducaTech.Application;

public interface IRichTextRenderer
{
    string RenderMarkdown(string content);
}

// Only Markdown preserves all source whitespace; plain text keeps the existing normalization.
public static class ContentText
{
    public static void Validate(string? value, string? format, int max, string label)
    {
        if (format is not ("plain" or "markdown"))
            throw new BusinessException("Formato do conteúdo inválido. Use plain ou markdown.");
        var length = format == "plain" ? value.AsSpan().Trim().Length : value?.Length ?? 0;
        if (string.IsNullOrWhiteSpace(value) || length > max)
            throw new BusinessException($"{label}: informe de 1 a {max} caracteres.");
    }

    public static string Normalize(string? value, string? format, int max, string label)
    {
        Validate(value, format, max, label);
        return format == "plain" ? value!.Trim() : value!;
    }
}
