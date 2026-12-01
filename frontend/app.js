import {
  api,
  authenticate,
  account,
  restore,
  logout,
  getSession,
  deleteAccount,
  refreshUser,
} from "./api.js?v=1.5";
import {
  escape,
  roles,
  field,
  button,
  head,
  pager,
  profileFields,
  profilePayload,
  applyMask,
  courseForm,
  administration,
  addQuestion,
  manageActivities,
  managedLessons,
  academicUsers,
  studentRecord,
  teacherAssignments,
  questionFields,
  readQuestion,
  drawField,
  attemptsField,
  courseBadge,
  courseColors,
  glyph,
  percent,
} from "./academic.js?v=1.5";
import {
  forumPage,
  topicPage,
  riskPage,
  editForm,
  reasonForm,
} from "./forum.js";
import { renderRichText } from "./rich-text.js";
import { cohortsPage, cohortPage, cohortAction, submitCohort } from "./cohorts.js";
import { diaryPage, meetingPage, diaryAction, submitDiary } from "./diary.js";
import { dependentsPage, dependentAction, submitDependent, leaveDependents } from "./dependents.js";
import {
  attachmentsSection,
  mountAttachments,
  resetAttachments,
  attachmentAction,
  submitAttachment,
} from "./attachments.js";
import {
  initSearch,
  openSearch,
  bellButton,
  refreshUnread,
  openNotifications,
  markNotifications,
  preferencesSection,
  savePreference,
} from "./global-ui.js";

// Esqueleto de carregamento: o formato da página aparece antes dos dados (limiar de Doherty).
const skeleton = `<div class="skeleton" role="status" aria-label="Carregando conteúdo"><span class="sk sk-eyebrow"></span><span class="sk sk-title"></span><span class="sk sk-line"></span><div class="sk-grid"><span class="sk sk-card"></span><span class="sk sk-card"></span><span class="sk sk-card"></span></div></div>`;
const root = document.querySelector("#app");
const UUID_PATTERN =
  /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
const TOKEN_PATTERN = /^[A-Za-z0-9_-]{20,128}$/;
const user = () => getSession()?.user;
const staff = () => user() && user().role !== "Student";
const coordinator = () => ["Admin", "Coordinator"].includes(user()?.role);
// Níveis do protótipo original (25%, 50% e 100% de progresso), em texto.
const medal = (progress) =>
  progress >= 100
    ? "Concluído"
    : progress >= 50
      ? "Avançado"
      : progress >= 25
        ? "Aprendiz"
        : "Iniciante";
const date = (value) => new Date(value).toLocaleDateString("pt-BR");
// Barra do topo: só o símbolo (logo-mark). Telas de acesso e certificado: logo horizontal; telas estreitas: vertical.
const brand = `<a class="brand" href="#inicio" aria-label="EducaTech — página inicial"><img src="/assets/logo-mark.png" alt="EducaTech" width="46" height="40"></a>`;
// Cada tema tem seu arquivo (o escuro com o nome em cor clara); o CSS mostra um só e o outro não é baixado (lazy).
const fullLogo = ["", "-dark"]
  .map(
    (theme) =>
      `<picture class="${theme ? "only-dark" : "only-light"}"><source media="(max-width: 640px)" srcset="/assets/logo-vertical${theme}.png"><img src="/assets/logo-horizontal${theme}.png" alt="EducaTech" width="360" height="97" loading="lazy"></picture>`,
  )
  .join("");
// Botão de olho dentro do campo de senha: mostra/oculta a senha (e a confirmação, se houver).
const passwordToggle = `<button type="button" class="password-toggle" data-action="show-password" aria-label="Mostrar senha" aria-pressed="false">${glyph("eye")}</button>`;
let generation = 0,
  authMode = "login",
  coursePage = 1,
  reportPage = 1,
  userPage = 1,
  academicPage = 1,
  assignmentPage = 1,
  forumListPage = 1,
  riskListPage = 1;
let courseData = [],
  reportRows = [],
  lessonDetail = null,
  authNotice = "",
  quiz = null,
  quizTimer = null,
  toastTimer;
let calendarMonth = new Date(
  new Date().getFullYear(),
  new Date().getMonth(),
  1,
);
let confirmResolve = null;
// Token de nova senha só em memória: chega pela URL e é descartado depois do uso.
let resetToken = null;
// Uma confirmação por token, mesmo que a tela seja desenhada de novo (o token é de uso único).
const confirmations = new Map();
function toast(message) {
  document.querySelector("#toast").textContent = message;
  clearTimeout(toastTimer);
  toastTimer = setTimeout(
    () => (document.querySelector("#toast").textContent = ""),
    6500,
  );
}
function navigate(path) {
  if (location.hash === `#${path}`) render();
  else location.hash = path;
}
function confirmAction(title, message, label = "Confirmar") {
  const dialog = document.querySelector("#confirmation");
  dialog.innerHTML = `<form method="dialog" class="form"><h2>${escape(title)}</h2><p>${escape(message)}</p><div class="actions"><button class="btn secondary" value="cancel">Cancelar</button><button class="btn" value="confirm">${escape(label)}</button></div></form>`;
  dialog.returnValue = "cancel";
  dialog.showModal();
  return new Promise((resolve) => {
    confirmResolve = resolve;
  });
}
function closeDrawer() {
  document.querySelector("#drawer")?.close();
}
function progress(e) {
  return `<div class="progress-label"><span>${e.completedLessons}/${e.totalLessons} atividades</span><strong>${percent(e.progress)}</strong></div><progress max="100" value="${e.progress}" aria-label="Progresso em ${escape(e.courseTitle)}"></progress>`;
}
function clock() {
  document
    .querySelectorAll("[data-clock]")
    .forEach(
      (el) =>
        (el.textContent = `São ${new Date().toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" })}`),
    );
}
// Navegação principal na barra do topo. O menu lateral só aparece em telas estreitas.
function navigation() {
  const current = user();
  const student = current?.role === "Student";
  const primary = [
    ["inicio", "Início"],
    ["cursos", "Disciplinas"],
    ...(student ? [["desempenho", "Meu desempenho"]] : []),
    ...(current
      ? [
          ["calendario", "Calendário"],
          ["avisos", "Avisos"],
        ]
      : []),
    ...(student ? [["certificados", "Certificados"]] : []),
  ];
  const management = staff()
    ? [
        ["admin", "Gestão de conteúdo"],
        ["academico", "Alunos e notas"],
        ["relatorios", "Relatórios"],
        ...(current.role === "Admin" ? [["usuarios", "Usuários"]] : []),
      ]
    : [];
  const institutional = [
    ["ajuda", "Ajuda"],
    ["privacidade", "Política de privacidade"],
    ["quem-somos", "Quem somos"],
    ["acessibilidade", "Acessibilidade e convivência"],
  ];
  return { primary, management, institutional };
}
function shell(path) {
  const current = user();
  const { primary, management, institutional } = navigation();
  const list = (items) =>
    items
      .map(
        ([href, label]) =>
          `<li><a href="#${href}" ${path === href ? 'aria-current="page"' : ""}>${label}</a></li>`,
      )
      .join("");
  const managing = management.some(([href]) => href === path);
  root.innerHTML = `<header class="global-nav"><div class="nav-start">${brand}<div class="history-arrows"><button class="round-btn" data-action="back" aria-label="Voltar página">${glyph("chevron-left")}</button><button class="round-btn" data-action="forward" aria-label="Avançar página">${glyph("chevron-right")}</button></div></div><nav class="top-nav" aria-label="Navegação principal"><ul>${list(primary)}${management.length ? `<li class="nav-group"><details><summary class="${managing ? "current" : ""}">Gestão${glyph("chevron-right", "nav-group-chevron")}</summary><ul>${list(management)}</ul></details></li>` : ""}</ul></nav><div class="nav-user">${
    current
      ? `<button type="button" class="round-btn" data-action="open-search" aria-label="Buscar (Ctrl+K)" aria-keyshortcuts="Control+K">${glyph("search")}</button>${bellButton()}<a class="user-chip" href="#perfil" aria-label="${escape(current.name)}, ${roles[current.role]}: perfil e configurações"><span class="avatar" aria-hidden="true">${escape(
          current.name
            .split(" ")
            .map((n) => n[0])
            .slice(0, 2)
            .join(""),
        )}</span><span><strong>${escape(current.name)}</strong><small>${roles[current.role]}</small></span>${glyph("chevron-right", "user-chip-chevron")}</a>`
      : '<a class="btn" href="#login">Entrar na plataforma</a>'
  }<button type="button" class="round-btn menu-toggle" data-action="menu" aria-label="Abrir menu" aria-haspopup="dialog">${glyph("menu")}</button></div></header><main class="workspace" id="main-content" tabindex="-1">${skeleton}</main><footer class="site-footer"><span>EducaTech · Sistema de Avaliação e Aprendizado Integrado</span><nav aria-label="Links institucionais"><ul>${list(institutional)}</ul></nav></footer>`;
  const drawer = document.querySelector("#drawer");
  drawer.innerHTML = `<div class="drawer-head"><img src="/assets/logo-mark.png" alt="EducaTech" width="46" height="40"><button class="round-btn" data-action="close-menu" aria-label="Fechar menu">${glyph("x")}</button></div><nav aria-label="Menu"><h2>Navegação</h2><ul>${list([...primary, ...(current ? [["perfil", "Perfil e configurações"]] : [])])}</ul>${management.length ? `<h2>Gestão</h2><ul>${list(management)}</ul>` : ""}<h2>Institucional</h2><ul>${list(institutional)}</ul>${current ? "" : '<a class="btn" href="#login">Entrar</a>'}</nav>`;
  if (current) refreshUnread(current.id);
  return document.querySelector("#main-content");
}
// Moldura comum das telas de acesso (login, recuperação, confirmação de e-mail e nova senha).
function accountScreen(title, content) {
  root.innerHTML = `<main class="auth-wrap" id="main-content" tabindex="-1"><div class="auth-logo"><a class="auth-brand" href="#inicio" aria-label="EducaTech — página inicial">${fullLogo}</a><p>Sistema de Avaliação e Aprendizado Integrado</p></div><section class="auth-card">${content}</section><p class="auth-copyright">© ${new Date().getFullYear()} EducaTech</p></main>`;
  document.title = `EducaTech | ${title}`;
}
const passwordHint =
  "Use de 15 a 128 caracteres. Uma frase fácil de lembrar funciona bem; não é preciso misturar símbolos.";
function authScreen() {
  const register = authMode === "register";
  accountScreen(
    register ? "Criar conta" : "Entrar",
    `<h1>${register ? "Faça parte da EducaTech" : "Bem-vindo de volta!"}</h1><p class="muted">${register ? "Sua jornada de conhecimento começa aqui." : "Entre na sua conta para continuar aprendendo."}</p><div class="tabs" role="tablist" aria-label="Acesso"><button role="tab" data-action="login-mode" aria-selected="${!register}">Entrar</button><button role="tab" data-action="register-mode" aria-selected="${register}">Criar conta</button></div>${authNotice ? `<p class="notice" role="status">${escape(authNotice)}</p>` : ""}<form class="form" id="auth-form">${register ? field("Nome completo", "name", "text", "", 'required maxlength="120" autocomplete="name"') : ""}${field("E-mail", "email", "email", "", 'required maxlength="254" autocomplete="username"' + (register ? ' aria-describedby="email-hint"' : ""))}${register ? '<small id="email-hint">Enviaremos um link para confirmar o e-mail: alunos já podem estudar e confirmam para emitir certificados. Se tiver um e-mail da instituição, use-o: o perfil é definido pelo domínio.</small>' : ""}<div class="password-group">${field("Senha", "password", "password", "", 'required maxlength="128" ' + (register ? 'minlength="15" autocomplete="new-password" aria-describedby="password-hint"' : 'autocomplete="current-password"'))}${passwordToggle}</div>${register ? `<small id="password-hint">${passwordHint}</small>${field("Confirmar senha", "confirmPassword", "password", "", 'required minlength="15" maxlength="128" autocomplete="new-password"')}<details><summary>Dados pessoais adicionais (opcionais)</summary><div class="content-block">${profileFields()}</div></details>` : '<a href="#recuperar">Esqueci minha senha</a>'}<p id="auth-error" class="notice error" role="alert" data-form-error hidden></p>${register ? "" : `<div id="auth-resend" class="resend-box" hidden>${button("Reenviar link de confirmação", "resend-confirmation", "", true)}<p id="auth-resend-status" role="status"></p></div>`}<button class="btn full" type="submit">${register ? "Criar minha conta" : "Entrar na minha conta"}</button></form><p class="auth-back"><a href="#cursos">Explorar disciplinas sem entrar</a></p>`,
  );
}
const resendMessage =
  "Se houver uma conta aguardando confirmação com este e-mail, enviamos um novo link.";
// Formulário de reenvio do link de confirmação (usado quando o link falha).
const resendForm = () =>
  `<form class="form content-block" id="resend-form"><h2>Receber um novo link</h2>${field("E-mail", "email", "email", "", 'required maxlength="254" autocomplete="email"')}<p id="resend-status" role="status"></p><p class="notice error" role="alert" data-form-error hidden></p><button class="btn full" type="submit">Reenviar link de confirmação</button></form>`;
// "Esqueci minha senha": a resposta é sempre a mesma, para não revelar quais e-mails existem.
function recoverScreen() {
  accountScreen(
    "Recuperar acesso",
    `<h1>Recuperar acesso</h1><p class="muted">Informe o e-mail da sua conta. Enviaremos um link para criar uma nova senha.</p><form class="form" id="recover-form">${field("E-mail", "email", "email", "", 'required maxlength="254" autocomplete="email"')}<p id="recover-status" class="notice" role="status" hidden></p><p class="notice error" role="alert" data-form-error hidden></p><button class="btn full" type="submit">Enviar link</button></form><p class="auth-back"><a href="#login">Voltar ao login</a> · Nunca compartilhe sua senha.</p>`,
  );
}
// Abre o link do e-mail de confirmação: confirma ao abrir e tira o token da barra de endereço.
async function confirmEmailScreen(token, run) {
  accountScreen(
    "Confirmação de e-mail",
    '<h1>Confirmação de e-mail</h1><p class="notice" role="status">Confirmando seu e-mail…</p>',
  );
  if (token && !confirmations.has(token))
    confirmations.set(
      token,
      account("confirm-email", { token }).then(
        () => null,
        (error) => error.message,
      ),
    );
  const failure = token
    ? await confirmations.get(token)
    : "Link de confirmação inválido.";
  if (run !== generation) return;
  // Com sessão aberta (aluno que já entrou), relê o usuário para o lembrete de confirmação sumir.
  const signedIn = !failure && user() ? await refreshUser().then(() => true, () => false) : false;
  if (run !== generation) return;
  history.replaceState(null, "", signedIn ? "#inicio" : "#login");
  accountScreen(
    "Confirmação de e-mail",
    failure
      ? `<h1>Confirmação de e-mail</h1><p class="notice error" role="alert">${escape(failure)}</p><p class="muted">O link vale por 24 horas e só pode ser usado uma vez. Peça um novo link abaixo.</p>${resendForm()}<p class="auth-back">${button("Ir para o login", "go-login", "", true)}</p>`
      : signedIn
        ? `<h1>Confirmação de e-mail</h1><p class="notice" role="status">E-mail confirmado! Agora você já pode emitir certificados.</p>${button("Continuar estudando", "go-home")}`
        : `<h1>Confirmação de e-mail</h1><p class="notice" role="status">E-mail confirmado! Agora você já pode entrar.</p>${button("Ir para o login", "go-login")}`,
  );
}
// Lembrete para aluno que ainda não confirmou o e-mail: a confirmação só é exigida para emitir certificados.
function emailConfirmationCard(u, title) {
  if (u?.role !== "Student" || u.emailConfirmed !== false) return "";
  return `<section class="card content-block" aria-labelledby="email-confirmation-title"><h2 id="email-confirmation-title">${escape(title)}</h2><p class="muted">Você já pode estudar normalmente. A confirmação do e-mail só é necessária para emitir certificados: abra o link que enviamos para <strong>${escape(u.email)}</strong>. Os certificados já conquistados são emitidos assim que você confirmar.</p>${button("Reenviar link de confirmação", "resend-own-confirmation", "", true)}</section>`;
}
function newPasswordScreen(token) {
  // O token sai da barra de endereço (e do histórico) assim que a tela abre; fica só em memória.
  if (token) {
    resetToken = token;
    history.replaceState(null, "", "#nova-senha");
  }
  accountScreen(
    "Criar nova senha",
    resetToken
      ? `<h1>Criar nova senha</h1><p class="muted">Escolha uma nova senha para a sua conta. As sessões abertas em outros dispositivos serão encerradas.</p><form class="form" id="new-password-form"><div class="password-group">${field("Nova senha", "password", "password", "", 'required minlength="15" maxlength="128" autocomplete="new-password" aria-describedby="password-hint"')}${passwordToggle}</div><small id="password-hint">${passwordHint}</small>${field("Confirmar nova senha", "confirmPassword", "password", "", 'required minlength="15" maxlength="128" autocomplete="new-password"')}<p class="notice error" role="alert" data-form-error hidden></p><button class="btn full" type="submit">Salvar nova senha</button></form>`
      : '<h1>Criar nova senha</h1><p class="notice error" role="alert">Link inválido. Peça um novo link para criar a senha.</p><a class="btn full" href="#recuperar">Pedir novo link</a>',
  );
}
async function home() {
  const [courses, enrollments, performance, certificates] = await Promise.all([
    api("/courses"),
    user() ? api("/me/enrollments") : [],
    user() ? api("/me/performance") : [],
    user() ? api("/me/certificates") : [],
  ]);
  const hour = new Date().getHours();
  const greeting =
    hour >= 5 && hour < 12 ? "Bom dia" : hour >= 12 && hour < 18 ? "Boa tarde" : "Boa noite";
  const active = enrollments.find((e) => e.progress < 100) || enrollments[0];
  const suggested =
    courses.find((c) => !enrollments.some((e) => e.courseId === c.id)) ||
    courses[0];
  const average = performance.length
    ? Math.round(
        performance.reduce((sum, p) => sum + p.progress, 0) /
          performance.length,
      )
    : 0;
  // Lei do gradiente de meta: quem já começou vê primeiro o que falta; quem não começou, uma sugestão.
  const performanceBox = !user()
    ? `<p class="locked-area">${glyph("lock")} Entre para visualizar seu desempenho.</p><a class="btn full" href="#login">Entre ou registre-se</a>`
    : `${performance.length ? `<p class="metric"><strong>${average}%</strong><span>progresso médio</span></p><ul class="metric-list">${performance.map((p) => `<li><span>${escape(p.courseTitle)}</span><span class="metric-value">${percent(p.progress)}${p.grade === null ? "" : ` · nota ${p.grade}`}</span></li>`).join("")}</ul>` : '<p class="muted">Matricule-se em uma disciplina para acompanhar seu progresso.</p>'}<a class="btn secondary full" href="#desempenho">Ver relatório detalhado</a>`;
  const focus = active
    ? `<article class="card focus-card"><p class="kicker">${glyph("play")} Continue de onde parou</p><h2>${escape(active.courseTitle)}</h2>${progress(active)}<div class="actions"><a class="btn" href="#curso/${active.courseId}">Continuar estudando</a></div></article>`
    : `<article class="card focus-card"><p class="kicker">${glyph("graduation-cap")} Sugestão para você</p><h2>Que tal começar por ${escape(suggested?.title || "uma nova disciplina")}?</h2><p class="muted">Matricule-se e acompanhe cada atividade concluída.</p><div class="actions"><a class="btn" href="#cursos">Ver disciplinas</a></div></article>`;
  const rows = (enrollments.length ? enrollments : courses.slice(0, 5).map((c) => ({ courseId: c.id, courseTitle: c.title, progress: null })))
    .map(
      (e) =>
        `<li><a class="course-row" href="#curso/${e.courseId}">${courseBadge(courses.find((c) => c.id === e.courseId), "small")}<span class="course-row-title">${escape(e.courseTitle)}</span>${e.progress === null ? '<span class="muted">Conhecer</span>' : `<span class="course-row-meter"><progress max="100" value="${e.progress}" aria-label="Progresso em ${escape(e.courseTitle)}"></progress><span>${percent(e.progress)}</span></span>`}${glyph("chevron-right")}</a></li>`,
    )
    .join("");
  return `<header class="home-hero"><p class="home-clock" data-clock></p><h1>${greeting}, ${escape(user()?.name.split(" ")[0] || "visitante")}!</h1><p class="lede">${user() ? "Bem-vindo(a) de volta à sua jornada de aprendizagem." : "Explore nossas disciplinas ou faça login para acompanhar seu progresso."}</p></header><div class="dashboard"><section class="stack">${focus}<section class="card"><div class="section-heading"><h2>${enrollments.length ? "Suas disciplinas" : "Disciplinas disponíveis"}</h2><a href="#cursos">Ver todas</a></div><ul class="course-rows">${rows || '<li class="muted">Nenhuma disciplina publicada ainda.</li>'}</ul></section></section><aside class="stack"><section class="card performance-card"><h2>${glyph("chart-column")} Meu desempenho</h2>${performanceBox}</section><section class="card"><h2>${glyph("award")} Certificados</h2><p class="muted">${certificates.length ? `Você tem ${certificates.length === 1 ? "1 certificado" : `${certificates.length} certificados`}.` : "Conclua as atividades e avaliações de uma disciplina para receber o certificado."}</p><a class="text-link" href="#certificados">Ver certificados</a></section><section class="card"><h2>${glyph("messages-square")} Comunidade</h2><p class="muted">Tire dúvidas no fórum de cada disciplina, com a turma e a equipe.</p><a class="text-link" href="#comunidade">Como participar</a></section></aside></div>`;
}
async function catalog() {
  courseData = await api(`/courses?page=${coursePage}`);
  const enrollments = user() ? await api("/me/enrollments") : [];
  const card = (c) => {
    const e = enrollments.find((item) => item.courseId === c.id);
    const meta = [
      `${c.lessonCount} ${c.lessonCount === 1 ? "atividade" : "atividades"}`,
      `${c.workloadHours} h`,
      ...(c.published ? [] : ["Rascunho"]),
    ].join(" · ");
    return `<article class="card course-card">
      <div class="course-cover course-${c.color in courseColors ? c.color : "violet"}">${courseBadge(c, "on-cover")}</div>
      <div class="course-card-body">
        <h2>${escape(c.title)}</h2>
        <p class="course-meta">${meta}</p>
        <p class="muted course-description">${escape(c.description)}</p>
        ${e ? progress(e) : ""}
        <div class="course-foot"><span class="muted">${e ? `Nível ${medal(e.progress).toLowerCase()}` : "Ainda não iniciada"}</span>${button(user()?.role === "Student" ? "Acessar disciplina" : "Ver conteúdo", "open-course", c.id)}</div>
      </div>
    </article>`;
  };
  return `${head("Sua jornada acadêmica", "Disciplinas", "Explore as disciplinas e acompanhe seu progresso em cada uma.", user()?.role === "Student" ? '<a class="btn secondary" href="#desempenho">Meu histórico</a>' : "")}<div class="grid course-grid">${courseData.map(card).join("") || '<p class="card">Nenhuma disciplina disponível.</p>'}</div>${pager(coursePage, courseData.length, "courses")}${user() ? "" : '<aside class="card guest-notice" aria-label="Aviso para visitantes"><h2>Você está navegando como convidado</h2><p>Faça login ou cadastre-se para acessar as disciplinas e acompanhar seu progresso.</p><a class="btn" href="#login">Entrar na plataforma</a></aside>'}`;
}
async function detail(id) {
  const uid = user().id;
  const student = user().role === "Student";
  const [enrollments, courses] = await Promise.all([
    api("/me/enrollments"),
    api("/courses"),
  ]);
  if (user()?.id !== uid) return "";
  const enrollment = enrollments.find((e) => e.courseId === id && !e.cancelledAt);
  const course = courses.find((c) => c.id === id);
  if (student && !enrollment) {
    const rows = await api("/me/performance");
    if (user()?.id !== uid) return "";
    const previous = rows.find((r) => r.courseId === id);
    return `${head("Disciplina", previous?.courseTitle || course?.title || "Disciplina", "É necessário ter uma matrícula ativa para acessar conteúdo, avaliações, turmas e fórum.")}<section class="card"><h2>${previous?.cancelledAt ? "Matrícula cancelada" : "Matricule-se para estudar"}</h2>${previous?.cancelledAt ? `<p>Cancelada em ${escape(new Date(previous.cancelledAt).toLocaleString("pt-BR"))}. Seu histórico, progresso, notas, tentativas e certificados estão preservados.</p><p>A rematrícula retoma o mesmo ciclo e limite de tentativas, sem readmissão automática em turmas.</p>` : "<p>A matrícula dá acesso às atividades da disciplina.</p>"}<div class="actions">${button(previous?.cancelledAt ? "Rematricular-me" : "Matricular-me", "open-course", id)}<a class="btn secondary" href="#desempenho">Meu histórico</a><a class="btn secondary" href="#cursos">Voltar às disciplinas</a></div></section>`;
  }
  const [lessons, assessments] = await Promise.all([
    api(`/courses/${id}/lessons`),
    api(`/courses/${id}/assessments`),
  ]);
  const modules = Map.groupBy(lessons, (l) => l.moduleId);
  const next = lessons.find((l) => !l.completed && l.available);
  // Trilha da disciplina: cada atividade é um ponto ligado ao próximo (concluída, atual, disponível ou bloqueada).
  const step = (l) => {
    const state = l.completed ? "done" : l.id === next?.id ? "current" : !l.available ? "locked" : "";
    const status = l.completed
      ? "Concluída"
      : l.id === next?.id
        ? "Próxima atividade"
        : l.available
          ? "Disponível"
          : l.availableFrom && new Date(l.availableFrom) > new Date()
            ? `Disponível em ${new Date(l.availableFrom).toLocaleString("pt-BR")}`
            : "Conclua a atividade anterior para desbloquear.";
    const inner = `<span class="trail-node" aria-hidden="true">${l.completed ? glyph("check") : l.available ? "" : glyph("lock")}</span><span class="trail-text"><span class="trail-title">${escape(l.title)}</span><span class="trail-status">${status}</span></span>`;
    return `<li class="activity-row ${state}">${l.available ? `<a class="activity-button" href="#atividade/${l.id}">${inner}${glyph("chevron-right", "trail-chevron")}</a>` : `<div class="activity-button" aria-disabled="true">${inner}</div>`}</li>`;
  };
  const unit = (ls) => {
    const done = ls.filter((l) => l.completed).length;
    return `<section class="card unit-block" aria-labelledby="unit-${ls[0].moduleId}"><header class="unit-head"><div><h2 id="unit-${ls[0].moduleId}">Unidade ${ls[0].modulePosition}</h2><p>${escape(ls[0].moduleTitle)}</p></div><span class="pill">${done} de ${ls.length}</span></header><ol class="activity-list trail">${ls.map(step).join("")}</ol></section>`;
  };
  const actions = `${student && enrollment ? button(next ? `Continuar: ${escape(next.title)}` : "Continuar de onde parei", "continue-course", next?.id || "") + button(`${glyph("rotate-ccw")} Reiniciar disciplina`, "restart-course", id, true) + button("Cancelar matrícula", "cancel-enrollment", id, true) + '<a class="btn secondary" href="#desempenho">Meu histórico</a>' : course?.canManage ? `<a class="btn" href="#gerenciar/${id}">Gerenciar atividades</a>` : ""}${enrollment || course?.canManage ? `<a class="btn secondary" href="#forum/${id}">${glyph("messages-square")} Fórum da disciplina</a>` : ""}${enrollment || course?.canManage ? `<a class="btn secondary" href="#turmas/${id}">Turmas</a>` : ""}${course?.canManage ? `<a class="btn secondary" href="#risco/${id}">${glyph("triangle-alert")} Alunos em risco</a>` : ""}`;
  const header = `<header class="page-head course-head"><div class="course-head-title">${courseBadge(course, "large")}<div><p class="eyebrow">Disciplina</p><h1>${escape(course?.title || "Atividades da disciplina")}</h1><p class="muted">Siga a trilha: cada atividade concluída libera a próxima.</p></div></div><div class="actions">${actions}</div></header>`;
  return `${header}<div class="split course-layout"><section class="stack">${[...modules.values()].map(unit).join("") || '<p class="card">Nenhuma atividade cadastrada.</p>'}</section><aside class="stack">${enrollment ? `<section class="card"><h2>Seu progresso</h2><p class="metric"><strong>${percent(enrollment.progress)}</strong><span>${enrollment.completedLessons} de ${enrollment.totalLessons} atividades</span></p><progress max="100" value="${enrollment.progress}" aria-label="Progresso em ${escape(enrollment.courseTitle)}"></progress><p class="muted">Ciclo de estudo ${enrollment.learningCycle} · nível ${medal(enrollment.progress).toLowerCase()}</p></section>` : ""}<section class="card"><h2>${glyph("clipboard-list")} Avaliações</h2>${assessments.map((a) => `<div class="content-block"><h3>${escape(a.title)}</h3><p class="muted">${a.questions} questões, correção automática</p><div class="actions">${a.available ? `<a class="btn small" href="#avaliacao/${a.id}">Abrir avaliação</a>` : `<button class="btn secondary" disabled>${glyph("lock")} Conclua as atividades anteriores</button>`}${course?.canManage ? `<a class="btn small secondary" href="#banco/${a.id}">Banco de questões<span class="sr-only"> — ${escape(a.title)}</span></a>` : ""}</div></div>`).join("") || '<p class="muted">Nenhuma avaliação cadastrada.</p>'}</section></aside></div>`;
}
// Tela própria da atividade: conteúdo completo, anterior e próxima, e conclusão pelo aluno.
async function lessonPage(id, run) {
  const uid = user().id;
  const student = user().role === "Student";
  const [l, enrollments] = await Promise.all([
    api(`/lessons/${id}`),
    student ? api("/me/enrollments") : [],
  ]);
  if (run !== generation || user()?.id !== uid) return "";
  lessonDetail = l;
  const status = l.completed
    ? "Concluída"
    : l.available
      ? "Disponível"
      : "Bloqueada";
  const locked =
    l.availableFrom && new Date(l.availableFrom) > new Date()
      ? `Esta atividade será liberada em ${new Date(l.availableFrom).toLocaleString("pt-BR")}.`
      : "Conclua a atividade anterior para liberar esta.";
  // Modo foco: uma ação principal por vez. Concluir e seguir é o caminho padrão; marcar e ficar continua disponível.
  const actions = !student
    ? `<a class="btn secondary" href="#gerenciar/${l.courseId}">Gerenciar atividades</a>`
    : l.completed
      ? l.canUndo
        ? button("Desfazer conclusão", "undo-complete", l.id, true)
        : `<p class="muted">${escape(l.undoBlockedReason || "")}</p>`
      : l.available
        ? `${l.nextId ? button(`Concluir e ir para a próxima ${glyph("arrow-right")}`, "complete-next", l.id) : ""}${button(l.nextId ? "Marcar como feita" : `${glyph("check")} Marcar como feita`, "complete", l.id, Boolean(l.nextId))}`
        : "";
  const enrollment = enrollments.find((e) => e.courseId === l.courseId);
  const focusBar = enrollment
    ? `<div class="focus-bar"><span>${escape(l.courseTitle)}</span><progress max="100" value="${enrollment.progress}" aria-label="Progresso em ${escape(l.courseTitle)}"></progress><span>${percent(enrollment.progress)}</span></div>`
    : "";
  return `<nav class="breadcrumb" aria-label="Trilha de navegação"><a href="#inicio">Início</a><span aria-hidden="true">›</span><a href="#cursos">Disciplinas</a><span aria-hidden="true">›</span><a href="#curso/${l.courseId}">${escape(l.courseTitle)}</a><span aria-hidden="true">›</span><span aria-current="page">${escape(l.title)}</span></nav>${focusBar}${head(`Unidade ${l.modulePosition} · ${l.moduleTitle}`, l.title, `Situação: ${status}`)}<article class="card lesson-page">${l.available ? `<div class="lesson-content">${renderRichText(l.content, l.contentFormat, l.contentHtml)}</div>` : `<p class="notice">${escape(locked)}</p>`}${actions ? `<div class="lesson-actions">${actions}</div>` : ""}</article>${l.available ? attachmentsSection(l.id) : ""}<nav class="lesson-pager" aria-label="Navegação entre atividades">${l.previousId ? `<a class="btn secondary" href="#atividade/${l.previousId}" rel="prev">‹ Atividade anterior</a>` : "<span></span>"}${l.nextId ? `<a class="btn secondary" href="#atividade/${l.nextId}" rel="next">Próxima atividade ›</a>` : `<a class="btn secondary" href="#curso/${l.courseId}">Voltar à disciplina ›</a>`}</nav>`;
}
async function assessment(id, run) {
  const uid = user().id;
  const student = user().role === "Student";
  // Aluno abre (ou retoma) a sessão antes: o GET só traz as questões sorteadas para essa sessão.
  // A equipe vê a prévia de todas as questões ativas, sem iniciar sessão.
  const session = student
    ? await api(`/assessments/${id}/sessions`, { method: "POST" })
    : null;
  if (run !== generation || user()?.id !== uid) return "";
  const [data, courses] = await Promise.all([
    api(`/assessments/${id}`),
    api("/courses"),
  ]);
  const course = courses.find((c) => c.id === data.courseId);
  if (run !== generation || user()?.id !== uid) return "";
  quiz = {
    uid,
    run,
    data,
    session,
    index: 0,
    answers: new Map(
      session?.answers.map((a) => [a.questionId, a.optionId]) || [],
    ),
    operationId: session?.id || crypto.randomUUID(),
    saving: Promise.resolve(),
    busy: false,
    checking: null,
    stateBlocked: false,
    offset: session ? new Date(session.serverTime).getTime() - Date.now() : 0,
  };
  // A sessão aberta é a tentativa atual: as já enviadas mais esta. Ao esgotar, o servidor recusa abrir outra.
  const summary = student
    ? `Tentativa ${data.attemptsUsed + 1} de ${data.maxAttempts} · ${data.questions.length} questões · ${data.timeLimitMinutes} minutos · vale a maior nota.`
    : `Prévia de ${data.questions.length} questões ativas · ${data.drawCount ? `${data.drawCount} sorteadas por aluno` : "todas em cada tentativa"} · ${data.timeLimitMinutes} minutos · ${data.maxAttempts} ${data.maxAttempts === 1 ? "tentativa" : "tentativas"} por aluno.`;
  return `<nav class="breadcrumb" aria-label="Trilha de navegação"><a href="#inicio">Início</a><span aria-hidden="true">›</span><a href="#cursos">Disciplinas</a><span aria-hidden="true">›</span><a href="#curso/${data.courseId}">${escape(course?.title || "Disciplina")}</a><span aria-hidden="true">›</span><span aria-current="page">${escape(data.title)}</span></nav>${head("Quiz de fixação", data.title, summary)}<form id="attempt-form" class="quiz-grid"><section class="card" id="quiz-question"></section><aside class="card quiz-sidebar"><h2>Mapa de questões</h2><div id="quiz-map" class="quiz-map"></div><div class="actions">${button("← Anterior", "quiz-prev", "", true)}${button("Próxima →", "quiz-next", "", true)}</div><p>Tempo restante <strong id="quiz-timer" role="timer">—</strong></p><p id="quiz-save-status" aria-live="polite" class="muted">Respostas salvas durante a avaliação.</p><div id="quiz-session-status" aria-live="polite"></div>${session ? '<button class="btn danger full" type="submit">Enviar avaliação</button>' : `<p class="notice">Visualização da equipe. Apenas alunos podem enviar respostas.</p>${course?.canManage ? `<a class="btn secondary full" href="#banco/${data.id}">Banco de questões</a>` : ""}`}</aside></form>`;
}
// Texto da alternativa com a letra exibida ao aluno (a ordem pode ter sido embaralhada).
function optionLabel(question, optionId) {
  const index = question?.options.findIndex((o) => o.id === optionId) ?? -1;
  return index < 0
    ? "Alternativa indisponível"
    : `${String.fromCharCode(65 + index)}) ${question.options[index].text}`;
}
// Correção comentada: só existe na resposta do envio e segue a ordem da sessão.
function reviewList(questions, review) {
  if (!review.length) return "";
  const byId = new Map(questions.map((q) => [q.id, q]));
  return `<section class="card quiz-review" aria-labelledby="review-title"><h2 id="review-title">Correção comentada</h2><ol class="review-list">${review
    .map((r, i) => {
      const q = byId.get(r.questionId);
      return `<li class="review-item ${r.correct ? "correct" : "incorrect"}"><h3>Questão ${i + 1} · <span class="review-status"><span aria-hidden="true">${r.correct ? "✓" : "✗"}</span> ${r.correct ? "Correta" : "Incorreta"}</span></h3><p class="review-prompt">${escape(q?.prompt || "")}</p><dl><dt>Sua resposta</dt><dd>${r.selectedOptionId ? escape(optionLabel(q, r.selectedOptionId)) : "Sem resposta"}</dd><dt>Alternativa correta</dt><dd>${escape(optionLabel(q, r.correctOptionId))}</dd>${r.explanation ? `<dt>Explicação</dt><dd>${escape(r.explanation)}</dd>` : ""}</dl></li>`;
    })
    .join("")}</ol></section>`;
}
// Banco de questões da equipe: configuração do sorteio e versões das questões (com gabarito).
let bank = null;
async function questionBank(id) {
  const [data, courses] = await Promise.all([
    api(`/assessments/${id}/questions`),
    api("/courses"),
  ]);
  bank = data;
  const course = courses.find((c) => c.id === bank.courseId);
  const total = bank.questions.length;
  return `<nav class="breadcrumb" aria-label="Trilha de navegação"><a href="#cursos">Disciplinas</a><span aria-hidden="true">›</span><a href="#curso/${bank.courseId}">${escape(course?.title || "Disciplina")}</a><span aria-hidden="true">›</span><span aria-current="page">Banco de questões</span></nav>${head("Banco de questões", bank.title, `${total} questões ativas · ${bank.drawCount ? `${bank.drawCount} sorteadas por aluno` : "todas em cada tentativa"} · ${bank.timeLimitMinutes} minutos`, `<a class="btn secondary" href="#avaliacao/${bank.assessmentId}">Ver prévia</a>`)}<div class="split"><section class="stack">${
    bank.questions
      .map(
        (q, i) =>
          `<article class="card bank-question" aria-labelledby="bank-q-${q.id}"><header class="bank-question-head"><h2 id="bank-q-${q.id}">Questão ${i + 1}</h2><span class="badge">Versão ${q.version}</span></header><p class="lesson-content">${escape(q.prompt)}</p><ol class="bank-options">${q.options.map((o, j) => `<li class="${o.correct ? "correct" : ""}"><strong>${String.fromCharCode(65 + j)})</strong> ${escape(o.text)}${o.correct ? ' <span class="badge green">Correta</span>' : ""}</li>`).join("")}</ol>${q.explanation ? `<p><strong>Explicação:</strong> ${escape(q.explanation)}</p>` : '<p class="muted">Sem explicação cadastrada.</p>'}${q.imagePath ? '<p class="muted">Esta questão tem imagem; a nova versão mantém a mesma imagem.</p>' : ""}<div class="actions">${button(`Editar<span class="sr-only"> questão ${i + 1}</span>`, "edit-question", q.id, true)}${button(`Arquivar<span class="sr-only"> questão ${i + 1}</span>`, "archive-question", q.id, true)}</div><div class="bank-editor" data-editor="${q.id}"></div></article>`,
      )
      .join("") ||
    '<p class="card">Nenhuma questão ativa. Adicione a primeira questão abaixo.</p>'
  }<form id="new-question-form" class="card form" data-id="${bank.assessmentId}"><h2>Nova questão</h2>${questionFields("new-")}<p class="notice error" role="alert" data-form-error hidden></p><button class="btn" type="submit">Adicionar questão</button></form></section><aside class="card"><form id="bank-config-form" class="form" data-id="${bank.assessmentId}"><h2>Configuração da avaliação</h2>${field("Título da avaliação", "title", "text", bank.title, 'required maxlength="160"')}${field("Duração (minutos)", "timeLimitMinutes", "number", bank.timeLimitMinutes, 'required min="1" max="180"')}${drawField(bank.drawCount ?? "")}${attemptsField(bank.maxAttempts)}<label class="check"><input name="shuffleOptions" type="checkbox" ${bank.shuffleOptions ? "checked" : ""}>Embaralhar alternativas</label><p class="muted">O sorteio, a ordem e o limite valem para as próximas tentativas. Tentativas já enviadas não mudam.</p><button class="btn" type="submit">Salvar configuração</button></form></aside></div>`;
}
// Edição: salvar cria uma nova versão; tentativas e notas antigas continuam ligadas à versão anterior.
function questionEditForm(q) {
  return `<form class="question-form form content-block" data-id="${q.id}" aria-label="Editar questão"><p class="notice">Salvar cria a versão ${q.version + 1} desta questão. Tentativas e notas já registradas não mudam.</p>${questionFields("edit-", q)}<p class="notice error" role="alert" data-form-error hidden></p><div class="actions"><button class="btn" type="submit">Salvar nova versão</button>${button("Cancelar edição", "cancel-question", q.id, true)}</div></form>`;
}
function isCurrentQuiz(current) {
  return !!current && quiz === current && current.uid === user()?.id && current.run === generation;
}
function quizExpired(current) {
  return new Date(current.session.deadline).getTime() <= Date.now() + current.offset;
}
function updateQuizControls(current) {
  if (!isCurrentQuiz(current)) return;
  showQuizQuestion();
  const submit = document.querySelector("#attempt-form [type=submit]");
  if (submit) submit.disabled = current.busy || current.stateBlocked || !!current.checking;
}
function quizStateNotice(current, message, retry = false) {
  if (!isCurrentQuiz(current)) return;
  const output = document.querySelector("#quiz-session-status");
  if (output)
    output.innerHTML = message
      ? `<p class="notice" role="status">${escape(message)}</p>${retry ? button("Verificar sessão e tentar novamente", "quiz-session-retry", "", true) : ""}`
      : "";
}
async function checkQuizSession(current) {
  if (!isCurrentQuiz(current) || !current.session) return false;
  if (current.checking) return current.checking;
  current.stateBlocked = true;
  quizStateNotice(current, "Verificando o estado da avaliação…");
  const checking = (async () => {
    try {
      if (!isCurrentQuiz(current)) return false;
      /** @type {import("./api.js").PersonalDataAssessmentSession} */
      const state = await api(`/assessment-sessions/${current.session.id}`);
      if (!isCurrentQuiz(current)) return false;
      if (state.closedAt !== null) {
        clearInterval(quizTimer);
        quiz = null;
        const form = document.querySelector("#attempt-form");
        if (form) {
          form.innerHTML = '<article class="card" tabindex="-1"><h2>Sessão de avaliação encerrada</h2><p class="notice" role="status">Esta sessão foi encerrada. Consulte seu histórico para verificar as avaliações registradas. Nenhuma nota foi criada por esta consulta.</p><a class="btn" href="#desempenho">Ver meu histórico</a></article>';
          form.querySelector("article").focus();
        }
        return false;
      }
      current.session.deadline = state.deadline;
      current.stateBlocked = false;
      quizStateNotice(current, "");
      return true;
    } catch (error) {
      if (isCurrentQuiz(current))
        quizStateNotice(current, `Não foi possível confirmar o estado da avaliação. As ações estão bloqueadas até uma nova verificação. ${error.message}`, true);
      return false;
    } finally {
      if (isCurrentQuiz(current)) {
        current.checking = null;
        updateQuizControls(current);
      }
    }
  })();
  current.checking = checking;
  updateQuizControls(current);
  return checking;
}
async function resumeQuizSession() {
  const current = quiz;
  if (!current?.session || current.busy || !isCurrentQuiz(current)) return;
  try {
    if (!await checkQuizSession(current) || !isCurrentQuiz(current)) return;
    if (quizExpired(current)) {
      await finishQuiz(true);
    } else {
      clearInterval(quizTimer);
      quizTimer = setInterval(tickQuiz, 1000);
      tickQuiz();
      updateQuizControls(current);
    }
  } catch (error) {
    if (isCurrentQuiz(current)) toast(error.message);
  }
}
function showQuizQuestion() {
  if (!quiz || !document.querySelector("#quiz-question")) return;
  const q = quiz.data.questions[quiz.index];
  const total = quiz.data.questions.length;
  if (!q) {
    document.querySelector("#quiz-question").innerHTML =
      '<p class="notice">Esta avaliação não tem questões ativas.</p>';
    return;
  }
  document.querySelector("#quiz-question").innerHTML =
    `<div class="quiz-progress"><div class="progress-label"><span class="badge">Questão ${quiz.index + 1} de ${total}</span><span>Valor: <strong>${(10 / total).toFixed(1)}</strong> ponto(s)</span></div><progress max="${total}" value="${quiz.index + 1}" aria-label="Questão ${quiz.index + 1} de ${total}"></progress></div><fieldset class="question"><legend>${escape(q.prompt)}</legend>${q.imagePath?.startsWith("/assets/") ? `<img class="quiz-image" src="${escape(q.imagePath)}" alt="${escape(q.imageAlt)}">` : ""}${q.options.map((o, i) => `<label class="option ${quiz.answers.get(q.id) === o.id ? "selected" : ""}"><input type="radio" name="answer" data-quiz-question="${q.id}" value="${o.id}" ${quiz.answers.get(q.id) === o.id ? "checked" : ""} ${!quiz.session || quiz.busy || quiz.stateBlocked || quiz.checking ? "disabled" : ""}><span><small>Alternativa ${String.fromCharCode(65 + i)}</small>${escape(o.text)}</span></label>`).join("")}</fieldset>`;
  document.querySelector("#quiz-map").innerHTML = quiz.data.questions
    .map(
      (q, i) =>
        `<button type="button" class="quiz-map-btn ${i === quiz.index ? "current" : ""} ${quiz.answers.has(q.id) ? "answered" : ""}" data-action="quiz-goto" data-id="${i}" aria-label="Ir para questão ${i + 1}" ${i === quiz.index ? 'aria-current="step"' : ""} ${quiz.busy || quiz.stateBlocked || quiz.checking ? "disabled" : ""}>${i + 1}</button>`,
    )
    .join("");
  document.querySelector("[data-action=quiz-prev]").disabled =
    quiz.index === 0 || quiz.busy || quiz.stateBlocked || !!quiz.checking;
  document.querySelector("[data-action=quiz-next]").disabled =
    quiz.index === quiz.data.questions.length - 1 || quiz.busy || quiz.stateBlocked || !!quiz.checking;
}
function tickQuiz() {
  if (!quiz?.session || !document.querySelector("#quiz-timer")) return;
  const remaining = Math.max(
    0,
    Math.ceil(
      (new Date(quiz.session.deadline).getTime() - Date.now() - quiz.offset) /
        1000,
    ),
  );
  document.querySelector("#quiz-timer").textContent =
    `${String(Math.floor(remaining / 60)).padStart(2, "0")}:${String(remaining % 60).padStart(2, "0")}`;
  if (remaining === 0 && !quiz.busy && !quiz.stateBlocked && !quiz.checking)
    finishQuiz(true).catch((error) => toast(error.message));
}
async function finishQuiz(automatic = false) {
  const current = quiz;
  if (!current?.session || !isCurrentQuiz(current) || current.busy || current.stateBlocked || current.checking) return;
  current.busy = true;
  updateQuizControls(current);
  if (
    !automatic &&
    !(await confirmAction(
      "Enviar avaliação?",
      `Você respondeu ${current.answers.size} de ${current.data.questions.length} questões. Questões não respondidas valem zero.`,
      "Confirmar envio",
    ))
  ) {
    current.busy = false;
    updateQuizControls(current);
    return;
  }
  if (!isCurrentQuiz(current)) return;
  clearInterval(quizTimer);
  try {
    await current.saving;
    if (!isCurrentQuiz(current)) return;
    if (current.checking && !await current.checking) return;
    if (!isCurrentQuiz(current) || current.stateBlocked) return;
    const result = await api(`/assessments/${current.data.id}/attempts`, {
      method: "POST",
      body: {
        operationId: current.operationId,
        sessionId: current.session.id,
        answers: automatic || quizExpired(current) ? [] : [...current.answers].map(([questionId, optionId]) => ({
          questionId,
          optionId,
        })),
      },
    });
    if (!isCurrentQuiz(current)) return;
    quiz = null;
    document.querySelector("#attempt-form").innerHTML =
      `<article class="card quiz-result" tabindex="-1"><span class="result-icon" aria-hidden="true">${glyph("circle-check")}</span><p class="eyebrow">Avaliação concluída</p><h2>Mais um passo na sua jornada!</h2><p class="score">${result.score}<small> / 100</small></p><p>Nota: ${(result.score / 10).toFixed(1)} / 10</p><p>Sua nota foi registrada com sucesso.</p>${automatic ? "<p>O tempo foi encerrado. Foram consideradas as respostas salvas antes do prazo.</p>" : ""}<a class="btn" href="#desempenho">Ver meu desempenho</a></article>${reviewList(current.data.questions, result.review || [])}`;
    document.querySelector(".quiz-result").focus();
  } catch (error) {
    if (!isCurrentQuiz(current)) return;
    if (error.status === 409) {
      const open = await checkQuizSession(current);
      if (!isCurrentQuiz(current) || !open) return;
      quizStateNotice(current, `O envio não foi confirmado. ${error.message}`, true);
    } else {
      quizStateNotice(current, `O envio não foi confirmado. ${error.message}`, true);
    }
    throw error;
  } finally {
    if (isCurrentQuiz(current)) {
      current.busy = false;
      updateQuizControls(current);
      if (!current.stateBlocked && !quizExpired(current)) {
        clearInterval(quizTimer);
        quizTimer = setInterval(tickQuiz, 1000);
      }
    }
  }
}
async function profile() {
  const [p, me] = await Promise.all([api("/me/profile"), refreshUser()]);
  const links = [
    ["meus-dados", "user", "Meus dados", "Dados pessoais e matrícula"],
    ["dependentes", "users", "Meus dependentes", "Cadastro privado, sem acesso acadêmico"],
    ["desempenho", "chart-column", "Minhas notas e frequência", "Seu relatório de desempenho"],
    ["calendario", "calendar-days", "Calendário", "Agenda de atividades"],
    ["avisos", "megaphone", "Avisos", "Comunicados da instituição"],
    ["certificados", "award", "Certificados", "Suas conquistas acadêmicas"],
    ...(staff()
      ? [
          ["admin", "book-open", "Gerenciar cursos", "Conteúdo, atividades e avaliações"],
          ["academico", "users", "Alunos e notas", "Acompanhamento acadêmico"],
          ["relatorios", "layout-dashboard", "Relatórios gerenciais", "Indicadores da instituição"],
        ]
      : []),
    ...(user().role === "Admin" ? [["usuarios", "shield-check", "Administrar usuários", "Perfis e controle de acesso"]] : []),
  ];
  const initials = p.name
    .split(" ")
    .map((n) => n[0])
    .slice(0, 2)
    .join("");
  // A saída da conta fica só aqui (perfil e configurações), não na barra do topo.
  return `${head("Perfil e configurações", p.name, `${roles[p.role]} · Matrícula: ${p.registrationNumber}`, button(`${glyph("log-out")} Sair da conta`, "logout", "", true))}<div class="profile-hero card"><span class="profile-avatar" aria-hidden="true">${escape(initials)}</span><div><h2>${escape(p.name)}</h2><p class="muted">${escape(p.email)}</p><span class="badge">${roles[p.role]}</span></div></div>${emailConfirmationCard(me, "Confirmação de e-mail")}<div class="profile-grid">${links.map(([href, icon, title, sub]) => `<a href="#${href}" class="card profile-menu-item">${glyph(icon, "tile-icon")}<div><h2>${title}</h2><p>${sub}</p></div>${glyph("chevron-right", "tile-chevron")}</a>`).join("")}</div>${preferencesSection()}`;
}
async function personal() {
  const p = await api("/me/profile");
  return `${head("Meu perfil", "Meus dados", `Matrícula ${p.registrationNumber} · ${roles[p.role]}`)}<form id="profile-form" class="card form"><p>E-mail de acesso: <strong>${escape(p.email)}</strong></p>${field("Nome completo", "name", "text", p.name, 'required maxlength="120"')}${profileFields(p)}<button class="btn" type="submit">Salvar meus dados</button></form><section class="card content-block" aria-labelledby="export-title"><h2 id="export-title">Cópia dos meus dados</h2><p class="muted">Pela LGPD, você pode baixar uma cópia dos seus dados: cadastro, histórico acadêmico, respostas e rascunhos de avaliações, seus próprios textos do fórum, certificados e notificações. O arquivo é gerado na hora, em formato JSON.</p>${button("Baixar meus dados", "export-data", "", true)}</section><section class="card content-block" aria-labelledby="delete-title"><h2 id="delete-title">Excluir minha conta</h2><p class="muted">A exclusão é imediata e não pode ser desfeita. Seu nome e e-mail são substituídos e CPF e contatos são apagados; você perde o acesso e o e-mail fica livre para um novo cadastro. Seus tópicos e mensagens do fórum são ocultados para os alunos, mas o conteúdo e as revisões continuam disponíveis à equipe autorizada. Ocultar um tópico também oculta a discussão nele. Notas, tentativas e progresso são preservados; certificados já emitidos mantêm seu nome. Portanto, não há anonimização integral do histórico. Baixe uma cópia dos seus dados antes, se quiser.</p><form id="delete-account-form" class="form">${field("Confirme com sua senha", "password", "password", "", 'required maxlength="128" autocomplete="current-password"')}<p class="notice error" role="alert" data-form-error hidden></p><button class="btn danger" type="submit">Excluir minha conta</button></form></section>`;
}
async function performance() {
  const uid = user().id;
  const [rows, attempts, enrollmentChanges] = await Promise.all([
    api("/me/performance"),
    api("/me/attempts"),
    api("/me/enrollment-changes"),
  ]);
  if (user()?.id !== uid) return "";
  const average = rows.length
    ? Math.round(rows.reduce((sum, r) => sum + r.progress, 0) / rows.length)
    : 0;
  const kinds = { enrolled: "Matrícula realizada", cancelled: "Matrícula cancelada", reactivated: "Matrícula reativada" };
  return `${head("Meu aprendizado", "Relatório de desempenho", "Notas, frequência, progresso e histórico preservados, inclusive de matrículas canceladas.")}<section class="card"><h2>Progresso médio</h2><p class="metric"><strong>${average}%</strong><span>em ${rows.length === 1 ? "1 disciplina" : `${rows.length} disciplinas`}</span></p><progress max="100" value="${average}" aria-label="Progresso médio"></progress></section><section class="card table-wrap content-block"><table><caption>Por disciplina</caption><thead><tr><th>Disciplina</th><th>Situação da matrícula</th><th>Progresso</th><th>Nota (0–10)</th><th>Frequência</th><th>Nível / ciclo</th></tr></thead><tbody>${rows.map((r) => `<tr><td>${escape(r.courseTitle)}</td><td>${r.cancelledAt ? `<span class="badge">Cancelada</span><p>Em ${escape(new Date(r.cancelledAt).toLocaleString("pt-BR"))}</p>${user().role === "Student" ? button("Rematricular-me", "open-course", r.courseId, true) : ""}` : '<span class="badge">Ativa</span>'}</td><td>${percent(r.progress)}</td><td>${escape(r.grade ?? "Não avaliado")}</td><td>${r.attendance === null ? "Não informada" : escape(r.attendance) + "%"}</td><td>${medal(r.progress)} · Ciclo ${escape(r.learningCycle)}</td></tr>`).join("") || '<tr><td colspan="6">Matricule-se em uma disciplina para começar.</td></tr>'}</tbody></table><p class="muted">Rematricular retoma o mesmo progresso, ciclo e limite de tentativas. Não renova tentativas nem readmite automaticamente em turmas.</p></section><section class="card table-wrap content-block"><table><caption>Histórico de matrículas</caption><thead><tr><th>Data</th><th>Disciplina</th><th>Alteração</th></tr></thead><tbody>${enrollmentChanges.map((change) => `<tr><td>${escape(new Date(change.occurredAt).toLocaleString("pt-BR"))}</td><td>${escape(rows.find((r) => r.courseId === change.courseId)?.courseTitle || "Disciplina")}</td><td>${escape(kinds[change.kind])}</td></tr>`).join("") || '<tr><td colspan="3">Nenhuma matrícula registrada.</td></tr>'}</tbody></table></section><section class="card table-wrap content-block"><table><caption>Histórico de avaliações</caption><thead><tr><th>Data</th><th>Avaliação</th><th>Nota (0–10)</th></tr></thead><tbody>${attempts.map((a) => `<tr><td>${escape(new Date(a.submittedAt).toLocaleString("pt-BR"))}</td><td>Avaliação registrada <small>${escape(a.assessmentId)}</small></td><td>${(a.score / 10).toFixed(1)}</td></tr>`).join("") || '<tr><td colspan="3">Nenhuma avaliação enviada.</td></tr>'}</tbody></table><p class="muted">Consultar este histórico não inicia uma nova tentativa nem abre conteúdo de matrículas canceladas.</p></section>`;
}
async function notices() {
  const rows = await api("/announcements");
  return `${head("Comunicação", "Avisos", "Comunicados publicados pela coordenação e administração.")}<div class="stack">${coordinator() ? `<form id="notice-form" class="card form"><h2>Enviar novo aviso</h2>${field("Título", "title", "text", "", 'required maxlength="160"')}<label class="field">Comunicado<textarea name="content" required maxlength="4000"></textarea></label><button class="btn" type="submit">Publicar aviso</button></form>` : ""}${rows.map((n) => `<article class="card"><p class="eyebrow">${date(n.createdAt)} · ${escape(n.authorName)}</p><h2>${escape(n.title)}</h2><p class="lesson-content">${escape(n.content)}</p></article>`).join("") || '<p class="card">Nenhum aviso publicado.</p>'}</div>`;
}
async function calendar() {
  const from = new Date(
      calendarMonth.getFullYear(),
      calendarMonth.getMonth(),
      1,
    ),
    until = new Date(from.getFullYear(), from.getMonth() + 1, 1);
  const rows = await api(
    `/calendar?from=${encodeURIComponent(from.toISOString())}&until=${encodeURIComponent(until.toISOString())}`,
  );
  const days = new Date(from.getFullYear(), from.getMonth() + 1, 0).getDate();
  const today = new Date();
  return `${head("Minha agenda", "Calendário", "Acompanhe as datas publicadas pela instituição.")}<section class="card"><div class="section-heading">${button("‹ Mês anterior", "calendar-prev", "", true)}<h2>${escape(from.toLocaleDateString("pt-BR", { month: "long", year: "numeric" }))}</h2>${button("Próximo mês ›", "calendar-next", "", true)}</div><div class="calendar-grid">${["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"].map((d) => `<strong>${d}</strong>`).join("")}${Array.from({ length: from.getDay() }, () => "<span></span>").join("")}${Array.from(
    { length: days },
    (_, i) => {
      const current = new Date(from.getFullYear(), from.getMonth(), i + 1);
      const end = new Date(current);
      end.setDate(end.getDate() + 1);
      const events = rows.filter(
        (e) => new Date(e.startsAt) < end && new Date(e.endsAt) >= current,
      );
      return `<div class="calendar-day ${current.toDateString() === today.toDateString() ? "today" : ""}"><strong>${i + 1}</strong>${events.map((e) => `<span class="calendar-event">${escape(e.title)}</span>`).join("")}</div>`;
    },
  ).join(
    "",
  )}</div></section><section class="stack content-block">${rows.map((e) => `<article class="card"><h2>${escape(e.title)}</h2><p>${new Date(e.startsAt).toLocaleString("pt-BR")} — ${new Date(e.endsAt).toLocaleString("pt-BR")}</p><p>${escape(e.description)}</p></article>`).join("") || '<p class="card">Nenhum evento neste mês.</p>'}${staff() ? `<form id="calendar-form" class="card form"><h2>Adicionar ao calendário</h2>${field("Título", "title", "text", "", 'required maxlength="160"')}<label class="field">Descrição<textarea name="description" required maxlength="2000"></textarea></label><div class="form-row">${field("Início", "startsAt", "datetime-local", "", "required")}${field("Fim", "endsAt", "datetime-local", "", "required")}</div><button class="btn" type="submit">Salvar evento</button></form>` : ""}</section>`;
}
async function certificates() {
  const [rows, me] = await Promise.all([api("/me/certificates"), refreshUser()]);
  return `${head("Minhas conquistas", "Certificados", "Conclua as atividades e obtenha pelo menos 7 em cada avaliação da disciplina.")}${emailConfirmationCard(me, "Confirme seu e-mail para emitir certificados")}<div class="grid">${rows.map((c) => `<article class="card certificate-card">${glyph("award", "tile-icon")}<h2>${escape(c.courseTitle)}</h2><p class="muted">${c.workloadHours} horas · ${date(c.issuedAt)}</p><a class="btn" href="#certificado/${c.id}">Visualizar e imprimir certificado</a></article>`).join("") || '<p class="card">Você ainda não possui certificados. Continue sua jornada de aprendizagem!</p>'}</div>`;
}
async function certificate(id) {
  const c = await api(`/certificates/${id}`);
  return `<div class="actions print-controls">${button(`${glyph("download")} Imprimir / Salvar PDF`, "print-certificate")}<a class="btn secondary" href="#certificados">Meus certificados</a></div><article class="certificate"><img src="/assets/logo-horizontal.png" alt="EducaTech" width="360" height="97"><p class="eyebrow">EducaTech Solutions</p><h1>Certificado de conclusão</h1><p>Certificamos que</p><h2>${escape(c.studentName)}</h2><p>concluiu as atividades e os requisitos de aprovação da disciplina</p><h3>${escape(c.courseTitle)}</h3><p>Carga horária prevista: ${c.workloadHours} horas</p><p>Emitido em ${date(c.issuedAt)} · Ciclo ${c.learningCycle}</p><small>Identificador verificável: ${c.id}</small><p class="muted">Certificado da plataforma acadêmica de demonstração EducaTech SAAI.</p></article>`;
}
// Linha editável da lista de domínios de e-mail (aba de usuários do administrador).
const domainRow = (d, i) =>
  `<div class="form-row domain-row">${field(`Domínio ${i + 1}`, "domain", "text", d.domain, 'maxlength="253" placeholder="instituicao.edu.br" autocomplete="off"')}<label class="field">Perfil inicial do domínio ${i + 1}<select name="role"><option value="Student" ${d.role === "Student" ? "selected" : ""}>Aluno</option><option value="Teacher" ${d.role === "Teacher" ? "selected" : ""}>Professor</option></select></label></div>`;
async function users() {
  const [data, domains] = await Promise.all([
    api(`/users?page=${userPage}`),
    api("/admin/email-domains"),
  ]);
  return `${head("Administração", "Gestão de usuários", "Gerencie os perfis, a situação das contas e os domínios de e-mail.")}<div class="card table-wrap"><table><caption>Contas da plataforma</caption><thead><tr><th>Nome / E-mail</th><th>Perfil</th><th>Ativo</th><th>Ação</th></tr></thead><tbody>${data
    .map(
      (u) =>
        u.anonymized
          ? `<tr><td>${escape(u.name)}</td><td>${roles[u.role]}</td><td>Não</td><td>Conta excluída (LGPD)</td></tr>`
          : `<tr><td>${escape(u.name)}<br><small>${escape(u.email)}</small>${u.pending ? '<br><span class="badge">Aguardando aprovação</span>' : ""}</td><td><select aria-label="Perfil de ${escape(u.name)}" ${u.id === user().id ? "disabled" : ""}>${Object.entries(
          roles,
        )
          .map(
            ([key, label]) =>
              `<option value="${key}" ${key === u.role ? "selected" : ""}>${label}</option>`,
          )
          .join(
            "",
          )}</select></td><td><input type="checkbox" aria-label="Conta ativa: ${escape(u.name)}" ${u.active ? "checked" : ""} ${u.id === user().id ? "disabled" : ""}></td><td>${u.id === user().id ? "Sua conta" : `${u.pending ? button("Aprovar acesso", "approve-user", u.id) : ""}${button("Salvar", "save-user", u.id, true)}${button("Excluir conta", "anonymize-user", u.id, true)}`}</td></tr>`,
    )
    .join("")}</tbody></table>${pager(userPage, data.length, "users")}</div><section class="card content-block"><h2>Domínios de e-mail</h2><p class="muted">O cadastro público usa o domínio do e-mail para definir o perfil inicial. Outros domínios entram como aluno. Alunos entram logo após o cadastro e confirmam o e-mail pelo link enviado para poder emitir certificados; contas institucionais continuam dependendo da confirmação do e-mail e da aprovação para entrar. Coordenação e administração continuam sendo atribuídas manualmente.</p><form id="domains-form" class="form"><div id="domain-rows">${domains.map(domainRow).join("")}</div><small>Deixe o campo vazio para remover um domínio.</small><div class="actions">${button("Adicionar domínio", "add-domain", "", true)}<button class="btn" type="submit">Salvar domínios</button></div></form></section>`;
}
// Painel da equipe: números do escopo do usuário (disciplinas que ele pode gerenciar), risco e conclusões por semana.
// Gráficos em SVG com atributos (a CSP não permite estilos inline) e descrição em texto para leitores de tela.
function overviewPanel(o) {
  const total = o.risk.high + o.risk.medium + o.risk.low;
  let offset = 0;
  const segment = (count, cls) => {
    const width = total ? (count / total) * 100 : 0;
    const rect = `<rect class="${cls}" x="${offset.toFixed(2)}" y="0" width="${width.toFixed(2)}" height="10"></rect>`;
    offset += width;
    return rect;
  };
  const weeks = o.completionsByWeek;
  const peak = Math.max(1, ...weeks.map((w) => w.count));
  const slot = 100 / Math.max(weeks.length, 1);
  const day = (w) => new Date(`${w.weekStart}T00:00:00`).toLocaleDateString("pt-BR", { day: "2-digit", month: "2-digit" });
  const bars = weeks
    .map((w, i) => {
      const height = (w.count / peak) * 80;
      return `<rect x="${(i * slot + slot * 0.18).toFixed(2)}" y="${(90 - height).toFixed(2)}" width="${(slot * 0.64).toFixed(2)}" height="${Math.max(height, 0.8).toFixed(2)}" rx="1.2"><title>Semana de ${day(w)}: ${w.count} ${w.count === 1 ? "conclusão" : "conclusões"}</title></rect>`;
    })
    .join("");
  const kpi = (icon, value, label) => `<div class="kpi card">${glyph(icon)}<strong>${value}</strong><span>${label}</span></div>`;
  return `<section class="overview" aria-label="Visão geral"><div class="kpis">${kpi("users", o.students, o.students === 1 ? "aluno ativo" : "alunos ativos")}${kpi("book-open", o.enrollments, o.enrollments === 1 ? "matrícula" : "matrículas")}${kpi("chart-column", percent(o.averageProgress), "progresso médio")}${kpi("award", o.averageScore === null ? "—" : (o.averageScore / 10).toFixed(1), "nota média (0–10)")}</div><div class="split overview-split"><section class="card"><h2>${glyph("list-checks")} Atividades concluídas por semana</h2><svg class="week-chart" viewBox="0 0 100 92" preserveAspectRatio="none" role="img" aria-label="Conclusões nas últimas ${weeks.length} semanas, da mais antiga para a atual: ${weeks.map((w) => w.count).join(", ")}">${bars}<line x1="0" x2="100" y1="90.5" y2="90.5"></line></svg><div class="week-labels" aria-hidden="true"><span>${weeks.length ? day(weeks[0]) : ""}</span><span>esta semana</span></div></section><section class="card"><h2>${glyph("triangle-alert")} Risco de abandono ou reprovação</h2><svg class="risk-bar" viewBox="0 0 100 10" preserveAspectRatio="none" role="img" aria-label="${o.risk.high} alunos em risco alto, ${o.risk.medium} em risco médio e ${o.risk.low} em risco baixo">${total ? segment(o.risk.high, "risk-high") + segment(o.risk.medium, "risk-medium") + segment(o.risk.low, "risk-low") : '<rect class="risk-none" x="0" y="0" width="100" height="10"></rect>'}</svg><ul class="risk-legend"><li><span class="dot risk-high"></span>Alto: <strong>${o.risk.high}</strong></li><li><span class="dot risk-medium"></span>Médio: <strong>${o.risk.medium}</strong></li><li><span class="dot risk-low"></span>Baixo: <strong>${o.risk.low}</strong></li></ul>${o.coursesAtRisk.length ? `<h3>Disciplinas que pedem atenção</h3><ul class="metric-list">${o.coursesAtRisk.map((c) => `<li><a href="#risco/${c.courseId}">${escape(c.courseTitle)}</a><span class="metric-value">${c.high} alto · ${c.medium} médio</span></li>`).join("")}</ul>` : '<p class="muted">Nenhum aluno em risco alto ou médio.</p>'}</section></div></section>`;
}
async function reports() {
  const [rows, overview] = await Promise.all([
    api(`/reports/courses?page=${reportPage}`),
    api("/reports/overview"),
  ]);
  reportRows = rows;
  return `${head("Painel da instituição", "Relatórios gerenciais", "Números das disciplinas que você acompanha, risco dos alunos e evolução semanal.", button(`${glyph("download")} Exportar página CSV`, "csv", "", true))}${overviewPanel(overview)}<div class="card table-wrap content-block"><table><caption>Desempenho por disciplina</caption><thead><tr><th>Disciplina</th><th>Matrículas</th><th>Progresso médio</th><th>Nota média (0–10)</th><th>Acompanhamento</th></tr></thead><tbody>${reportRows.map((r) => `<tr><td>${escape(r.courseTitle)}</td><td>${r.students}</td><td>${percent(r.averageProgress)}</td><td>${r.averageScore === null ? "Sem avaliações" : (r.averageScore / 10).toFixed(1)}</td><td><a href="#risco/${r.courseId}">Alunos em risco<span class="sr-only"> em ${escape(r.courseTitle)}</span></a></td></tr>`).join("")}</tbody></table>${pager(reportPage, reportRows.length, "reports")}</div>`;
}
function information(path) {
  // Perguntas frequentes recuperadas do protótipo e ajustadas ao funcionamento atual.
  const faq = [
    [
      "Como faço minha matrícula na plataforma?",
      "Na tela de acesso, escolha Criar conta e informe nome, e-mail e senha. Alunos entram logo após o cadastro; abra o link de confirmação que enviamos ao seu e-mail para poder emitir certificados. O perfil é definido pelo domínio do e-mail. Contas institucionais só entram depois de confirmar o e-mail. Com a conta ativa, abra Disciplinas e selecione Acessar disciplina para se matricular.",
    ],
    [
      "Marquei uma atividade como feita por engano. E agora?",
      "Abra a atividade e escolha Desfazer conclusão. Em disciplinas sequenciais, desfaça primeiro a última atividade concluída. Depois que o certificado é emitido, as conclusões não podem mais ser desfeitas.",
    ],
    [
      "Esqueci minha senha. O que faço?",
      "Na tela de login, clique em Esqueci minha senha e informe o e-mail da conta. Se ele estiver cadastrado, você receberá um link para criar uma nova senha. O link vale por 30 minutos e só pode ser usado uma vez; ao trocar a senha, as sessões abertas em outros dispositivos são encerradas.",
    ],
    [
      "Como acompanho meu desempenho?",
      "Acesse Meu perfil e abra Minhas notas e frequência para visualizar progresso, notas, frequência e o histórico de avaliações.",
    ],
    [
      "Como emito um certificado?",
      "Conclua todas as atividades da disciplina e obtenha pelo menos 7 em cada avaliação. O certificado aparece em Certificados, onde pode ser visualizado e impresso ou salvo em PDF.",
    ],
    [
      "O que concluo no aplicativo aparece na Web?",
      "Sim. O aplicativo guarda as conclusões feitas sem conexão e as envia ao servidor quando a internet retorna, sem duplicar registros.",
    ],
    [
      "Como entro em contato com o suporte?",
      "Procure a coordenação da sua turma ou a administração da instituição.",
    ],
  ];
  const paragraphs = (...items) => items.map((p) => `<p>${p}</p>`).join("");
  const contents = {
    "quem-somos": [
      "Quem somos?",
      paragraphs(
        "A <strong>EducaTech Solutions</strong> é a empresa fictícia de tecnologia educacional do projeto PIM, dedicada a transformar o aprendizado por meio da tecnologia. Nasceu com o propósito de democratizar o acesso ao ensino de qualidade, oferecendo cursos, avaliações e acompanhamento personalizado.",
        "Nossa missão é unir educação e inovação, criando experiências de aprendizagem envolventes, acessíveis e alinhadas às demandas do mercado. O SAAI reúne aprendizagem, avaliações e acompanhamento acadêmico em um ambiente integrado.",
        "Acreditamos que aprender deve ser simples, contínuo e prazeroso. Por isso, a plataforma é intuitiva, responsiva, disponível na Web e no aplicativo móvel, e construída com foco no aluno.",
      ),
    ],
    privacidade: [
      "Política de privacidade",
      paragraphs(
        "A <strong>EducaTech</strong> respeita a sua privacidade e está comprometida com a proteção dos dados pessoais de alunos, professores e demais usuários da plataforma.",
        "Nome e e-mail identificam sua conta. CPF, telefone, endereço, cidade, UF e CEP são opcionais e podem ser alterados em Meus dados. Progresso, notas, frequência e certificados são utilizados para matrícula, acompanhamento acadêmico, emissão de certificados e comunicação institucional, e ficam visíveis somente para a equipe autorizada.",
        "Pela <strong>Lei Geral de Proteção de Dados (LGPD — Lei nº 13.709/2018)</strong>, você pode baixar uma cópia dos seus dados e excluir sua conta em Meus dados. Na exclusão, nome e e-mail do cadastro são substituídos e os contatos são apagados. O histórico acadêmico é preservado e certificados já emitidos mantêm o nome; por isso, não há anonimização integral. Tópicos e mensagens do titular são ocultados para os alunos, mantendo conteúdo e revisões para a equipe autorizada.",
        "<strong>Indicadores de risco.</strong> Para oferecer apoio a tempo, a equipe da disciplina vê uma pontuação de risco de abandono ou reprovação calculada a partir de dias sem atividade, progresso, nota e frequência. A regra é simples e cada ponto tem o motivo exibido; ela não toma decisões sozinha nem altera notas, e só a equipe da disciplina a vê. Você pode pedir à coordenação a revisão dessa análise (LGPD, art. 20).",
        "As mensagens do fórum ficam visíveis para a turma e a equipe da disciplina. Mensagens ocultadas não são apagadas: o texto fica guardado para a equipe, com o motivo registrado.",
        "As senhas são armazenadas apenas em formato protegido (hash) e os ajustes de notas ficam registrados em auditoria. Os dados não são compartilhados com terceiros sem consentimento, salvo nos casos previstos em lei.",
        "Dúvidas e solicitações sobre dados pessoais devem ser encaminhadas ao encarregado de dados da instituição responsável.",
      ),
    ],
    ajuda: [
      "Ajuda",
      `<h2 class="faq-subtitle">Perguntas frequentes</h2><ul class="faq-list">${faq.map(([q, a]) => `<li><details><summary>${q}</summary><p>${a}</p></details></li>`).join("")}</ul>`,
    ],
    comunidade: [
      "Comunidade",
      "Valorizamos a troca de experiências, a diversidade e o respeito. Cada disciplina tem um fórum: abra a disciplina e escolha \"Fórum da disciplina\" para tirar dúvidas com a turma e a equipe. Mensagens ofensivas ou discriminatórias são ocultadas pela equipe. Avisos e Calendário trazem as comunicações da instituição.",
    ],
    acessibilidade: [
      "Acessibilidade e convivência",
      "Use Tab e Enter para navegar. Amplie o texto pelo navegador conforme sua necessidade. A interface respeita movimento reduzido e identifica campos e mensagens para tecnologias assistivas. Respeitamos pessoas negras, indígenas e de todas as origens, religiões, identidades de gênero e condições sociais. Conteúdo discriminatório não é aceito. Relate barreiras de acesso e discriminação à coordenação, com acolhimento e sigilo.",
    ],
  };
  const [title, text] = contents[path];
  return `${head("EducaTech", title, "Educação, tecnologia e inclusão.")}<article class="card text-page">${text.startsWith("<") ? text : `<p>${text}</p>`}</article>`;
}

async function render() {
  const run = ++generation;
  const uid = user()?.id;
  resetAttachments();
  clearInterval(quizTimer);
  quiz = null;
  closeDrawer();
  // Ids da URL são validados antes de virar caminho de API: só UUID (ou token base64url nas telas
  // de e-mail). Sem isso, "..\" e "?" no fragmento redirecionam a chamada para outra rota.
  const [rawPath, rawId] = location.hash.slice(1).split("/");
  const tokenPage = rawPath === "confirmar" || rawPath === "nova-senha";
  const id =
    rawId && (tokenPage ? TOKEN_PATTERN : UUID_PATTERN).test(rawId)
      ? rawId
      : undefined;
  const path = rawPath || "inicio";
  if (path !== "dependentes") leaveDependents();
  // Telas de acesso, fora da moldura principal. Os links dos e-mails trazem o token na URL.
  if (path === "login") {
    authScreen();
    return;
  }
  if (path === "recuperar") {
    recoverScreen();
    return;
  }
  if (path === "confirmar") {
    await confirmEmailScreen(id, run);
    return;
  }
  if (path === "nova-senha") {
    newPasswordScreen(id);
    return;
  }
  const publicPaths = [
    "inicio",
    "cursos",
    "acessibilidade",
    "quem-somos",
    "privacidade",
    "ajuda",
    "comunidade",
    "recuperar",
    "confirmar",
    "nova-senha",
    "certificado",
  ];
  if (!user() && !publicPaths.includes(path)) {
    navigate("login");
    return;
  }
  const main = shell(path);
  try {
    if (
      ([
        "admin",
        "academico",
        "relatorios",
        "gerenciar",
        "banco",
        "risco",
        "aluno",
        "professor",
      ].includes(path) &&
        !staff()) ||
      (path === "usuarios" && user()?.role !== "Admin") ||
      (path === "professor" && !coordinator())
    )
      throw new Error("Seu perfil não possui acesso a esta página.");
    if (
      [
        "curso",
        "avaliacao",
        "gerenciar",
        "aluno",
        "professor",
        "certificado",
        "atividade",
        "banco",
        "forum",
        "topico",
        "risco",
        "turma",
        "diario",
        "aula",
      ].includes(path) &&
      !id
    )
      throw new Error("Página não encontrada. Confira o endereço.");
    if (path === "turmas" && rawId && !id)
      throw new Error("Página não encontrada. Confira o endereço.");
    const pages = {
      inicio: home,
      cursos: catalog,
      curso: () => detail(id),
      turmas: () => cohortsPage(id),
      turma: () => cohortPage(id),
      diario: () => diaryPage(id),
      aula: () => meetingPage(id),
      avaliacao: () => assessment(id, run),
      perfil: profile,
      "meus-dados": personal,
      dependentes: () => dependentsPage(() => run === generation && user()?.id === uid),
      desempenho: performance,
      admin: () => administration(coursePage),
      gerenciar: () => manageActivities(id),
      academico: () => academicUsers(academicPage, user().role),
      aluno: () => studentRecord(id),
      professor: () => teacherAssignments(id, assignmentPage),
      usuarios: users,
      relatorios: reports,
      calendario: calendar,
      avisos: notices,
      certificados: certificates,
      certificado: () => certificate(id),
      atividade: () => lessonPage(id, run),
      banco: () => questionBank(id),
      forum: () => forumPage(id, forumListPage),
      topico: () => topicPage(id),
      risco: () => riskPage(id, riskListPage),
    };
    const content = await (
      pages[path] ||
      (() => information(publicPaths.includes(path) ? path : "ajuda"))
    )();
    if (run !== generation || user()?.id !== uid) return;
    main.innerHTML = content;
    document.title = `EducaTech | ${main.querySelector("h1")?.textContent || "Aprendizagem"}`;
    main.focus({ preventScroll: true });
    clock();
    if (path === "atividade") mountAttachments();
    if (path === "avaliacao") {
      showQuizQuestion();
      tickQuiz();
      quizTimer = setInterval(tickQuiz, 1000);
    }
  } catch (error) {
    if (run === generation && user()?.id === uid)
      main.innerHTML = `<div class="notice error" role="alert">${escape(error.message)}</div>${["turmas", "turma", "diario", "aula", "dependentes"].includes(path) ? `<div class="actions">${button("Tentar novamente", path === "dependentes" ? "dependent-retry" : path === "diario" || path === "aula" ? "diary-retry" : "cohort-retry", "", true)}</div>` : ""}<p><a href="#desempenho">Meu histórico</a> · <a href="#cursos">Voltar às disciplinas</a></p>`;
  }
}
function downloadCsv() {
  const cell = (v) =>
    `"${String(v ?? "")
      .replace(/^([\s]*[=+\-@])/, "'$1")
      .replaceAll('"', '""')}"`;
  const text =
    "\uFEFF" +
    [
      ["Disciplina", "Matrículas", "Progresso médio", "Nota média (0–100)"],
      ...reportRows.map((r) => [
        r.courseTitle,
        r.students,
        r.averageProgress,
        r.averageScore,
      ]),
    ]
      .map((row) => row.map(cell).join(";"))
      .join("\r\n");
  saveFile(text, "text/csv;charset=utf-8", "educatech-relatorio.csv");
}
function saveFile(text, type, name) {
  const link = document.createElement("a");
  link.href = URL.createObjectURL(text instanceof Blob ? text : new Blob([text], { type }));
  link.download = name;
  try {
    link.click();
  } finally {
    setTimeout(() => URL.revokeObjectURL(link.href), 1000);
  }
}
async function handleAction(target) {
  const { action, id } = target.dataset;
  if (action.startsWith("dependent-")) {
    await dependentAction(target, { render, confirmAction, toast });
    return;
  }
  if (action === "cancel-enrollment") {
    const actor = user();
    const uid = actor?.id;
    const studentId = target.dataset.user || uid;
    const run = generation;
    if (!actor || !UUID_PATTERN.test(studentId || "") || !UUID_PATTERN.test(id || ""))
      throw new Error("Matrícula inválida. Atualize a página.");
    if (!(actor.role === "Student" && studentId === uid) && !coordinator())
      throw new Error("Seu perfil não pode cancelar esta matrícula.");
    const self = studentId === uid;
    if (!await confirmAction("Cancelar matrícula?", "O acesso ao conteúdo e ao fórum será bloqueado e os vínculos ativos com turmas serão encerrados. Histórico, progresso, notas, tentativas e certificados serão preservados. Uma rematrícula retoma o mesmo ciclo e limite de tentativas, sem readmissão automática em turmas.", "Cancelar matrícula")) return;
    if (run !== generation || user()?.id !== uid) return;
    try {
      await api(`/academic/users/${studentId}/courses/${id}/enrollment`, { method: "DELETE" });
    } catch (error) {
      if (run === generation && user()?.id === uid) throw error;
      return;
    }
    if (run !== generation || user()?.id !== uid) return;
    clearInterval(quizTimer);
    quiz = null;
    lessonDetail = null;
    resetAttachments();
    if (self) navigate("cursos");
    else await render();
    toast("Matrícula cancelada. Histórico preservado em notas e frequência.");
    return;
  }
  if (action.startsWith("attachment-")) {
    await attachmentAction(target, { confirmAction, toast, saveFile });
    return;
  }
  if (action.startsWith("diary-")) {
    await diaryAction(target, { render, confirmAction, toast });
    return;
  }
  if (action.startsWith("cohort-")) {
    await cohortAction(target, { render, confirmAction, toast });
    return;
  }
  if (action === "menu") {
    document.querySelector("#drawer").showModal();
    return;
  }
  if (action === "open-search") {
    openSearch();
    return;
  }
  if (action === "open-notifications") {
    await openNotifications();
    return;
  }
  if (action === "close-notifications") {
    document.querySelector("#notifications").close();
    return;
  }
  if (action === "read-all-notifications") {
    await markNotifications(null);
    await openNotifications();
    return;
  }
  if (action === "open-notification") {
    // O link segue normalmente; aqui só marca como lida e fecha o painel.
    document.querySelector("#notifications").close();
    await markNotifications([id]);
    return;
  }
  if (action === "close-menu") {
    closeDrawer();
    return;
  }
  if (action === "back") {
    history.back();
    return;
  }
  if (action === "forward") {
    history.forward();
    return;
  }
  if (action === "login-mode" || action === "register-mode") {
    authMode = action === "login-mode" ? "login" : "register";
    authNotice = "";
    authScreen();
    return;
  }
  if (action === "show-password") {
    const hidden =
      document.querySelector("input[name=password]").type === "text";
    document
      .querySelectorAll("input[name=password], input[name=confirmPassword]")
      .forEach((input) => (input.type = hidden ? "password" : "text"));
    target.setAttribute("aria-label", hidden ? "Mostrar senha" : "Ocultar senha");
    target.setAttribute("aria-pressed", String(!hidden));
    target.innerHTML = glyph(hidden ? "eye" : "eye-off");
    return;
  }
  if (action === "go-login") {
    authMode = "login";
    authNotice = "";
    navigate("login");
    return;
  }
  if (action === "go-home") {
    navigate("inicio");
    return;
  }
  if (action === "resend-own-confirmation") {
    // Reenvio para o e-mail da própria sessão; a resposta é sempre genérica.
    await account("confirm-email/resend", { email: user().email });
    toast("Se o seu e-mail ainda não foi confirmado, enviamos um novo link.");
    return;
  }
  if (action === "resend-confirmation") {
    // Usa o e-mail digitado no login; a resposta não revela se a conta existe.
    const email = document.querySelector("#auth-form input[name=email]");
    if (!email.reportValidity()) return;
    await account("confirm-email/resend", { email: email.value });
    document.querySelector("#auth-resend-status").textContent = resendMessage;
    return;
  }
  if (action === "edit-question") {
    const question = bank.questions.find((q) => q.id === id);
    const editor = document.querySelector(`[data-editor="${id}"]`);
    editor.innerHTML = questionEditForm(question);
    editor.querySelector("textarea").focus();
    return;
  }
  if (action === "cancel-question") {
    document.querySelector(`[data-editor="${id}"]`).innerHTML = "";
    document.querySelector(`[data-action="edit-question"][data-id="${id}"]`).focus();
    return;
  }
  if (action === "archive-question") {
    if (
      await confirmAction(
        "Arquivar questão?",
        "A questão deixa de ser sorteada nas próximas tentativas. Tentativas e notas já registradas são preservadas.",
        "Arquivar questão",
      )
    ) {
      await api(`/questions/${id}`, { method: "DELETE" });
      await render();
      toast("Questão arquivada.");
    }
    return;
  }
  if (action === "add-question") {
    addQuestion();
    return;
  }
  if (action === "logout") {
    if (
      await confirmAction(
        "Sair da conta?",
        "Você poderá entrar novamente para continuar sua jornada.",
        "Confirmar saída",
      )
    ) {
      await logout();
      // Não deixa a saudação com o nome da conta anterior visível depois de sair.
      toast("");
      authMode = "login";
      navigate("login");
    }
    return;
  }
  if (action === "open-course") {
    if (!user()) {
      navigate("login");
      return;
    }
    if (!UUID_PATTERN.test(id || "")) throw new Error("Disciplina inválida.");
    const uid = user().id;
    const run = generation;
    if (user().role === "Student")
      await api(`/courses/${id}/enrollments`, { method: "POST" });
    if (run !== generation || user()?.id !== uid) return;
    navigate(`curso/${id}`);
    return;
  }
  if (action === "continue-course") {
    if (!id) toast("Você concluiu todas as atividades disponíveis!");
    else navigate(`atividade/${id}`);
    return;
  }
  if (action === "complete" || action === "complete-next") {
    const result = await api("/sync", {
      method: "POST",
      body: {
        operations: [
          {
            operationId: crypto.randomUUID(),
            lessonId: id,
            learningCycle: lessonDetail.learningCycle,
          },
        ],
      },
    });
    if (!result.results[0].success) throw new Error(result.results[0].error);
    if (action === "complete-next" && lessonDetail?.nextId) {
      toast("Atividade concluída. Vamos para a próxima.");
      navigate(`atividade/${lessonDetail.nextId}`);
      return;
    }
    await render();
    toast(
      lessonDetail?.nextId
        ? "Atividade concluída! A próxima atividade já pode ser acessada."
        : "Atividade concluída!",
    );
    return;
  }
  if (action === "undo-complete") {
    await api(`/lessons/${id}/completion`, { method: "DELETE" });
    await render();
    toast("Conclusão desfeita.");
    return;
  }
  if (action === "restart-course") {
    if (
      await confirmAction(
        "Reiniciar disciplina?",
        "Um novo ciclo de estudo será iniciado. As conclusões anteriores, notas e certificados serão preservados.",
        "Reiniciar",
      )
    ) {
      await api(`/courses/${id}/restart`, { method: "POST" });
      await render();
      toast("Novo ciclo de estudo iniciado.");
    }
    return;
  }
  if (action === "forum-edit") {
    const editor = document.querySelector(`[data-forum-editor="${id}"]`);
    editor.innerHTML = editForm(id);
    editor.querySelector("textarea").focus();
    return;
  }
  if (action === "forum-hide-staff" || action === "forum-hide-topic-staff") {
    // A equipe informa o motivo, que a turma vê no lugar da mensagem.
    const editor = document.querySelector(`[data-forum-editor="${id}"]`);
    editor.innerHTML = reasonForm(id, action === "forum-hide-staff" ? "post" : "topic");
    editor.querySelector("input").focus();
    return;
  }
  if (action === "forum-hide-own" || action === "forum-hide-topic-own") {
    const topic = action === "forum-hide-topic-own";
    if (
      await confirmAction(
        topic ? "Ocultar seu tópico?" : "Ocultar sua mensagem?",
        topic
          ? "O tópico deixa de aparecer para a turma e não recebe novas respostas. Esta ação não pode ser desfeita."
          : "A mensagem deixa de aparecer para a turma. Esta ação não pode ser desfeita.",
        "Ocultar",
      )
    ) {
      await api(`/forum/${topic ? "topics" : "posts"}/${id}/hide`, { method: "POST", body: {} });
      toast(topic ? "Tópico ocultado." : "Mensagem ocultada.");
      if (topic) history.back();
      else await render();
    }
    return;
  }
  if (action === "anonymize-user") {
    if (
      await confirmAction(
        "Excluir esta conta?",
        "A exclusão é imediata e não pode ser desfeita. O cadastro é substituído, CPF e contatos são apagados e as sessões são encerradas. Os tópicos e mensagens do titular são ocultados para os alunos, mas preservados para a equipe autorizada. O histórico acadêmico e os certificados, com o nome da emissão, são mantidos. Use só a pedido do titular.",
        "Excluir conta",
      )
    ) {
      await api(`/users/${id}/anonymize`, { method: "POST" });
      toast("Conta excluída.");
      await render();
    }
    return;
  }
  if (action.startsWith("quiz-")) {
    if (action === "quiz-session-retry") {
      await resumeQuizSession();
      return;
    }
    if (!isCurrentQuiz(quiz) || quiz.busy || quiz.stateBlocked || quiz.checking) return;
    if (action === "quiz-prev") quiz.index = Math.max(0, quiz.index - 1);
    if (action === "quiz-next")
      quiz.index = Math.min(quiz.data.questions.length - 1, quiz.index + 1);
    if (action === "quiz-goto") quiz.index = Number(id);
    showQuizQuestion();
    return;
  }
  if (action === "edit-course") {
    const courses = await api(`/courses?page=${coursePage}`);
    document.querySelector("#course-editor").innerHTML = courseForm(
      courses.find((c) => c.id === id),
    );
    document.querySelector("#course-form input").focus();
    return;
  }
  if (action === "cancel-edit") {
    document.querySelector("#course-editor").innerHTML = courseForm();
    return;
  }
  if (action === "archive-lesson") {
    if (
      await confirmAction(
        "Excluir atividade?",
        "A atividade será arquivada e deixará de aparecer para alunos. Seu histórico será preservado.",
        "Excluir atividade",
      )
    ) {
      await api(`/lessons/${id}`, { method: "DELETE" });
      await render();
      toast("Atividade arquivada.");
    }
    return;
  }
  if (action === "save-user" || action === "approve-user") {
    const row = target.closest("tr");
    const approving = action === "approve-user";
    await api(`/users/${id}/access`, {
      method: "PUT",
      body: {
        role: row.querySelector("select").value,
        active: approving || row.querySelector("input").checked,
      },
    });
    toast(approving ? "Acesso aprovado." : "Permissões atualizadas.");
    if (approving) await render();
    return;
  }
  if (action === "add-domain") {
    const rows = document.querySelector("#domain-rows");
    rows.insertAdjacentHTML(
      "beforeend",
      domainRow({ domain: "", role: "Student" }, rows.children.length),
    );
    rows.lastElementChild.querySelector("input").focus();
    return;
  }
  if (action === "print-certificate") {
    window.print();
    return;
  }
  if (action === "csv") {
    downloadCsv();
    return;
  }
  if (action === "export-data") {
    /** @type {import("./api.js").PersonalDataExport} */
    const data = await api("/me/export");
    saveFile(
      JSON.stringify(data, null, 2),
      "application/json;charset=utf-8",
      "educatech-meus-dados.json",
    );
    toast("Cópia dos seus dados baixada.");
    return;
  }
  if (action === "calendar-prev" || action === "calendar-next") {
    calendarMonth.setMonth(
      calendarMonth.getMonth() + (action.endsWith("next") ? 1 : -1),
    );
    await render();
    return;
  }
  for (const kind of ["courses", "users", "reports", "academic", "assignments", "forum", "risk"])
    if (action === `${kind}-next` || action === `${kind}-prev`) {
      const delta = action.endsWith("next") ? 1 : -1;
      if (kind === "courses") coursePage += delta;
      if (kind === "users") userPage += delta;
      if (kind === "reports") reportPage += delta;
      if (kind === "academic") academicPage += delta;
      if (kind === "assignments") assignmentPage += delta;
      if (kind === "forum") forumListPage += delta;
      if (kind === "risk") riskListPage += delta;
      await render();
      return;
    }
}
document.addEventListener("click", async (event) => {
  // Saltar para o conteúdo não é uma navegação: preserve a rota, os formulários e a avaliação em andamento.
  if (event.target.closest('a.skip[href="#main-content"]')) {
    event.preventDefault();
    const main = document.querySelector("#main-content");
    if (main) {
      main.focus({ preventScroll: true });
      const top = main.getBoundingClientRect().top + window.scrollY;
      const headerHeight = document.querySelector(".global-nav")?.getBoundingClientRect().height || 0;
      window.scrollTo({ top: top - headerHeight, behavior: "instant" });
    }
    return;
  }
  // O submenu "Gestão" fecha ao clicar fora dele ou ao escolher um destino.
  for (const group of document.querySelectorAll(".nav-group details[open]"))
    if (!group.contains(event.target) || event.target.closest("a"))
      group.open = false;
  const link = event.target.closest("#drawer a");
  if (link) closeDrawer();
  const target = event.target.closest("[data-action]");
  if (!target) return;
  target.disabled = true;
  try {
    await handleAction(target);
  } catch (error) {
    toast(error.message);
  } finally {
    target.disabled = false;
    if (target.dataset.action?.startsWith("quiz-")) updateQuizControls(quiz);
  }
});
root.addEventListener("input", (event) => {
  if (event.target.matches("[data-mask]")) applyMask(event.target);
});
document.addEventListener("keydown", (event) => {
  if (event.key !== "Escape") return;
  const group = document.querySelector(".nav-group details[open]");
  if (!group) return;
  group.open = false;
  group.querySelector("summary").focus();
});
root.addEventListener("change", (event) => {
  const input = event.target;
  if (input.matches("[data-pref]")) {
    savePreference(input);
    return;
  }
  if (!input.matches("[data-quiz-question]") || !quiz?.session || !isCurrentQuiz(quiz) || quiz.busy || quiz.stateBlocked || quiz.checking)
    return;
  const currentQuiz = quiz;
  currentQuiz.answers.set(input.dataset.quizQuestion, input.value);
  showQuizQuestion();
  const answer = {
    questionId: input.dataset.quizQuestion,
    optionId: input.value,
  };
  document.querySelector("#quiz-save-status").textContent =
    "Salvando resposta…";
  currentQuiz.saving = currentQuiz.saving
    .then(async () => {
      if (!isCurrentQuiz(currentQuiz)) return;
      if (currentQuiz.checking && !await currentQuiz.checking) return;
      if (!isCurrentQuiz(currentQuiz) || currentQuiz.stateBlocked) return;
      await api(`/assessment-sessions/${currentQuiz.session.id}/answers`, {
        method: "PUT",
        body: { answers: [answer] },
      });
      if (isCurrentQuiz(currentQuiz) && document.querySelector("#quiz-save-status"))
        document.querySelector("#quiz-save-status").textContent = "Resposta salva.";
    })
    .catch(async (error) => {
      if (!isCurrentQuiz(currentQuiz)) return;
      if (error.status === 409) {
        const open = await checkQuizSession(currentQuiz);
        if (!isCurrentQuiz(currentQuiz) || !open) return;
      }
      if (!isCurrentQuiz(currentQuiz)) return;
      document.querySelector("#quiz-save-status").textContent =
        `Resposta não confirmada: ${error.message}`;
      toast(`Resposta não confirmada: ${error.message}`);
    })
    .then(() => {
      if (isCurrentQuiz(currentQuiz) && !currentQuiz.busy && !currentQuiz.stateBlocked && !currentQuiz.checking && quizExpired(currentQuiz))
        finishQuiz(true).catch((error) => {
          if (isCurrentQuiz(currentQuiz)) toast(error.message);
        });
    });
});
root.addEventListener("submit", async (event) => {
  event.preventDefault();
  const form = event.target;
  const data = new FormData(form);
  const v = Object.fromEntries(data);
  const submit = form.querySelector("[type=submit]");
  submit.disabled = true;
  const formError = form.querySelector("[data-form-error]");
  if (formError) formError.hidden = true;
  try {
    if (form.id === "dependent-form") {
      await submitDependent(form, v, { render, toast });
      return;
    }
    if (form.id === "attachment-form") {
      await submitAttachment(form, data, { toast });
      return;
    }
    if (form.id === "diary-meeting-form" || form.id === "diary-attendance-form") {
      await submitDiary(form, v, { render, navigate, toast });
      return;
    }
    if (form.id === "cohort-form" || form.id === "cohort-member-form") {
      await submitCohort(form, v, { render, navigate, toast });
      return;
    }
    if (form.id === "auth-form") {
      if (authMode === "register" && v.password !== v.confirmPassword)
        throw new Error("As senhas não coincidem.");
      const body =
        authMode === "register"
          ? {
              name: v.name,
              email: v.email,
              password: v.password,
              profile: profilePayload(v),
            }
          : { email: v.email, password: v.password };
      const result = await authenticate(authMode, body);
      if (result.pending) {
        // Cadastro pendente (conta institucional ou e-mail já cadastrado): sem sessão até confirmar o e-mail.
        authMode = "login";
        authNotice = result.message;
        authScreen();
        return;
      }
      authNotice = "";
      const registered = authMode === "register";
      authMode = "login";
      navigate("inicio");
      toast(
        registered
          ? "Conta criada. Confirme seu e-mail para poder emitir certificados."
          : `Bem-vindo(a), ${result.user.name.split(" ")[0]}! ✅`,
      );
    } else if (form.id === "recover-form") {
      await account("password-reset", { email: v.email });
      const status = form.querySelector("#recover-status");
      status.hidden = false;
      status.textContent =
        "Se o e-mail estiver cadastrado, enviaremos um link para criar uma nova senha. O link vale por 30 minutos.";
    } else if (form.id === "resend-form") {
      await account("confirm-email/resend", { email: v.email });
      form.querySelector("#resend-status").textContent = resendMessage;
    } else if (form.id === "new-password-form") {
      if (v.password !== v.confirmPassword)
        throw new Error("As senhas não coincidem.");
      await account("password-reset/confirm", {
        token: resetToken,
        password: v.password,
      });
      // Token usado: sai da memória e da barra de endereço.
      resetToken = null;
      history.replaceState(null, "", "#login");
      authMode = "login";
      authNotice = "Senha alterada. Entre com a nova senha.";
      authScreen();
    } else if (form.id === "attempt-form") await finishQuiz();
    else if (form.id === "profile-form") {
      await api("/me/profile", { method: "PUT", body: profilePayload(v) });
      getSession().user.name = v.name;
      toast("Dados pessoais atualizados.");
      await render();
    } else if (form.id === "forum-topic-form") {
      const created = await api(`/courses/${form.dataset.id}/forum`, {
        method: "POST",
        body: { title: v.title, body: v.body, contentFormat: v.contentFormat },
      });
      toast("Tópico publicado.");
      navigate(`topico/${created.id}`);
    } else if (form.id === "forum-reply-form") {
      await api(`/forum/topics/${form.dataset.id}/posts`, {
        method: "POST",
        body: { body: v.body, contentFormat: v.contentFormat },
      });
      toast("Resposta publicada.");
      await render();
    } else if (form.matches(".forum-edit-form")) {
      await api(`/forum/posts/${form.dataset.id}`, {
        method: "PUT",
        body: { body: v.body, contentFormat: v.contentFormat },
      });
      toast("Mensagem salva.");
      await render();
    } else if (form.matches(".forum-hide-form")) {
      const topic = form.dataset.kind === "topic";
      await api(`/forum/${topic ? "topics" : "posts"}/${form.dataset.id}/hide`, {
        method: "POST",
        body: { reason: v.reason },
      });
      toast(topic ? "Tópico ocultado." : "Mensagem ocultada.");
      await render();
    } else if (form.id === "delete-account-form") {
      if (
        await confirmAction(
          "Excluir sua conta definitivamente?",
          "Você perde o acesso agora. Esta ação não pode ser desfeita.",
          "Excluir minha conta",
        )
      ) {
        await deleteAccount(v.password);
        toast("");
        authMode = "login";
        authNotice =
          "Cadastro excluído. Suas publicações foram ocultadas e o histórico foi preservado conforme a política de privacidade.";
        navigate("login");
      }
    } else if (form.id === "course-form") {
      await api(`/courses${form.dataset.id ? "/" + form.dataset.id : ""}`, {
        method: form.dataset.id ? "PUT" : "POST",
        body: {
          title: v.title,
          description: v.description,
          published: data.has("published"),
          sequential: data.has("sequential"),
          workloadHours: Number(v.workloadHours),
          color: v.color,
          icon: v.icon,
        },
      });
      toast("Disciplina salva.");
      await render();
    } else if (
      form.id === "lesson-form" ||
      form.matches(".add-module-lesson")
    ) {
      const course = form.dataset.course || v.courseId;
      await api(`/courses/${course}/lessons`, {
        method: "POST",
        body: {
          moduleId: form.dataset.module || null,
          moduleTitle: form.dataset.moduleTitle || v.moduleTitle,
          title: v.title,
          content: v.content,
          contentFormat: v.contentFormat,
          position: Number(v.position || 1),
          availableFrom: v.availableFrom
            ? new Date(v.availableFrom).toISOString()
            : null,
        },
      });
      toast("Atividade adicionada.");
      await render();
    } else if (form.matches(".edit-lesson-form")) {
      const l = managedLessons.find((l) => l.id === form.dataset.id);
      await api(`/lessons/${l.id}`, {
        method: "PUT",
        body: {
          moduleId: l.moduleId,
          moduleTitle: l.moduleTitle,
          title: v.title,
          content: v.content,
          contentFormat: v.contentFormat,
          position: Number(v.position),
        },
      });
      toast("Atividade salva.");
      await render();
    } else if (form.matches(".module-form")) {
      await api(`/modules/${form.dataset.id}`, {
        method: "PUT",
        body: {
          title: v.title,
          position: Number(v.position),
          availableFrom: v.availableFrom
            ? new Date(v.availableFrom).toISOString()
            : null,
        },
      });
      toast("Unidade salva.");
      await render();
    } else if (form.id === "assessment-form") {
      const questions = [...form.querySelectorAll("[data-question]")].map(
        (_, i) => readQuestion(v, `q${i}-`),
      );
      await api(`/courses/${v.courseId}/assessments`, {
        method: "POST",
        body: {
          title: v.title,
          questions,
          timeLimitMinutes: Number(v.timeLimitMinutes),
          drawCount: v.drawCount === "" ? null : Number(v.drawCount),
          shuffleOptions: data.has("shuffleOptions"),
          maxAttempts: Number(v.maxAttempts),
        },
      });
      toast("Avaliação publicada.");
      await render();
    } else if (form.matches(".grade-form")) {
      await api(
        `/academic/users/${form.dataset.user}/courses/${form.dataset.course}/records`,
        {
          method: "POST",
          body: {
            grade: Number(v.grade),
            attendance: v.attendance === "" ? null : Number(v.attendance),
            reason: v.reason,
          },
        },
      );
      toast("Nota e frequência registradas com auditoria.");
      await render();
    } else if (form.id === "assignment-form") {
      await api(`/teachers/${form.dataset.id}/courses`, {
        method: "PUT",
        body: {
          courseIds: [
            ...JSON.parse(form.dataset.existing),
            ...data.getAll("courses"),
          ],
        },
      });
      toast("Disciplinas atribuídas.");
    } else if (form.id === "notice-form") {
      await api("/announcements", {
        method: "POST",
        body: { title: v.title, content: v.content },
      });
      toast("Aviso publicado.");
      await render();
    } else if (form.id === "domains-form") {
      const roleValues = data.getAll("role");
      await api("/admin/email-domains", {
        method: "PUT",
        body: data
          .getAll("domain")
          .map((domain, i) => ({
            domain: String(domain).trim(),
            role: roleValues[i],
          }))
          .filter((d) => d.domain),
      });
      toast("Domínios de e-mail atualizados.");
      await render();
    } else if (form.id === "calendar-form") {
      await api("/calendar", {
        method: "POST",
        body: {
          title: v.title,
          description: v.description,
          startsAt: new Date(v.startsAt).toISOString(),
          endsAt: new Date(v.endsAt).toISOString(),
        },
      });
      toast("Evento salvo.");
      await render();
    } else if (form.id === "bank-config-form") {
      await api(`/assessments/${form.dataset.id}`, {
        method: "PUT",
        body: {
          title: v.title,
          timeLimitMinutes: Number(v.timeLimitMinutes),
          drawCount: v.drawCount === "" ? null : Number(v.drawCount),
          shuffleOptions: data.has("shuffleOptions"),
          maxAttempts: Number(v.maxAttempts),
        },
      });
      toast("Configuração da avaliação salva.");
      await render();
    } else if (form.matches(".question-form")) {
      await api(`/questions/${form.dataset.id}`, {
        method: "PUT",
        body: readQuestion(v, "edit-"),
      });
      toast("Nova versão salva. Tentativas e notas anteriores não mudam.");
      await render();
    } else if (form.id === "new-question-form") {
      await api(`/assessments/${form.dataset.id}/questions`, {
        method: "POST",
        body: readQuestion(v, "new-"),
      });
      toast("Questão adicionada ao banco.");
      await render();
    }
  } catch (error) {
    const output = form.querySelector("[data-form-error]");
    if (output) {
      output.hidden = false;
      output.textContent = error.message;
      // Login recusado por e-mail ainda não confirmado: oferece reenviar o link.
      const resend = form.querySelector("#auth-resend");
      if (resend)
        resend.hidden = error.code !== "email_not_confirmed";
    } else toast(error.message);
  } finally {
    submit.disabled = false;
    if (form.id === "attempt-form") updateQuizControls(quiz);
  }
});
document.querySelector("#confirmation").addEventListener("close", (event) => {
  confirmResolve?.(event.target.returnValue === "confirm");
  confirmResolve = null;
});
window.addEventListener("hashchange", render);
window.addEventListener("focus", () => {
  if (document.visibilityState === "visible")
    void resumeQuizSession();
});
document.addEventListener("visibilitychange", () => {
  if (document.visibilityState === "visible")
    void resumeQuizSession();
});
window.addEventListener("session-expired", () => {
  toast("Sua sessão expirou. Entre novamente.");
  navigate("login");
});
setInterval(clock, 30000);
// Contador do sino: ao navegar, no máximo uma consulta a cada 30 s; com a página aberta, a cada minuto.
setInterval(() => user() && refreshUnread(user().id, true), 60000);
initSearch();
try {
  await restore();
} catch {
  /* O catálogo está disponível aos visitantes. */
}
await render();
