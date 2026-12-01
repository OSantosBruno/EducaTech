// Recursos da moldura comum (V1.5): busca rápida, sino de notificações e preferências do aparelho.
// Todo texto vindo da API passa por escape(); links das notificações só são aceitos no formato de rota interna.
import { api } from "./api.js?v=1.5";
import { courseBadge, escape, glyph } from "./academic.js?v=1.5";

const ROUTE = /^#[a-z-]+(\/[0-9a-f-]{36})?$/i;
const safeLink = (link) => (ROUTE.test(link || "") ? link : "#inicio");
const when = (value) => {
  const minutes = Math.round((Date.now() - new Date(value).getTime()) / 60000);
  if (minutes < 1) return "agora";
  if (minutes < 60) return `há ${minutes} min`;
  if (minutes < 1440) return `há ${Math.round(minutes / 60)} h`;
  return new Date(value).toLocaleDateString("pt-BR");
};

// ===== Busca (Ctrl+K ou "/") =====
let searchTimer;
let searchRun = 0;
export function openSearch() {
  const dialog = document.querySelector("#search-dialog");
  if (dialog.open) return;
  dialog.showModal();
  const input = dialog.querySelector("#search-input");
  input.select();
}
async function runSearch(term) {
  const results = document.querySelector("#search-results");
  const run = ++searchRun;
  if (term.trim().length < 2) {
    results.innerHTML = '<p class="muted search-hint">Digite pelo menos 2 letras. Atalho: Ctrl+K.</p>';
    return;
  }
  const data = await api(`/search?q=${encodeURIComponent(term.trim())}`);
  if (run !== searchRun) return;
  const group = (title, items, row) =>
    items.length ? `<section><h2>${title}</h2><ul>${items.map((item) => `<li>${row(item)}</li>`).join("")}</ul></section>` : "";
  const html =
    group("Disciplinas", data.courses, (c) => `<a href="#curso/${c.id}">${courseBadge(c, "small")}<span>${escape(c.title)}</span></a>`) +
    group("Atividades", data.lessons, (l) => `<a href="#atividade/${l.id}">${glyph("file-text")}<span>${escape(l.title)}<small>${escape(l.courseTitle)}</small></span></a>`) +
    group("Tópicos do fórum", data.topics, (t) => `<a href="#topico/${t.id}">${glyph("messages-square")}<span>${escape(t.title)}<small>${escape(t.courseTitle)}</small></span></a>`);
  results.innerHTML = html || `<p class="muted search-hint">Nada encontrado para “${escape(term.trim())}”.</p>`;
}
export function initSearch() {
  const dialog = document.querySelector("#search-dialog");
  const input = dialog.querySelector("#search-input");
  // Em campo de busca, o Esc do navegador só limpa o texto; aqui ele fecha a busca, como esperado.
  input.addEventListener("keydown", (event) => {
    if (event.key === "Escape") {
      event.preventDefault();
      dialog.close();
    }
  });
  input.addEventListener("input", () => {
    clearTimeout(searchTimer);
    searchTimer = setTimeout(() => runSearch(input.value).catch((error) => {
      document.querySelector("#search-results").innerHTML = `<p class="notice error" role="alert">${escape(error.message)}</p>`;
    }), 250);
  });
  // Enter abre o primeiro resultado.
  dialog.querySelector("form").addEventListener("submit", (event) => {
    const first = dialog.querySelector("#search-results a");
    if (!first) {
      event.preventDefault();
      return;
    }
    location.hash = first.getAttribute("href");
  });
  dialog.addEventListener("click", (event) => {
    if (event.target === dialog || event.target.closest("#search-results a")) dialog.close();
  });
  document.addEventListener("keydown", (event) => {
    const typing = event.target.closest?.("input, textarea, select, [contenteditable]");
    if ((event.key === "k" && (event.ctrlKey || event.metaKey)) || (event.key === "/" && !typing)) {
      if (!document.querySelector("[data-action=open-search]")) return;
      event.preventDefault();
      openSearch();
    }
  });
  runSearch("");
}

// ===== Notificações =====
let unread = 0;
// Dono e hora da última contagem: navegar não consulta a API a cada tela (o limite global é por IP,
// e numa sala com NAT todos dividem o mesmo). Troca de conta zera o contador na hora.
let counted = { owner: null, at: 0 };
const icons = { notice: "megaphone", forum_reply: "messages-square", grade: "chart-column", certificate: "award", calendar: "calendar-days", account: "shield-check" };
export function bellButton() {
  return `<button type="button" class="round-btn bell" data-action="open-notifications" aria-haspopup="dialog" aria-label="${bellLabel()}">${glyph("bell")}<span class="bell-count" ${unread ? "" : "hidden"}>${unread > 99 ? "99+" : unread}</span></button>`;
}
const bellLabel = () => (unread ? `Notificações, ${unread} não ${unread === 1 ? "lida" : "lidas"}` : "Notificações");
function paintBell() {
  for (const bell of document.querySelectorAll(".bell")) {
    const count = bell.querySelector(".bell-count");
    count.hidden = !unread;
    count.textContent = unread > 99 ? "99+" : String(unread);
    bell.setAttribute("aria-label", bellLabel());
  }
}
export async function refreshUnread(owner, force = false) {
  if (owner !== counted.owner) {
    unread = 0;
    paintBell();
    force = true;
  }
  if (!force && Date.now() - counted.at < 30000) return;
  counted = { owner, at: Date.now() };
  try {
    unread = (await api("/me/notifications?page=1")).unread;
    paintBell();
  } catch {
    // Sem rede ou sessão expirada: o contador fica como estava; a próxima navegação tenta de novo.
    counted.at = 0;
  }
}
export async function openNotifications() {
  const panel = document.querySelector("#notifications");
  panel.innerHTML = '<p class="muted notifications-loading" role="status">Carregando notificações…</p>';
  panel.showModal();
  const data = await api("/me/notifications?page=1");
  unread = data.unread;
  paintBell();
  panel.innerHTML = `<header class="notifications-head"><h2 id="notifications-title">Notificações</h2><div class="actions">${data.unread ? `<button type="button" class="btn small secondary" data-action="read-all-notifications">Marcar todas como lidas</button>` : ""}<button type="button" class="round-btn" data-action="close-notifications" aria-label="Fechar notificações">${glyph("x")}</button></div></header>${
    data.items.length
      ? `<ul class="notification-list">${data.items
          .map(
            (n) =>
              `<li><a class="notification ${n.read ? "" : "unread"}" href="${escape(safeLink(n.link))}" data-action="open-notification" data-id="${escape(n.id)}">${glyph(icons[n.kind] || "bell")}<span><strong>${escape(n.title)}</strong>${n.body ? `<span>${escape(n.body)}</span>` : ""}<small>${when(n.createdAt)}${n.read ? "" : " · não lida"}</small></span></a></li>`,
          )
          .join("")}</ul>`
      : '<p class="muted notifications-empty">Nenhuma notificação por enquanto. Avisos, respostas no fórum, notas, certificados e eventos aparecem aqui.</p>'
  }`;
}
export async function markNotifications(ids) {
  await api("/me/notifications/read", { method: "POST", body: { ids } });
  await refreshUnread(counted.owner, true);
}

// ===== Aparência e acessibilidade (salvas no aparelho) =====
export function preferencesSection() {
  const prefs = window.educatechPrefs.read();
  const radio = (name, value, label, icon) =>
    `<label class="choice"><input type="radio" name="${name}" value="${value}" data-pref ${String(prefs[name.replace("pref-", "")]) === value ? "checked" : ""}>${icon ? glyph(icon) : ""}<span>${label}</span></label>`;
  return `<section class="card content-block" aria-labelledby="prefs-title"><h2 id="prefs-title">${glyph("settings")} Aparência e acessibilidade</h2><p class="muted">Valem só neste aparelho e são aplicadas na hora.</p><fieldset class="choice-group"><legend>Tema</legend><div class="choices">${radio("pref-theme", "system", "Igual ao sistema", "monitor")}${radio("pref-theme", "light", "Claro", "sun")}${radio("pref-theme", "dark", "Escuro", "moon")}</div></fieldset><fieldset class="choice-group"><legend>Tamanho do texto</legend><div class="choices">${radio("pref-text", "100", "Padrão", "a-large-small")}${radio("pref-text", "112", "Grande")}${radio("pref-text", "125", "Maior")}</div></fieldset><label class="check"><input type="checkbox" name="pref-contrast" data-pref ${prefs.contrast ? "checked" : ""}>${glyph("contrast")} Alto contraste (textos e bordas mais fortes)</label><label class="check"><input type="checkbox" name="pref-motion" data-pref ${prefs.motion ? "checked" : ""}>${glyph("pause")} Reduzir animações</label></section>`;
}
export function savePreference(input) {
  const key = input.name.replace("pref-", "");
  window.educatechPrefs.save({ [key]: input.type === "checkbox" ? input.checked : input.value });
}
