import { api, getSession } from "./api.js?v=1.5";
import { escape, field, button, localDateTime } from "./academic.js?v=1.5";

// Pagination and authorization snapshots belong to one authenticated resource.
let scope = "";
let pages = { meetings: 1, attendance: 1 };
/** @type {import("./api.js?v=1.5").CohortDto | null} */
let cohort = null;
/** @type {import("./api.js?v=1.5").MeetingDto | null} */
let meeting = null;
function enter(route) {
  const key = `${getSession()?.user.id}:${route}`;
  if (scope !== key) {
    scope = key;
    pages = { meetings: 1, attendance: 1 };
    cohort = null;
    meeting = null;
  }
  return key;
}
const manages = (resource) => getSession()?.user.role !== "Student" && resource.canManage;
const editable = (resource) => manages(resource) && !resource.archived && !resource.cohortArchived;
const timestamp = (value) => escape(new Date(value).toLocaleString("pt-BR"));
const status = (present) => present === null ? "Não registrado" : present ? "Presente" : "Ausente";
const heading = (title, description, actions) =>
  `<header class="page-head"><div><h1>${escape(title)}</h1><p class="muted">${escape(description)}</p></div><div class="actions">${actions}</div></header>`;
const pagination = (kind, page, count) =>
  `<nav class="pager" aria-label="Paginação de ${kind === "meetings" ? "aulas" : "chamada"}">${page > 1 ? button("Anterior", `diary-${kind}-prev`, "", true) : ""}<span>Página ${page}</span>${count === 50 && page < 10000 ? button("Próxima", `diary-${kind}-next`, "", true) : ""}</nav>`;
const meetingForm = (cohortId, item) =>
  `<form id="diary-meeting-form" class="form" data-cohort="${escape(cohortId)}" data-id="${escape(item?.id || "")}"><h2>${item ? "Editar aula" : "Nova aula"}</h2>${field("Título da aula", "title", "text", item?.title || "", 'required maxlength="160"')}${field("Data e horário", "startsAt", "datetime-local", item ? localDateTime(item.startsAt) : "", "required")}<p class="muted">Horário local. A chamada fica disponível somente a partir do horário da aula. Após existir chamada, a data não pode ser alterada.</p><label class="field">Conteúdo ministrado<textarea name="content" required maxlength="4000">${escape(item?.content || "")}</textarea></label><p class="notice error" role="alert" data-form-error tabindex="-1" hidden></p><button class="btn" type="submit">${item ? "Salvar aula" : "Registrar aula"}</button></form>`;

export async function diaryPage(cohortId) {
  const key = enter(`diary:${cohortId}`);
  const page = pages.meetings;
  /** @type {[import("./api.js?v=1.5").CohortDto, import("./api.js?v=1.5").MeetingDto[]]} */
  const [current, rows] = await Promise.all([
    api(`/cohorts/${cohortId}`),
    api(`/cohorts/${cohortId}/meetings?page=${page}`),
  ]);
  if (scope === key) cohort = current;
  const student = getSession()?.user.role === "Student";
  return `${heading("Diário da turma", `${current.title} · ${current.courseTitle}`, `<a class="btn secondary" href="#turma/${escape(cohortId)}">Voltar à turma</a>`)}<div class="stack">${current.archived ? '<p class="notice">Turma arquivada: apenas consulta do histórico está disponível.</p>' : ""}<section class="card table-wrap"><table><caption>Aulas da turma</caption><thead><tr><th>Data e horário</th><th>Aula</th><th>Situação</th>${student ? "<th>Sua presença</th>" : ""}<th>Ação</th></tr></thead><tbody>${rows.map((item) => `<tr><td>${timestamp(item.startsAt)}</td><td>${escape(item.title)}</td><td>${item.archived ? "Arquivada" : "Ativa"}</td>${student ? `<td>${status(item.present)}${item.recordedAt ? `<br><small>Registrado em ${timestamp(item.recordedAt)}</small>` : ""}</td>` : ""}<td><a class="btn secondary" href="#aula/${escape(item.id)}">Ver aula<span class="sr-only">: ${escape(item.title)}</span></a></td></tr>`).join("") || `<tr><td colspan="${student ? 5 : 4}">Nenhuma aula nesta página.</td></tr>`}</tbody></table>${pagination("meetings", page, rows.length)}</section>${editable(current) ? `<section class="card">${meetingForm(cohortId)}</section>` : ""}</div>`;
}

const attendanceRow = (row, canRecord) =>
  `<tr data-attendance-user="${escape(row.userId)}"><th scope="row">${escape(row.name)}</th><td>${escape(row.registrationNumber)}</td><td>${row.activeMember ? "Atual" : "Vínculo encerrado"}</td><td>${status(row.present)}${row.recordedAt ? `<br><small>${timestamp(row.recordedAt)}</small>` : ""}${row.reason ? `<p>${escape(row.reason)}</p>` : ""}</td>${canRecord ? `<td><label class="field">Presença de ${escape(row.name)}<select name="present-${escape(row.userId)}" data-attendance-present aria-describedby="attendance-help"><option value="">Não registrado</option><option value="true">Presente</option><option value="false">Ausente</option></select></label><label class="field">Justificativa para ${escape(row.name)}<textarea name="reason-${escape(row.userId)}" data-attendance-reason maxlength="500" aria-describedby="attendance-help"></textarea></label></td>` : ""}</tr>`;

export async function meetingPage(id) {
  const key = enter(`meeting:${id}`);
  const page = pages.attendance;
  /** @type {import("./api.js?v=1.5").MeetingDto} */
  const current = await api(`/meetings/${id}`);
  if (scope === key) meeting = current;
  const manager = manages(current);
  const canEdit = editable(current);
  const canRecord = canEdit && new Date(current.startsAt).getTime() <= Date.now();
  // Never request classmates' attendance for a student, even on an archived meeting.
  /** @type {import("./api.js?v=1.5").AttendanceRowDto[]} */
  const rows = manager ? await api(`/meetings/${id}/attendance?page=${page}`) : [];
  const attendance = manager ? `<section class="card table-wrap"><h2>Chamada</h2>${canEdit && !canRecord ? `<p class="notice">A chamada só pode ser registrada a partir do horário da aula.</p><div class="actions">${button("Atualizar disponibilidade", "diary-retry", "", true)}</div>` : ""}${canRecord ? '<p id="attendance-help" class="muted">Selecione explicitamente Presente ou Ausente e informe uma justificativa de 5 a 500 caracteres para cada lançamento. Não registrado não envia alteração. O estado anterior aparece na coluna Último registro. Salve antes de mudar de página; cada envio acrescenta histórico, sem alterar notas ou frequência manual.</p><form id="diary-attendance-form" class="form" data-id="' + escape(id) + '">' : ""}<table><caption>Participantes atuais e alunos com registro anterior nesta aula</caption><thead><tr><th>Aluno</th><th>Matrícula</th><th>Vínculo</th><th>Último registro</th>${canRecord ? "<th>Novo lançamento</th>" : ""}</tr></thead><tbody>${rows.map((row) => attendanceRow(row, canRecord)).join("") || `<tr><td colspan="${canRecord ? 5 : 4}">Nenhum participante nesta página.</td></tr>`}</tbody></table>${canRecord ? `<p class="notice error" role="alert" data-form-error tabindex="-1" hidden></p><button class="btn" type="submit" ${rows.length ? "" : "disabled"}>Salvar chamada</button></form>` : ""}${pagination("attendance", page, rows.length)}</section>` : "";
  return `${heading(current.title, `${current.cohortTitle} · ${current.courseTitle}`, `<a class="btn secondary" href="#diario/${escape(current.cohortId)}">Voltar ao diário</a>`)}<div class="stack"><article class="card"><h2>Sobre a aula</h2><p>Data e horário: <strong>${timestamp(current.startsAt)}</strong></p><p>Situação: <strong>${current.archived ? "Arquivada" : "Ativa"}</strong></p><h3>Conteúdo ministrado</h3>${current.content.split(/\r?\n/).map((line) => `<p>${escape(line)}</p>`).join("")}${current.archived || current.cohortArchived ? '<p class="notice">Aula ou turma arquivada: apenas consulta do histórico está disponível.</p>' : ""}${!manager ? `<p>Sua presença: <strong>${status(current.present)}</strong></p>${current.recordedAt ? `<p>Registrado em ${timestamp(current.recordedAt)}.</p>` : ""}` : ""}</article>${canEdit ? `<section class="card">${meetingForm(current.cohortId, current)}<div class="actions">${button("Arquivar aula", "diary-archive", id, true)}</div></section>` : ""}${attendance}</div>`;
}

export async function diaryAction(target, { render, confirmAction, toast }) {
  const { action, id } = target.dataset;
  const match = /^diary-(meetings|attendance)-(prev|next)$/.exec(action);
  if (match) {
    if (match[1] === "attendance") {
      const form = document.querySelector("#diary-attendance-form");
      const pending = form && Array.from(form.querySelectorAll("[data-attendance-present]")).some((select) => select.value !== "");
      if (pending && !await confirmAction("Descartar lançamentos não salvos?", "Salve a chamada antes de mudar de página para preservar os lançamentos selecionados.", "Descartar e mudar de página")) return;
    }
    const kind = match[1];
    pages[kind] = Math.max(1, Math.min(10000, pages[kind] + (match[2] === "next" ? 1 : -1)));
  } else if (action === "diary-archive") {
    if (!meeting || meeting.id !== id || !editable(meeting)) throw new Error("Esta aula está disponível somente para consulta.");
    if (!await confirmAction("Arquivar aula?", "A aula, a chamada e todas as correções serão preservadas no histórico. Não será possível editar nem registrar chamada.", "Arquivar aula")) return;
    await api(`/meetings/${id}`, { method: "DELETE" });
    toast("Aula arquivada. Histórico preservado.");
  }
  await render();
}

function meetingInput(values, original) {
  const title = values.title.trim();
  const content = values.content.trim();
  if (!title || title.length > 160) throw new Error("Informe um título da aula de até 160 caracteres.");
  if (!content || content.length > 4000) throw new Error("Informe o conteúdo ministrado de até 4000 caracteres.");
  const date = new Date(values.startsAt);
  if (!/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}$/.test(values.startsAt) || !Number.isFinite(date.getTime()) || localDateTime(date.toISOString()) !== values.startsAt)
    throw new Error("Informe uma data e horário válidos no seu horário local.");
  // Preserve seconds/precision when only the title or content changes.
  const startsAt = original && localDateTime(original.startsAt) === values.startsAt ? original.startsAt : date.toISOString();
  return { title, content, startsAt };
}

export async function submitDiary(form, values, { render, navigate, toast }) {
  if (form.id === "diary-meeting-form") {
    const id = form.dataset.id;
    const resource = id ? meeting : cohort;
    if (!resource || !editable(resource) || (id ? meeting.id !== id : cohort.id !== form.dataset.cohort))
      throw new Error("Esta aula ou turma está disponível somente para consulta.");
    const body = meetingInput(values, id ? meeting : null);
    const result = await api(id ? `/meetings/${id}` : `/cohorts/${form.dataset.cohort}/meetings`, { method: id ? "PUT" : "POST", body });
    toast(id ? "Aula atualizada." : "Aula registrada.");
    if (id) await render();
    else navigate(`aula/${result.id}`);
    return;
  }
  if (!meeting || meeting.id !== form.dataset.id || !editable(meeting))
    throw new Error("Esta aula está disponível somente para consulta.");
  if (new Date(meeting.startsAt).getTime() > Date.now())
    throw new Error("A chamada só pode ser registrada a partir do horário da aula.");
  /** @type {import("./api.js?v=1.5").AttendanceEntryInput[]} */
  const records = [];
  for (const row of form.querySelectorAll("[data-attendance-user]")) {
    const select = row.querySelector("[data-attendance-present]");
    if (select.value === "") continue;
    if (select.value !== "true" && select.value !== "false") throw new Error("Selecione Presente ou Ausente para registrar a chamada.");
    const reason = row.querySelector("[data-attendance-reason]").value.trim();
    if (reason.length < 5 || reason.length > 500) {
      row.querySelector("[data-attendance-reason]").focus();
      throw new Error("Informe uma justificativa de 5 a 500 caracteres para cada presença selecionada.");
    }
    records.push({ userId: row.dataset.attendanceUser, present: select.value === "true", reason });
  }
  if (!records.length) throw new Error("Selecione Presente ou Ausente para ao menos um aluno antes de salvar a chamada.");
  if (records.length > 100) throw new Error("Envie no máximo 100 lançamentos por vez.");
  await api(`/meetings/${meeting.id}/attendance`, { method: "PUT", body: { records } });
  toast("Chamada salva. Histórico preservado.");
  await render();
}
