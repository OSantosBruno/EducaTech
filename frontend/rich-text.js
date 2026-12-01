import { escape } from "./academic.js?v=1.5";

/**
 * Render only visible content: callers must enforce availability/body visibility first.
 * Markdown HTML is derived and sanitized by the API; raw Markdown is never HTML.
 * @param {string} raw
 * @param {import("./api.js?v=1.5").ContentFormat} format
 * @param {string | null} html
 */
export function renderRichText(raw, format, html) {
  if (format !== "markdown")
    return `<div class="rich-text rich-text--plain">${escape(raw)}</div>`;
  if (typeof html !== "string")
    return '<p class="rich-text-error notice error" role="alert">Não foi possível exibir o conteúdo em Markdown. Recarregue a página para tentar novamente.</p>';
  return `<div class="rich-text rich-text--markdown">${html}</div>`;
}
