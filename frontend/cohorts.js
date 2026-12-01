import { api, getSession } from "./api.js?v=1.5";
import { escape, field, button } from "./academic.js?v=1.5";

// State belongs to one authenticated route; changing owner or resource resets all pages.
let scope = "";
let pages = { list: 1, members: 1, candidates: 1 };
function enter(route) {
  const key = `${getSession()?.user.id}:${route}`;
  if (scope !== key) {
    scope = key;
    pages = { list: 1, members: 1, candidates: 1 };
  }
}
const pagination = (kind, page, count) =>
  `<nav class="pager" aria-label="Paginação de ${kind === "list" ? "turmas" : kind === "members" ? "participantes" : "candidatos"}">${page > 1 ? button("Anterior", `cohort-${kind}-prev`, "", true) : ""}<span>Página ${page}</span>${count === 50 && page < 10000 ? button("Próxima", `cohort-${kind}-next`, "", true) : ""}</nav>`;
const heading = (title, description, actions = "") =>
  `<header class="page-head"><div><h1>${escape(title)}</h1><p class="muted">${escape(description)}</p></div><div class="actions">${actions}</div></header>`;
const timestamp = (value) => escape(new Date(value).toLocaleString("pt-BR"));
const cohortForm = (courseId, cohort) =>
  `<form id="cohort-form" class="form" data-course="${escape(courseId)}" data-id="${escape(cohort?.id || "")}"><h2>${cohort ? "Editar turma" : "Nova turma"}</h2>${field("Título da turma", "title", "text", cohort?.title || "", 'required maxlength="160"')}<label class="field">Descrição (opcional)<textarea name="description" maxlength="2000">${escape(cohort?.description || "")}</textarea></label><p class="notice error" role="alert" data-form-error hidden></p><button class="btn" type="submit">${cohort ? "Salvar turma" : "Criar turma"}</button></form>`;

export async function cohortsPage(courseId) {
  enter(`list:${courseId || "me"}`);
  const page = pages.list;
  const rows = await api(courseId ? `/courses/${courseId}/cohorts?page=${page}` : `/me/cohorts?page=${page}`);
  // The scoped list endpoint has already authorized staff, including on an empty page.
  const canCreate = courseId && getSession()?.user.role !== "Student";
  return `${heading("Turmas", "Consulte turmas atuais e anteriores desta disciplina.", courseId ? `<a class="btn secondary" href="#curso/${escape(courseId)}">Voltar à disciplina</a>` : '<a class="btn secondary" href="#cursos">Ver disciplinas</a>')}<div class="stack"><section class="card table-wrap"><table><caption>${courseId ? "Turmas da disciplina" : "Minhas turmas"}</caption><thead><tr><th>Turma</th><th>Disciplina</th><th>Situação</th><th>Seu vínculo</th><th>Ação</th></tr></thead><tbody>${rows.map((c) => `<tr><td>${escape(c.title)}</td><td>${escape(c.courseTitle)}</td><td>${c.archived ? "Arquivada" : "Ativa"}</td><td>${c.activeMember ? "Atual" : c.canManage ? "Equipe" : "Anterior"}</td><td><a class="btn secondary" href="#turma/${escape(c.id)}">Ver turma<span class="sr-only"> ${escape(c.title)}</span></a></td></tr>`).join("") || '<tr><td colspan="5">Nenhuma turma encontrada nesta página.</td></tr>'}</tbody></table>${pagination("list", page, rows.length)}</section>${canCreate ? `<section class="card">${cohortForm(courseId)}</section>` : ""}</div>`;
}

export async function cohortPage(id) {
  enter(`detail:${id}`);
  const c = await api(`/cohorts/${id}`);
  const memberPage = pages.members;
  const candidatePage = pages.candidates;
  const editable = c.canManage && !c.archived;
  const [members, candidates] = await Promise.all([
    c.canManage ? api(`/cohorts/${id}/members?page=${memberPage}`) : [],
    editable ? api(`/cohorts/${id}/candidates?page=${candidatePage}`) : [],
  ]);
  return `${heading(c.title, c.courseTitle, `<a class="btn secondary" href="#diario/${escape(c.id)}">Diário da turma</a><a class="btn secondary" href="#turmas/${escape(c.courseId)}">Voltar às turmas</a>`)}<div class="stack"><section class="card"><h2>Sobre a turma</h2><p>${escape(c.description) || "Sem descrição."}</p><p>Situação: <strong>${c.archived ? "Arquivada" : "Ativa"}</strong> · ${escape(c.activeMembers)} participante(s) ativo(s).</p>${!c.canManage ? `<p>Seu vínculo: ${c.activeMember ? "atual" : "anterior"}.</p>` : ""}${c.archived ? '<p class="notice">Turma arquivada: apenas consulta do histórico está disponível.</p>' : ""}</section>${editable ? `<section class="card">${cohortForm(c.courseId, c)}<div class="actions">${button("Arquivar turma", "cohort-archive", c.id, true)}</div></section>` : ""}${c.canManage ? `<section class="card table-wrap"><h2>Participantes e histórico</h2><p class="muted">Último vínculo de cada aluno. Remover encerra o vínculo, sem desfazer a matrícula na disciplina. Readmitir cria um novo episódio no histórico.</p><table><caption>Último vínculo por aluno</caption><thead><tr><th>Aluno</th><th>Matrícula</th><th>Situação</th><th>Entrada</th><th>Saída</th>${editable ? "<th>Ação</th>" : ""}</tr></thead><tbody>${members.map((m) => `<tr><td>${escape(m.name)}</td><td>${escape(m.registrationNumber)}</td><td>${m.leftAt ? "Vínculo encerrado" : m.active ? "Atual" : "Conta inativa"}</td><td>${timestamp(m.joinedAt)}</td><td>${m.leftAt ? timestamp(m.leftAt) : "—"}</td>${editable ? `<td>${!m.leftAt ? `<button type="button" class="btn secondary" data-action="cohort-remove" data-id="${escape(c.id)}" data-user="${escape(m.userId)}" aria-label="Remover ${escape(m.name)} da turma">Remover</button>` : "—"}</td>` : ""}</tr>`).join("") || `<tr><td colspan="${editable ? 6 : 5}">Nenhum participante nesta página.</td></tr>`}</tbody></table>${pagination("members", memberPage, members.length)}</section>` : ""}${editable ? `<section class="card"><h2>Adicionar participante</h2><p class="muted">Somente alunos ativos já matriculados nesta disciplina e sem vínculo atual nesta turma.</p>${candidates.length ? `<form id="cohort-member-form" class="form" data-id="${escape(c.id)}"><label class="field">Aluno<select name="userId" required><option value="">Selecione um aluno</option>${candidates.map((u) => `<option value="${escape(u.id)}">${escape(u.name)} · ${escape(u.registrationNumber)}</option>`).join("")}</select></label><p class="notice error" role="alert" data-form-error hidden></p><button class="btn" type="submit">Adicionar à turma</button></form>` : '<p>Nenhum aluno elegível nesta página. A matrícula na disciplina deve ser realizada antes da inclusão.</p>'}${pagination("candidates", candidatePage, candidates.length)}</section>` : ""}</div>`;
}

export async function cohortAction(target, { render, confirmAction, toast }) {
  const { action, id, user } = target.dataset;
  const match = /^cohort-(list|members|candidates)-(prev|next)$/.exec(action);
  if (match) {
    const kind = match[1];
    pages[kind] = Math.max(1, Math.min(10000, pages[kind] + (match[2] === "next" ? 1 : -1)));
    await render();
    return;
  }
  if (action === "cohort-archive") {
    if (!await confirmAction("Arquivar turma?", "A turma e os vínculos serão preservados para consulta. Não será possível editar nem alterar participantes.", "Arquivar turma")) return;
    await api(`/cohorts/${id}`, { method: "DELETE" });
    toast("Turma arquivada. Histórico preservado.");
  } else if (action === "cohort-remove") {
    if (!await confirmAction("Remover participante?", "O vínculo com esta turma será encerrado. A matrícula na disciplina e o histórico serão preservados.", "Remover participante")) return;
    await api(`/cohorts/${id}/members/${user}`, { method: "DELETE" });
    pages.members = 1;
    pages.candidates = 1;
    toast("Vínculo encerrado. Matrícula preservada.");
  }
  await render();
}

export async function submitCohort(form, values, { render, navigate, toast }) {
  if (form.id === "cohort-form") {
    const title = values.title.trim();
    if (!title) throw new Error("Informe o título da turma.");
    const id = form.dataset.id;
    const result = await api(id ? `/cohorts/${id}` : `/courses/${form.dataset.course}/cohorts`, {
      method: id ? "PUT" : "POST",
      body: { title, description: values.description },
    });
    toast(id ? "Turma atualizada." : "Turma criada.");
    if (id) await render();
    else navigate(`turma/${result.id}`);
  } else {
    await api(`/cohorts/${form.dataset.id}/members`, { method: "POST", body: { userId: values.userId } });
    pages.members = 1;
    pages.candidates = 1;
    toast("Participante adicionado à turma.");
    await render();
  }
}
