import { api, getSession } from "./api.js?v=1.5";

export const escape = (value) =>
  String(value ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
export const roles = {
  Student: "Aluno",
  Teacher: "Professor",
  Coordinator: "Coordenador",
  Admin: "Administrador",
};
export const field = (label, name, type = "text", value = "", extra = "") =>
  `<label class="field">${label}<input name="${name}" type="${type}" value="${escape(value)}" ${extra}></label>`;
/** @param {string} label @param {import("./api.js?v=1.5").ContentFormat} format */
export const contentFormatField = (label, format = "plain") =>
  `<label class="field">${escape(label)}<select name="contentFormat" required><option value="plain" ${format === "plain" ? "selected" : ""}>Texto puro</option><option value="markdown" ${format === "markdown" ? "selected" : ""}>Markdown</option></select></label>`;
export const button = (text, action, id = "", secondary = false) =>
  `<button type="button" class="btn ${secondary ? "secondary" : ""}" data-action="${action}" data-id="${escape(id)}">${text}</button>`;
// Ícone do sprite (frontend/assets/icons.svg). Decorativo: o texto ao lado ou o aria-label do controle dá o nome.
export const glyph = (name, extra = "") =>
  `<svg class="icon ${extra}" aria-hidden="true" focusable="false"><use href="/assets/icons.svg#${name}"></use></svg>`;
// Percentuais inteiros na tela (a API pode mandar 28.57); o valor exato continua no atributo value das barras.
export const percent = (value) => `${Math.round(Number(value))}%`;
export const head = (eyebrow, title, description, actions = "") =>
  `<header class="page-head"><div><p class="eyebrow">${escape(eyebrow)}</p><h1>${escape(title)}</h1><p class="muted">${escape(description)}</p></div><div class="actions">${actions}</div></header>`;
export const pager = (page, count, type) =>
  `<div class="pager">${page > 1 ? button("Anterior", `${type}-prev`, "", true) : ""}<span>Página ${page}</span>${count === 50 ? button("Próxima", `${type}-next`, "", true) : ""}</div>`;
const ufs =
  "AC AL AP AM BA CE DF ES GO MA MT MS MG PA PB PR PE PI RJ RN RS RO RR SC SP SE TO".split(
    " ",
  );
// Máscaras do protótipo original: CPF 000.000.000-00, telefone (00) 00000-0000 e CEP 00000-000.
const masks = {
  cpf: (d) =>
    d.length > 9
      ? `${d.slice(0, 3)}.${d.slice(3, 6)}.${d.slice(6, 9)}-${d.slice(9, 11)}`
      : d.length > 6
        ? `${d.slice(0, 3)}.${d.slice(3, 6)}.${d.slice(6)}`
        : d.length > 3
          ? `${d.slice(0, 3)}.${d.slice(3)}`
          : d,
  phone: (d) =>
    d.length > 10
      ? `(${d.slice(0, 2)}) ${d.slice(2, 7)}-${d.slice(7, 11)}`
      : d.length > 6
        ? `(${d.slice(0, 2)}) ${d.slice(2, 6)}-${d.slice(6)}`
        : d.length > 2
          ? `(${d.slice(0, 2)}) ${d.slice(2)}`
          : d,
  cep: (d) => (d.length > 5 ? `${d.slice(0, 5)}-${d.slice(5, 8)}` : d),
};
export const applyMask = (input) =>
  (input.value = masks[input.dataset.mask](input.value.replace(/\D/g, "")));
export const profileFields = (p) =>
  `<div class="form-row">${field("CPF (opcional)", "cpf", "text", p?.cpf ? masks.cpf(p.cpf) : "", 'inputmode="numeric" maxlength="14" placeholder="000.000.000-00" data-mask="cpf"')}${field("Telefone (opcional)", "phone", "tel", p?.phone || "", 'maxlength="24" placeholder="(00) 00000-0000" autocomplete="tel" data-mask="phone"')}${field("Endereço (opcional)", "address", "text", p?.address || "", 'maxlength="240" autocomplete="street-address"')}${field("Cidade (opcional)", "city", "text", p?.city || "", 'maxlength="120" autocomplete="address-level2"')}<label class="field">Estado — UF (opcional)<select name="state" autocomplete="address-level1"><option value="">UF</option>${ufs.map((uf) => `<option ${p?.state === uf ? "selected" : ""}>${uf}</option>`).join("")}</select></label>${field("CEP (opcional)", "postalCode", "text", p?.postalCode ? masks.cep(p.postalCode) : "", 'inputmode="numeric" maxlength="9" placeholder="00000-000" autocomplete="postal-code" data-mask="cep"')}</div>`;
export const profilePayload = (values) => ({
  name: values.name,
  cpf: values.cpf?.replace(/\D/g, "") || null,
  phone: values.phone || null,
  address: values.address || null,
  city: values.city || null,
  state: values.state || null,
  postalCode: values.postalCode?.replace(/\D/g, "") || null,
});

// Capa da disciplina: cor e ícone escolhidos de listas fixas (as mesmas da API e do app).
export const courseColors = {
  violet: "Violeta",
  indigo: "Anil",
  blue: "Azul",
  teal: "Verde-azulado",
  green: "Verde",
  amber: "Âmbar",
  rose: "Rosa",
  slate: "Grafite",
};
export const courseIcons = {
  "book-open": "Livro",
  "code-xml": "Código",
  database: "Banco de dados",
  palette: "Paleta",
  cpu: "Processador",
  cloud: "Nuvem",
  network: "Redes",
  brain: "Cérebro",
};
// Quadrado colorido com o ícone branco. Valores fora da lista caem no padrão (a API só aceita os da lista).
export const courseBadge = (c, size = "") =>
  `<span class="course-badge course-${c?.color in courseColors ? c.color : "violet"} ${size}" aria-hidden="true">${glyph(c?.icon in courseIcons ? c.icon : "book-open")}</span>`;
const appearanceFields = (c) =>
  `<fieldset class="choice-group"><legend>Cor da capa</legend><div class="swatches">${Object.entries(courseColors)
    .map(
      ([key, label]) =>
        `<label class="swatch course-${key}"><input type="radio" name="color" value="${key}" ${(c?.color || "violet") === key ? "checked" : ""}><span class="sr-only">${label}</span></label>`,
    )
    .join("")}</div></fieldset><fieldset class="choice-group"><legend>Ícone da capa</legend><div class="swatches">${Object.entries(courseIcons)
    .map(
      ([key, label]) =>
        `<label class="swatch icon-choice" title="${label}"><input type="radio" name="icon" value="${key}" ${(c?.icon || "book-open") === key ? "checked" : ""}>${glyph(key)}<span class="sr-only">${label}</span></label>`,
    )
    .join("")}</div></fieldset>`;
export function courseForm(c) {
  return `<form id="course-form" class="form" data-id="${c?.id || ""}"><h2>${c ? "Editar disciplina" : "Nova disciplina"}</h2>${field("Título", "title", "text", c?.title || "", 'required maxlength="160"')}<label class="field">Descrição<textarea name="description" required maxlength="4000">${escape(c?.description || "")}</textarea></label>${field("Carga horária prevista (horas)", "workloadHours", "number", c?.workloadHours || 2, 'required min="1" max="10000"')}${appearanceFields(c)}<label class="check"><input name="published" type="checkbox" ${c?.published ? "checked" : ""}>Publicar no catálogo</label><label class="check"><input name="sequential" type="checkbox" ${c?.sequential ? "checked" : ""}>Desbloquear atividades em sequência</label><div class="actions"><button class="btn" type="submit">Salvar disciplina</button>${c ? button("Cancelar edição", "cancel-edit", "", true) : ""}</div></form>`;
}
const letter = (i) => String.fromCharCode(65 + i);
// Campos de uma questão (2 a 6 alternativas e uma correta), usados na criação da avaliação e no banco de questões.
// `prefix` separa os nomes quando há várias questões no mesmo formulário.
export function questionFields(prefix, q) {
  const options = q?.options || [];
  const correct = Math.max(
    0,
    options.findIndex((o) => o.correct),
  );
  return `<label class="field">Enunciado<textarea name="${prefix}prompt" required maxlength="4000">${escape(q?.prompt || "")}</textarea></label><div class="form-row">${[0, 1, 2, 3, 4, 5].map((i) => field(`Alternativa ${letter(i)}${i < 2 ? "" : " (opcional)"}`, `${prefix}option-${i}`, "text", options[i]?.text || "", `maxlength="2000"${i < 2 ? " required" : ""}`)).join("")}<label class="field">Alternativa correta<select name="${prefix}correct">${[0, 1, 2, 3, 4, 5].map((i) => `<option value="${i}" ${i === correct ? "selected" : ""}>${letter(i)}</option>`).join("")}</select></label></div><label class="field">Explicação (opcional, mostrada ao aluno depois do envio)<textarea name="${prefix}explanation" maxlength="2000">${escape(q?.explanation || "")}</textarea></label>`;
}
// Lê os campos de questionFields; alternativas vazias são ignoradas e a correta precisa estar preenchida.
export function readQuestion(values, prefix) {
  const options = [0, 1, 2, 3, 4, 5].map((i) => ({
    text: String(values[`${prefix}option-${i}`] ?? "").trim(),
    correct: String(i) === values[`${prefix}correct`],
  }));
  const filled = options.filter((o) => o.text);
  if (filled.length < 2)
    throw new Error("Preencha pelo menos duas alternativas em cada questão.");
  if (!filled.some((o) => o.correct))
    throw new Error("A alternativa marcada como correta está vazia.");
  return {
    prompt: String(values[`${prefix}prompt`]).trim(),
    explanation: String(values[`${prefix}explanation`] ?? "").trim() || null,
    options: filled,
  };
}
// Sorteio vazio = todas as questões ativas.
export const drawField = (value = "") =>
  `<div class="field-group">${field("Sortear quantas questões por aluno", "drawCount", "number", value ?? "", 'min="1" max="50" aria-describedby="draw-hint"')}<small id="draw-hint">Deixe vazio para usar todas as questões ativas em cada tentativa.</small></div>`;
// Limite de tentativas por aluno (padrão 3). A correção comentada aparece após cada envio; vale a maior nota.
export const attemptsField = (value = 3) =>
  `<div class="field-group">${field("Tentativas por aluno", "maxAttempts", "number", value, 'required min="1" max="20" aria-describedby="attempts-hint"')}<small id="attempts-hint">De 1 a 20. Vale a maior nota entre as tentativas.</small></div>`;
function questionEditor(index) {
  return `<fieldset class="question-editor" data-question><legend>Questão ${index + 1}</legend>${questionFields(`q${index}-`)}</fieldset>`;
}
export function addQuestion() {
  const list = document.querySelector("#question-editors");
  if (list.children.length >= 50) throw new Error("Limite de 50 questões.");
  list.insertAdjacentHTML("beforeend", questionEditor(list.children.length));
}
export async function administration(page) {
  const courses = await api(`/courses?page=${page}`);
  const manageable = courses.filter((c) => c.canManage);
  const options = manageable
    .map((c) => `<option value="${c.id}">${escape(c.title)}</option>`)
    .join("");
  return `${head("Espaço da instituição", "Gestão de conteúdo", "Gerencie suas disciplinas, unidades, atividades e avaliações.")}<div class="split"><section class="stack"><div class="card table-wrap"><table><caption>Disciplinas cadastradas</caption><thead><tr><th>Disciplina</th><th>Status</th><th>Ações</th></tr></thead><tbody>${manageable.map((c) => `<tr><td>${escape(c.title)}</td><td>${c.published ? "Publicada" : "Rascunho"}</td><td><div class="actions">${button("Editar", "edit-course", c.id, true)}<a class="btn secondary" href="#gerenciar/${c.id}">Gerenciar atividades</a><a class="btn secondary" href="#turmas/${c.id}">Turmas</a></div></td></tr>`).join("") || '<tr><td colspan="3">Nenhuma disciplina atribuída. Consulte a coordenação ou crie uma nova disciplina.</td></tr>'}</tbody></table>${pager(page, courses.length, "courses")}</div><section class="card"><form id="lesson-form" class="form"><h2>Adicionar atividade</h2><label class="field">Disciplina<select name="courseId" required>${options}</select></label>${field("Nome da unidade", "moduleTitle", "text", "", 'required maxlength="160"')}${field("Título da atividade", "title", "text", "", 'required maxlength="160"')}${contentFormatField("Formato do conteúdo")}<label class="field">Conteúdo em texto<textarea name="content" required maxlength="40000"></textarea></label>${field("Liberar unidade a partir de (opcional)", "availableFrom", "datetime-local")}<button class="btn" type="submit" ${!manageable.length ? "disabled" : ""}>Salvar atividade</button></form></section></section><aside class="card" id="course-editor">${courseForm()}</aside></div><section class="card content-block"><form id="assessment-form" class="form"><h2>Nova avaliação</h2><div class="form-row"><label class="field">Disciplina<select name="courseId" required>${options}</select></label>${field("Título da avaliação", "title", "text", "", 'required maxlength="160"')}${field("Duração (minutos)", "timeLimitMinutes", "number", 30, 'min="1" max="180" required')}${drawField()}${attemptsField()}</div><label class="check"><input name="shuffleOptions" type="checkbox">Embaralhar alternativas</label><p class="muted">Cada questão tem de 2 a 6 alternativas e uma correta. A correção acontece no servidor e a explicação só aparece ao aluno depois do envio. Para editar ou arquivar questões depois, use o Banco de questões na tela da disciplina.</p><div id="question-editors" class="stack">${questionEditor(0)}</div><div class="actions">${button("Adicionar questão", "add-question", "", true)}<button class="btn" type="submit" ${!manageable.length ? "disabled" : ""}>Publicar avaliação</button></div></form></section>`;
}
export let managedLessons = [];
export async function manageActivities(id) {
  managedLessons = await api(`/courses/${id}/lessons`);
  const modules = Map.groupBy(managedLessons, (l) => l.moduleId);
  return `${head("Gerenciar disciplina", "Atividades por unidade", "Alterações são persistidas. Excluir arquiva a atividade e mantém seu histórico.")}<div class="stack">${[...modules.values()].map((ls) => `<section class="card"><form class="module-form form" data-id="${ls[0].moduleId}"><h2>Unidade ${ls[0].modulePosition}</h2><div class="form-row">${field("Título da unidade", "title", "text", ls[0].moduleTitle, 'required maxlength="160"')}${field("Posição da unidade", "position", "number", ls[0].modulePosition, 'required min="1" max="10000"')}${field("Liberação da unidade (opcional)", "availableFrom", "datetime-local", ls[0].availableFrom ? localDateTime(ls[0].availableFrom) : "")}</div><button class="btn secondary" type="submit">Salvar unidade</button></form><div class="stack content-block">${ls.map((l) => `<form class="edit-lesson-form form" data-id="${l.id}"><div class="form-row">${field("Nome da atividade", "title", "text", l.title, 'required maxlength="160"')}${field("Posição", "position", "number", l.position, 'required min="1" max="10000"')}</div>${contentFormatField("Formato do conteúdo", l.contentFormat)}<label class="field">Conteúdo<textarea name="content" required maxlength="40000">\n${escape(l.content)}</textarea></label><div class="actions"><button class="btn" type="submit">Salvar atividade</button>${button("Excluir atividade", "archive-lesson", l.id, true)}</div></form>`).join("")}</div><form class="add-module-lesson form content-block" data-course="${id}" data-module="${ls[0].moduleId}" data-module-title="${escape(ls[0].moduleTitle)}"><h3>Adicionar atividade à unidade</h3>${field("Nome da nova atividade", "title", "text", "", 'required maxlength="160"')}${contentFormatField("Formato do conteúdo")}<label class="field">Conteúdo<textarea name="content" required maxlength="40000"></textarea></label><input type="hidden" name="position" value="${Math.max(...ls.map((l) => l.position)) + 1}"><button class="btn secondary" type="submit">Adicionar atividade</button></form></section>`).join("") || '<p class="card">Adicione a primeira atividade na Gestão de conteúdo.</p>'}</div>`;
}
export function localDateTime(value) {
  const date = new Date(value);
  return new Date(date.getTime() - date.getTimezoneOffset() * 60000)
    .toISOString()
    .slice(0, 16);
}
export async function academicUsers(page, role) {
  const rows = await api(`/academic/users?page=${page}`);
  return `${head("Acompanhamento acadêmico", role === "Teacher"
      ? "Lista de alunos"
      : role === "Admin"
        ? "Usuários do sistema"
        : "Professores e alunos", "Consulte o desempenho e registre ajustes com justificativa.")}<div class="card table-wrap"><table><caption>Usuários permitidos pelo seu perfil</caption><thead><tr><th>Matrícula</th><th>Nome</th><th>Perfil</th><th>Ações</th></tr></thead><tbody>${rows.map((u) => `<tr><td>${escape(u.registrationNumber)}</td><td>${escape(u.name)}</td><td><span class="badge">${roles[u.role]}</span></td><td>${u.role === "Student" ? `<a class="btn secondary" href="#aluno/${u.id}">Ver / Notas</a>` : u.role === "Teacher" && role !== "Teacher" ? `<a class="btn secondary" href="#professor/${u.id}">Atribuir disciplinas</a>` : "—"}</td></tr>`).join("")}</tbody></table>${pager(page, rows.length, "academic")}</div>`;
}
export async function studentRecord(id) {
  const rows = await api(`/academic/users/${id}/performance`);
  const canCancel = ["Admin", "Coordinator"].includes(getSession()?.user.role);
  return `${head("Acompanhamento individual", "Notas e frequência", "Uma nova anotação não altera a tentativa original nem apaga lançamentos anteriores.")}<div class="stack">${rows.map((r) => `<article class="card"><h2>${escape(r.courseTitle)}</h2><p>Progresso: ${percent(r.progress)} · ${escape(r.completedLessons)}/${escape(r.totalLessons)} atividades · Ciclo ${escape(r.learningCycle)}</p><p>${r.cancelledAt ? `<span class="badge">Cancelada</span> em ${escape(new Date(r.cancelledAt).toLocaleString("pt-BR"))}. Histórico preservado.` : '<span class="badge">Matrícula ativa</span>'}</p>${canCancel && !r.cancelledAt ? `<div class="actions"><button type="button" class="btn secondary" data-action="cancel-enrollment" data-id="${escape(r.courseId)}" data-user="${escape(id)}">Cancelar matrícula</button></div>` : ""}<form class="grade-form form" data-user="${escape(id)}" data-course="${escape(r.courseId)}"><div class="form-row">${field("Nota (0 a 10)", "grade", "number", r.grade ?? "", 'required min="0" max="10" step="0.1"')}${field("Frequência (0 a 100%, opcional)", "attendance", "number", r.attendance ?? "", 'min="0" max="100" step="0.1"')}</div><label class="field">Justificativa<textarea name="reason" required minlength="5" maxlength="500"></textarea></label><button type="submit" class="btn">Salvar notas e frequência</button></form></article>`).join("") || '<p class="card">Nenhum histórico acadêmico disponível.</p>'}</div>`;
}
export async function teacherAssignments(id, page = 1) {
  // A atribuição é feita por página do catálogo, preservando IDs de outras páginas.
  const [courses, assigned] = await Promise.all([
    api(`/courses?page=${page}`),
    api(`/teachers/${id}/courses`),
  ]);
  return `${head("Coordenação", "Atribuir disciplinas", "O professor só pode administrar as disciplinas atribuídas ou criadas por ele.")}<form class="card form" id="assignment-form" data-id="${id}" data-existing="${escape(JSON.stringify(assigned.filter((course) => !courses.some((c) => c.id === course))))}">${courses.map((c) => `<label class="check"><input type="checkbox" name="courses" value="${c.id}" ${assigned.includes(c.id) ? "checked" : ""}>${escape(c.title)}</label>`).join("")}<p class="muted">Salve as alterações antes de mudar de página.</p><button class="btn" type="submit">Salvar atribuições</button></form>${pager(page, courses.length, "assignments")}`;
}
