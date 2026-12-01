using System.Globalization;
using System.Text;

namespace EducaTech.Domain;

// O PDF continua sendo conteúdo não confiável; assinatura não equivale a sanitização ou antivírus.
public static class AttachmentPolicy
{
    public const int MaxByteLength = 10 * 1024 * 1024;
    public const int MaxFileNameLength = 180;

    public static void ValidateLength(long length)
    {
        if (length > MaxByteLength) throw new BusinessException("O PDF deve ter até 10 MiB.", 413);
        if (length <= 0) throw new BusinessException("Envie um arquivo PDF não vazio.");
    }

    public static void ValidateContent(ReadOnlySpan<byte> content)
    {
        ValidateLength(content.Length);
        if (!content.StartsWith("%PDF-"u8)) throw new BusinessException("O arquivo deve ter assinatura de PDF.", 415);
    }

    public static string FileName(string? value)
    {
        var basename = value ?? "";
        var separator = basename.LastIndexOfAny(['/', '\\']);
        basename = basename[(separator + 1)..];
        var extension = basename.LastIndexOf('.');
        if (extension > 0) basename = basename[..extension];
        var safe = new StringBuilder(MaxFileNameLength);
        Span<char> encoded = stackalloc char[2];
        foreach (var rune in basename.EnumerateRunes())
        {
            var category = Rune.GetUnicodeCategory(rune);
            if (category is UnicodeCategory.Control or UnicodeCategory.Format or UnicodeCategory.LineSeparator
                or UnicodeCategory.ParagraphSeparator || rune.IsAscii && "<>:\"/\\|?*".Contains((char)rune.Value)) continue;
            if (safe.Length + rune.Utf16SequenceLength > MaxFileNameLength - 4) break;
            safe.Append(encoded[..rune.EncodeToUtf16(encoded)]);
        }
        var stem = safe.ToString().Trim().Trim('.').Trim();
        return (stem.Length == 0 ? "material" : stem) + ".pdf";
    }
}
