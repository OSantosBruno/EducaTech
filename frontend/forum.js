// Fórum por disciplina e indicadores de risco (V1.5). Texto puro escapado; Markdown derivado pela API.
import { api } from "./api.js?v=1.5";
import { button, contentFormatField, escape, field, head, pager, roles } from "./academic.js?v=1.5";
import { renderRichText } from "./rich-text.js";

const when = (value) => new Date(value).toLocaleString("pt-BR");
const crumbs = (items) =>
  `<nav class="breadcrumb" aria-label="Trilha de navegação">${items
    .map(([href, label], i) =>
      i === items.length - 1
        ? `<span aria-current="page">${escape(label)}</span>`
        : `<a href="${href}">${escape(label)}</a><span aria-hidden="true">›</span>`,
    )
    .join("")}</nav>`;
const courseTitle = async (courseId) =>
  (await api("/courses")).find((c) => c.id === courseId)?.title || "Disciplina";

/** Tópico aberto: usado pelos botões de editar e ocultar para achar a mensagem. */
export let currentTopic = null;

export async function forumPage(courseId, page = 1) {
  const [topics, title] = await Promise.all([
    api(`/courses/${courseId}/forum?page=${page}`),
    courseTitle(courseId),
  ]);
  const list =
    topics
      .map(
        (t) =>
          `<article class="card forum-topic"><h2><a href="#topico/${t.id}">${escape(t.title)}</a></h2><p class="muted">Aberto por ${escape(t.authorName)} em ${when(t.createdAt)}. ${t.replies === 1 ? "1 resposta" : `${t.replies} respostas`}; última mensagem em ${when(t.lastPostAt)}.</p>${t.hidden ? '<p><span class="badge">Oculto para os alunos</span></p>' : ""}</article>`,
      )
      .join("") ||
    '<p class="card">Nenhum tópico ainda. Abra o primeiro com a sua dúvida ou ideia.</p>';
  return `${crumbs([
    ["#cursos", "Disciplinas"],
    [`#curso/${courseId}`, title],
    ["", "Fórum"],
  ])}${head("Fórum da disciplina", title, "Tire dúvidas e troque ideias com a turma e a equipe. Mensagens ofensivas ou discriminatórias são ocultadas pela equipe.")}<div class="split"><section class="stack">${list}${pager(page, topics.length, "forum")}</section><aside class="card"><form id="forum-topic-form" class="form" data-id="${courseId}"><h2>Novo tópico</h2>${field("Título", "title", "text", "", 'required maxlength="160"')}${contentFormatField("Formato da mensagem")}<label class="field">Mensagem<textarea name="body" required maxlength="4000" rows="6"></textarea></label><p class="notice error" role="alert" data-form-error hidden></p><button class="btn" type="submit">Publicar tópico</button></form></aside></div>`;
}

function post(p) {
  const name = escape(p.authorName);
  const hiddenNote = p.hidden
    ? `<p class="notice">${p.hiddenByAuthor ? "Mensagem ocultada pelo autor." : `Mensagem ocultada pela equipe. Motivo: ${escape(p.hiddenReason || "")}`}${p.body !== null ? " O texto abaixo só aparece para você e para a equipe." : ""}</p>`
    : "";
  const actions = [
    p.canEdit ? button(`Editar<span class="sr-only"> sua mensagem</span>`, "forum-edit", p.id, true) : "",
    p.canHide
      ? button(
          `Ocultar<span class="sr-only"> mensagem de ${name}</span>`,
          p.mine ? "forum-hide-own" : "forum-hide-staff",
          p.id,
          true,
        )
      : "",
  ].join("");
  return `<article class="card forum-post" aria-label="Mensagem de ${name}"><header class="forum-meta"><strong>${name}</strong> <span class="badge">${roles[p.authorRole] || "Usuário"}</span> <span class="muted">${when(p.createdAt)}${p.editedAt ? " (editada)" : ""}</span></header>${hiddenNote}${p.body !== null ? `<div class="forum-body">${renderRichText(p.body, p.contentFormat, p.bodyHtml)}</div>` : ""}${actions ? `<div class="actions">${actions}</div>` : ""}<div data-forum-editor="${p.id}"></div></article>`;
}

export async function topicPage(topicId) {
  const topic = await api(`/forum/topics/${topicId}`);
  currentTopic = topic;
  const hideTopic = topic.canHide
    ? button(
        "Ocultar tópico",
        topic.posts[0]?.mine ? "forum-hide-topic-own" : "forum-hide-topic-staff",
        topic.id,
        true,
      )
    : "";
  return `${crumbs([
    ["#cursos", "Disciplinas"],
    [`#curso/${topic.courseId}`, topic.courseTitle],
    [`#forum/${topic.courseId}`, "Fórum"],
    ["", topic.title],
  ])}${head("Fórum da disciplina", topic.title, topic.courseTitle, hideTopic)}${topic.hidden ? `<p class="notice">Tópico oculto para os alunos.${topic.hiddenReason ? ` Motivo: ${escape(topic.hiddenReason)}` : ""}</p>` : ""}<div data-forum-editor="${topic.id}"></div><section class="stack">${topic.posts.map(post).join("")}</section>${topic.hidden ? "" : `<form id="forum-reply-form" class="card form content-block" data-id="${topic.id}"><h2>Responder</h2>${contentFormatField("Formato da mensagem")}<label class="field">Sua resposta<textarea name="body" required maxlength="4000" rows="5"></textarea></label><p class="notice error" role="alert" data-form-error hidden></p><button class="btn" type="submit">Publicar resposta</button></form>`}`;
}

// Formulários abertos no lugar da mensagem (edição) ou do tópico (motivo da ocultação).
export function editForm(postId) {
  const post = currentTopic?.posts.find((p) => p.id === postId);
  const body = post?.body ?? "";
  return `<form class="forum-edit-form form" data-id="${postId}">${contentFormatField("Formato da mensagem", post?.contentFormat)}<label class="field">Editar mensagem<textarea name="body" required maxlength="4000" rows="5">\n${escape(body)}</textarea></label><p class="muted">Você pode editar por até 15 minutos depois de publicar. O texto anterior fica guardado.</p><p class="notice error" role="alert" data-form-error hidden></p><div class="actions"><button class="btn" type="submit">Salvar mensagem</button></div></form>`;
}
export function reasonForm(id, kind) {
  return `<form class="forum-hide-form form" data-id="${id}" data-kind="${kind}">${field("Motivo (aparece para a turma)", "reason", "text", "", 'required maxlength="300"')}<p class="notice error" role="alert" data-form-error hidden></p><button class="btn danger" type="submit">${kind === "topic" ? "Ocultar tópico" : "Ocultar mensagem"}</button></form>`;
}

const levels = { high: "Alto", medium: "Médio", low: "Baixo" };
export async function riskPage(courseId, page = 1) {
  const [rows, title] = await Promise.all([
    api(`/courses/${courseId}/risk?page=${page}`),
    courseTitle(courseId),
  ]);
  return `${crumbs([
    ["#relatorios", "Relatórios"],
    ["", `Risco em ${title}`],
  ])}${head("Indicadores de risco", title, "Alunos com mais chance de abandonar ou reprovar, do maior para o menor risco. Use para oferecer apoio, nunca para punir. Visível só para a equipe da disciplina.")}<section class="card content-block"><h2>Como a pontuação é calculada</h2><ul><li>14 dias ou mais sem atividade: 35 pontos (de 7 a 13 dias: 20).</li><li>Menos de 25% de progresso após 14 dias de matrícula: 25 pontos.</li><li>Nota abaixo de 7: 25 pontos.</li><li>Frequência lançada abaixo de 75%: 15 pontos.</li></ul><p class="muted">Risco alto a partir de 60 pontos e médio a partir de 30. Disciplina concluída com nota suficiente não pontua.</p></section><div class="card table-wrap"><table><caption>Alunos de ${escape(title)}</caption><thead><tr><th>Aluno</th><th>Risco</th><th>Progresso</th><th>Sem atividade</th><th>Nota</th><th>Frequência</th><th>Motivos</th></tr></thead><tbody>${
    rows
      .map(
        (r) =>
          `<tr><td><a href="#aluno/${r.userId}">${escape(r.studentName)}</a><br><small>${escape(r.registrationNumber)}</small></td><td><span class="badge risk-${r.level}">${levels[r.level]}</span> ${r.points} pontos</td><td>${r.progress}%</td><td>${r.daysInactive === 1 ? "1 dia" : `${r.daysInactive} dias`}</td><td>${r.grade === null ? "Sem nota" : r.grade.toFixed(1)}</td><td>${r.attendance === null ? "Não lançada" : `${r.attendance}%`}</td><td>${r.reasons.length ? `<ul>${r.reasons.map((x) => `<li>${escape(x)}</li>`).join("")}</ul>` : "Nenhum sinal de risco."}</td></tr>`,
      )
      .join("") || '<tr><td colspan="7">Nenhum aluno matriculado nesta disciplina.</td></tr>'
  }</tbody></table>${pager(page, rows.length, "risk")}</div>`;
}
