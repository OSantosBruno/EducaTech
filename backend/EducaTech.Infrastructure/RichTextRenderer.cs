using EducaTech.Application;
using Ganss.Xss;
using Markdig;
using Markdig.Syntax;

namespace EducaTech.Infrastructure;

// Configuration is private and frozen after construction; both engines are reused safely across requests.
public sealed class RichTextRenderer : IRichTextRenderer
{
    private static readonly MarkdownPipeline Pipeline = new MarkdownPipelineBuilder().DisableHtml().Build();
    private readonly HtmlSanitizer sanitizer;

    public RichTextRenderer()
    {
        var options = HtmlSanitizerOptions.Empty();
        options.AllowedTags.UnionWith(["p", "br", "h2", "h3", "h4", "h5", "h6", "strong", "em", "ul", "ol", "li", "blockquote", "pre", "code", "hr", "a"]);
        options.AllowedAttributes.UnionWith(["href", "title", "start"]);
        options.UriAttributes.Add("href");
        options.AllowedSchemes.Add("https");
        sanitizer = new HtmlSanitizer(options);
        sanitizer.FilterUrl += (_, args) =>
        {
            // No base URI, relative links, protocol-relative URLs or other schemes are permitted.
            if (!args.OriginalUrl.StartsWith("https://", StringComparison.OrdinalIgnoreCase)
                || !Uri.TryCreate(args.OriginalUrl, UriKind.Absolute, out var uri)
                || uri.Scheme != Uri.UriSchemeHttps || string.IsNullOrEmpty(uri.Host))
                args.SanitizedUrl = null;
        };
    }

    public string RenderMarkdown(string content)
    {
        var document = Markdown.Parse(content, Pipeline);
        foreach (var heading in document.Descendants<HeadingBlock>())
            heading.Level = Math.Min(heading.Level + 1, 6);
        return sanitizer.Sanitize(document.ToHtml(Pipeline));
    }
}
