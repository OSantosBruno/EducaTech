import { test, expect } from "@playwright/test";
import { mkdir, readFile } from "node:fs/promises";
import { waitForToken } from "../../scripts/mail.mjs";
import { makePdf } from "../pdf-fixture.mjs";

async function skipToContent(page) {
  const main = page.getByRole("main");
  const heading = main.getByRole("heading", { level: 1 });
  await expect(heading).toBeVisible();
  const title = await heading.textContent();
  const url = page.url();
  const skip = page.getByRole("link", { name: "Pular para o conteúdo" });
  for (let activation = 0; activation < 2; activation++) {
    await skip.focus();
    await skip.press("Enter");
    await expect(page).toHaveURL(url);
    await expect(main).toBeFocused();
    await expect(heading).toHaveText(title);
    const headerBottom = await page.locator(".global-nav").evaluateAll((elements) =>
      elements[0]?.getBoundingClientRect().bottom || 0,
    );
    expect((await main.boundingBox()).y).toBeGreaterThanOrEqual(headerBottom);
  }
}

const passphrase = "minha casa fica perto do rio azul";
const studentPassword = "Browser!TesteSeguro2026";
// Endereços curtos: o cabeçalho To: do .eml não pode ser quebrado em duas linhas para o leitor de e-mails de teste.
const uniqueEmail = (prefix = "browser", domain = "educatech.test") =>
  `${prefix}-${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}@${domain}`;
// Preenche e envia o cadastro pela interface (a API envia o link de confirmação em todos os casos).
async function register(page, name, email, password = studentPassword) {
  await page.goto("/#login");
  await page.getByRole("tab", { name: "Criar conta" }).click();
  await page.getByLabel("Nome completo", { exact: true }).fill(name);
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByLabel("Confirmar senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Criar minha conta" }).click();
}
// Conta institucional (202): sem sessão; a tela volta para o login com o aviso genérico.
async function registerPending(page, name, email, password) {
  await register(page, name, email, password);
  await expect(
    page.getByText(/Enviamos um link de confirmação para o seu e-mail/),
  ).toBeVisible();
  await expect(page.getByRole("tab", { name: "Entrar" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
}
// Aluno novo (200): entra direto, sem novo login, com o lembrete de confirmação.
async function registerStudent(page, name, email, password = studentPassword) {
  await register(page, name, email, password);
  await expect(
    page.getByText("Conta criada. Confirme seu e-mail para poder emitir certificados."),
  ).toBeVisible();
  await expect(
    page.getByRole("link", { name: /perfil e configurações/ }),
  ).toBeVisible();
}
// Abre o link do e-mail gravado pela API; o token sai da barra de endereço.
// Com sessão aberta (aluno), a tela segue para o início; sem sessão, para o login.
async function confirmEmail(page, email, signedIn = false) {
  const token = await waitForToken(process.env.TEST_MAIL_DIR, email, "confirmar");
  await page.goto(`/#confirmar/${token}`);
  await expect(
    page.getByText(
      signedIn
        ? "E-mail confirmado! Agora você já pode emitir certificados."
        : "E-mail confirmado! Agora você já pode entrar.",
    ),
  ).toBeVisible();
  expect(page.url()).not.toContain(token);
  await page
    .getByRole("button", { name: signedIn ? "Continuar estudando" : "Ir para o login" })
    .click();
}
async function signIn(page, email, password) {
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Entrar na minha conta" }).click();
  await expect(
    page.getByRole("link", { name: /perfil e configurações/ }),
  ).toBeVisible();
}
// Aluno com e-mail confirmado (jornadas que dependem de certificado), sem login extra.
async function signup(page, name = "Aluno Navegador") {
  const email = uniqueEmail();
  await registerStudent(page, name, email);
  await confirmEmail(page, email, true);
  await expect(
    page.getByRole("heading", { name: new RegExp(name.split(" ")[0] + "!") }),
  ).toBeVisible();
  return email;
}
async function loginAdmin(page) {
  await page.goto("/#login");
  await page
    .getByLabel("E-mail", { exact: true })
    .fill(process.env.TEST_ADMIN_EMAIL);
  await page
    .getByLabel("Senha", { exact: true })
    .fill(process.env.TEST_ADMIN_PASSWORD);
  await page.getByRole("button", { name: "Entrar na minha conta" }).click();
  await expect(
    page.getByRole("link", { name: /perfil e configurações/ }),
  ).toBeVisible();
}
// Abre um destino pelo menu lateral (telas estreitas).
async function openMenuLink(page, name) {
  await page.getByRole("button", { name: "Abrir menu", exact: true }).click();
  await page
    .getByRole("dialog", { name: "Menu principal" })
    .getByRole("link", { name, exact: true })
    .click();
}
async function openAds(page) {
  await page
    .getByLabel("Navegação principal")
    .getByRole("link", { name: "Disciplinas", exact: true })
    .click();
  const course = page.getByRole("article").filter({
    has: page.getByRole("heading", {
      name: "Análise e Desenvolvimento de Sistemas",
      exact: true,
    }),
  });
  await course.getByRole("button", { name: "Acessar disciplina" }).click();
  await expect(
    page.getByRole("link", { name: /Atividade 1: Introdução/ }),
  ).toBeVisible();
}
async function completeLesson(page, title) {
  await page.getByRole("link", { name: title }).click();
  await page.getByRole("button", { name: "Marcar como feita" }).click();
  await expect(page.getByText("Situação: Concluída")).toBeVisible();
}
async function backToCourse(page) {
  await page
    .getByLabel("Trilha de navegação")
    .getByRole("link", { name: "Análise e Desenvolvimento de Sistemas" })
    .click();
}
test("aluno mantém fluxo de matrícula, conclusão e correção real na interface restaurada", async ({
  page,
}) => {
  const errors = [];
  page.on("pageerror", (e) => errors.push(e.message));
  await signup(page);
  await openAds(page);
  await completeLesson(page, /Atividade 1: Introdução/);
  await backToCourse(page);
  await expect(page.locator(".activity-row.done")).toHaveCount(1);
  await page.getByRole("link", { name: "Abrir avaliação" }).first().click();
  await page
    .getByRole("radio", { name: /Fornecer rótulos e navegação por teclado/ })
    .check();
  await page.getByRole("button", { name: "Próxima →" }).click();
  await page.getByRole("radio", { name: /Encapsulamento/ }).check();
  await page
    .getByRole("button", { name: "Enviar avaliação", exact: true })
    .click();
  await page.getByRole("button", { name: "Confirmar envio" }).click();
  await expect(
    page.getByText("Sua nota foi registrada com sucesso."),
  ).toBeVisible();
  await expect(page.locator(".score")).toContainText("100");
  expect(
    await page.evaluate(() => ({
      local: Object.keys(localStorage),
      session: Object.keys(sessionStorage),
    })),
  ).toEqual({ local: [], session: [] });
  await page.reload();
  await expect(
    page.getByRole("link", { name: /perfil e configurações/ }),
  ).toBeVisible();
  await useForum(page);
  // Reutiliza a sessão da jornada: um login extra consumiria o rate limit real da suíte.
  const openSearch = page.getByRole("button", { name: "Buscar (Ctrl+K)", exact: true });
  await openSearch.focus();
  await openSearch.press("Enter");
  const search = page.getByRole("searchbox", { name: "Buscar disciplinas, atividades e tópicos" });
  await expect(search).toBeFocused();
  await expect(search).not.toHaveCSS("outline-style", "none");
  await expect.poll(() => search.evaluate((element) => parseFloat(getComputedStyle(element).outlineWidth))).toBeGreaterThan(0);
  await search.press("Escape");
  await expect(page.getByRole("dialog", { name: "Buscar na plataforma" })).not.toBeVisible();
  await expect(openSearch).toBeFocused();
  expect(errors).toEqual([]);
});
test("atividade abre em tela própria, com anterior, próxima, desfazer e bloqueio", async ({
  page,
}) => {
  await signup(page, "Tela Atividade");
  await openAds(page);
  await page.getByRole("link", { name: /Atividade 1: Introdução/ }).click();
  await expect(
    page.getByRole("heading", { level: 1, name: "Atividade 1: Introdução" }),
  ).toBeVisible();
  await page.getByRole("button", { name: "Marcar como feita" }).click();
  await expect(page.getByText("Situação: Concluída")).toBeVisible();
  await page.getByRole("link", { name: "Próxima atividade ›" }).click();
  await expect(
    page.getByRole("button", { name: "Marcar como feita" }),
  ).toBeVisible();
  await page.getByRole("link", { name: "‹ Atividade anterior" }).click();
  await page.getByRole("button", { name: "Desfazer conclusão" }).click();
  await expect(page.getByText("Situação: Disponível")).toBeVisible();
  // O link direto para uma atividade bloqueada não mostra o conteúdo.
  await page.getByRole("link", { name: "Próxima atividade ›" }).click();
  await expect(page.getByText("Situação: Bloqueada")).toBeVisible();
  await expect(
    page.getByText("Conclua a atividade anterior para liberar esta."),
  ).toBeVisible();
  await expect(
    page.getByRole("button", { name: "Marcar como feita" }),
  ).toHaveCount(0);
  // Tela estreita: a barra vira menu lateral sem esconder destinos.
  await page.setViewportSize({ width: 390, height: 844 });
  await expect(page.getByLabel("Navegação principal")).toBeHidden();
  await openMenuLink(page, "Calendário");
  await expect(
    page.getByRole("heading", { name: "Calendário", exact: true }),
  ).toBeVisible();
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= window.innerWidth,
    ),
  ).toBe(true);
});
test("admin mantém gestão de conteúdo, usuários e relatórios em tela estreita", async ({
  page,
}) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await loginAdmin(page);
  await openMenuLink(page, "Gestão de conteúdo");
  await page
    .locator("#course-form")
    .getByLabel("Título", { exact: true })
    .fill("Disciplina do navegador");
  await page
    .locator("#course-form")
    .getByLabel("Descrição")
    .fill("Conteúdo criado no teste de interface.");
  await page.getByLabel("Publicar no catálogo").check();
  await page.getByRole("button", { name: "Salvar disciplina" }).click();
  await expect(
    page.getByRole("cell", { name: "Disciplina do navegador", exact: true }),
  ).toBeVisible();
  await page.getByRole("row").filter({
    has: page.getByRole("cell", { name: "Disciplina do navegador", exact: true }),
  }).getByRole("link", { name: "Turmas", exact: true }).click();
  await page.getByLabel("Título da turma", { exact: true }).fill("Turma do navegador");
  await page.getByLabel("Descrição (opcional)", { exact: true }).fill("Grupo da disciplina");
  await page.getByRole("button", { name: "Criar turma", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Turma do navegador", level: 1 })).toBeVisible();
  await page.getByLabel("Título da turma", { exact: true }).fill("Turma atualizada");
  await page.getByRole("button", { name: "Salvar turma", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Turma atualizada", level: 1 })).toBeVisible();
  await page.getByRole("link", { name: "Diário da turma", exact: true }).click();
  await page.getByLabel("Título da aula", { exact: true }).fill("Aula do navegador");
  await page.getByLabel("Conteúdo ministrado", { exact: true }).fill("Conteúdo registrado na interface.");
  await page.getByLabel("Data e horário", { exact: true }).fill("2026-01-15T10:00");
  await page.getByRole("button", { name: "Registrar aula", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Aula do navegador", level: 1 })).toBeVisible();
  await page.getByLabel("Título da aula", { exact: true }).fill("Aula atualizada");
  await page.getByRole("button", { name: "Salvar aula", exact: true }).click();
  await expect(page.getByRole("heading", { name: "Aula atualizada", level: 1 })).toBeVisible();
  await page.getByRole("button", { name: "Arquivar aula", exact: true }).click();
  await page.getByRole("dialog", { name: "Confirmação" })
    .getByRole("button", { name: "Arquivar aula", exact: true }).click();
  await expect(page.getByRole("button", { name: "Salvar aula", exact: true })).toHaveCount(0);
  await page.getByRole("link", { name: "Voltar ao diário", exact: true }).click();
  await page.getByRole("link", { name: "Voltar à turma", exact: true }).click();
  await page.getByRole("button", { name: "Arquivar turma", exact: true }).click();
  await page.getByRole("dialog", { name: "Confirmação" })
    .getByRole("button", { name: "Arquivar turma", exact: true }).click();
  await expect(page.getByText("Turma arquivada: apenas consulta do histórico está disponível.", { exact: true })).toBeVisible();
  await expect(page.getByRole("button", { name: "Salvar turma", exact: true })).toHaveCount(0);
  const materialReturnUrl = page.url();
  const materialCourse = (await page.getByRole("link", { name: "Voltar às turmas", exact: true }).getAttribute("href")).split("/")[1];
  const materialLesson = await page.evaluate(async (courseId) => {
    const { api } = await import("/api.js?v=1.5");
    return (await api(`/courses/${courseId}/lessons`, {
      method: "POST",
      body: { moduleTitle: "Materiais", title: "Atividade com PDF", content: "Conteúdo com material de apoio.", position: 1 },
    })).id;
  }, materialCourse);
  await page.goto(`/#atividade/${materialLesson}`);
  const materialPdf = makePdf("Material do navegador");
  await page.getByLabel("Arquivo PDF", { exact: true }).setInputFiles({
    name: "Material do navegador.pdf", mimeType: "application/pdf", buffer: materialPdf,
  });
  await page.getByRole("button", { name: "Anexar PDF", exact: true }).click();
  const materialDownload = page.waitForEvent("download");
  await page.getByRole("button", { name: /^Baixar PDF\b/ }).click();
  const downloadedMaterial = await materialDownload;
  expect(await readFile(await downloadedMaterial.path())).toEqual(materialPdf);
  await page.getByRole("button", { name: /^Arquivar anexo\b/ }).click();
  await page.getByRole("dialog", { name: "Confirmação" })
    .getByRole("button", { name: "Arquivar anexo", exact: true }).click();
  await expect(page.getByRole("button", { name: /^Arquivar anexo\b/ })).toHaveCount(0);
  await expect(page.getByRole("button", { name: /^Baixar PDF\b/ })).toBeVisible();
  await page.goto(`/#gerenciar/${materialCourse}`);
  const lessonEditor = page.locator(`.edit-lesson-form[data-id="${materialLesson}"]`);
  await lessonEditor.getByRole("combobox", { name: "Formato do conteúdo", exact: true }).selectOption("markdown");
  await lessonEditor.locator('textarea[name="content"]').fill("# Título de teste\n\n**Trecho em destaque**\n\n```text\n<valor> & texto\n```\n\n[inseguro](javascript:alert%281%29)\n\n<img src=x onerror=alert(1)>");
  await Promise.all([
    page.waitForResponse((r) => r.request().method() === "PUT" && r.url().endsWith(`/lessons/${materialLesson}`) && r.status() === 204),
    lessonEditor.locator('button[type="submit"]').click(),
  ]);
  await expect(lessonEditor.getByRole("combobox", { name: "Formato do conteúdo", exact: true })).toHaveValue("markdown");
  await page.goto(`/#atividade/${materialLesson}`);
  await expect(page.getByRole("heading", { name: "Título de teste", level: 2 })).toBeVisible();
  await expect(page.locator(".lesson-content strong")).toHaveText("Trecho em destaque");
  await expect(page.locator(".lesson-content pre code")).toHaveText("<valor> & texto\n");
  await expect(page.locator(".lesson-content img, .lesson-content script, .lesson-content iframe")).toHaveCount(0);
  await expect(page.getByRole("link", { name: "inseguro", exact: true })).toHaveCount(0);
  await page.goto(materialReturnUrl);
  await openMenuLink(page, "Relatórios");
  await expect(
    page.getByRole("heading", { name: "Relatórios gerenciais" }),
  ).toBeVisible();
  await page.getByRole("link", { name: /perfil e configurações/ }).click();
  await page.getByRole("link", { name: /^Meus dependentes/ }).click();
  await page.getByLabel("Nome do dependente", { exact: true }).fill("Dependente do navegador");
  await page.getByLabel("Vínculo/parentesco (opcional)", { exact: true }).fill("Pessoa da família");
  await page.getByRole("button", { name: "Cadastrar dependente", exact: true }).click();
  await expect(page.getByText("Dependente do navegador", { exact: true })).toBeVisible();
  await page.getByRole("button", { name: /Editar/ }).click();
  await page.getByLabel("Nome do dependente", { exact: true }).fill("Dependente atualizado do navegador");
  await page.getByRole("button", { name: "Salvar dependente", exact: true }).click();
  await expect(page.getByText("Dependente atualizado do navegador", { exact: true })).toBeVisible();
  await page.getByRole("button", { name: /^Arquivar dependente\b/ }).click();
  await page.getByRole("dialog", { name: "Confirmação" })
    .getByRole("button", { name: "Arquivar dependente", exact: true }).click();
  await expect(page.getByRole("button", { name: /Editar/ })).toHaveCount(0);
  await expect(page.getByText("Dependente atualizado do navegador", { exact: true })).toBeVisible();
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= window.innerWidth,
    ),
  ).toBe(true);
});
test("cadastro, login e páginas públicas mantêm validações e conteúdos do protótipo", async ({
  page,
}) => {
  await page.goto("/#cursos");
  await expect(
    page.getByRole("heading", { name: "Você está navegando como convidado" }),
  ).toBeVisible();
  await skipToContent(page);
  await page.goto("/#inicio");
  await expect(page.getByRole("heading", { name: /visitante!/ })).toBeVisible();
  await expect(
    page.getByText("Entre para visualizar seu desempenho."),
  ).toBeVisible();
  await page.goto("/#ajuda");
  await page.getByText("Como emito um certificado?").click();
  await expect(page.getByText(/pelo menos 7 em cada avaliação/)).toBeVisible();
  await page.goto("/#privacidade");
  await expect(page.getByText(/Lei nº 13\.709\/2018/)).toBeVisible();

  await page.goto("/#login");
  await expect(page.getByLabel("Tipo de acesso")).toHaveCount(0);
  await page.getByLabel("E-mail", { exact: true }).fill("teclado@educatech.test");
  await skipToContent(page);
  await expect(page.getByLabel("E-mail", { exact: true })).toHaveValue("teclado@educatech.test");
  await page.getByRole("tab", { name: "Criar conta" }).click();
  await page.getByLabel("Nome completo", { exact: true }).fill("Senha Diferente");
  await page
    .getByLabel("E-mail", { exact: true })
    .fill(`browser-mismatch-${Date.now()}@educatech.test`);
  await page
    .getByLabel("Senha", { exact: true })
    .fill("Browser!TesteSeguro2026");
  await page
    .getByLabel("Confirmar senha", { exact: true })
    .fill("Browser!Diferente2026");
  await page.getByText("Dados pessoais adicionais (opcionais)").click();
  await page.getByLabel("CPF (opcional)").pressSequentially("52998224725");
  await expect(page.getByLabel("CPF (opcional)")).toHaveValue("529.982.247-25");
  await page.getByLabel("Telefone (opcional)").pressSequentially("12999990001");
  await expect(page.getByLabel("Telefone (opcional)")).toHaveValue(
    "(12) 99999-0001",
  );
  await page.getByLabel("CEP (opcional)").pressSequentially("12300000");
  await expect(page.getByLabel("CEP (opcional)")).toHaveValue("12300-000");
  await page.getByRole("button", { name: "Criar minha conta" }).click();
  await expect(page.getByText("As senhas não coincidem.")).toBeVisible();

  // E-mail institucional: vira professor ao confirmar o e-mail, sem aprovação manual.
  const name = "Professora Navegador";
  const email = uniqueEmail("prof", "educatech.edu.br");
  await registerPending(page, name, email, passphrase);
  // Antes de confirmar, o login é recusado e a tela oferece reenviar o link.
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(passphrase);
  await page.getByRole("button", { name: "Entrar na minha conta" }).click();
  await expect(page.getByText(/Confirme seu e-mail pelo link/)).toBeVisible();
  await page
    .getByRole("button", { name: "Reenviar link de confirmação" })
    .click();
  await expect(
    page.getByText(
      "Se houver uma conta aguardando confirmação com este e-mail, enviamos um novo link.",
    ),
  ).toBeVisible();
  await confirmEmail(page, email);
  await signIn(page, email, passphrase);
  await expect(page.locator(".user-chip small")).toHaveText("Professor");
});
test("aluno entra direto no cadastro e confirma o e-mail só para certificados", async ({
  page,
}) => {
  const email = uniqueEmail("lembrete");
  await registerStudent(page, "Aluna Lembrete", email);
  // O sino traz o lembrete de confirmação, que leva ao perfil.
  await page.getByRole("button", { name: /^Notificações, 1 não lida/ }).first().click();
  const panel = page.locator("#notifications");
  await expect(panel.getByText("Confirme seu e-mail")).toBeVisible();
  await panel.getByRole("button", { name: "Fechar notificações" }).click();
  await page.goto("/#perfil");
  const card = page.getByRole("region", { name: "Confirmação de e-mail" });
  await expect(card).toBeVisible();
  await card.getByRole("button", { name: "Reenviar link de confirmação" }).click();
  await expect(
    page.getByText("Se o seu e-mail ainda não foi confirmado, enviamos um novo link."),
  ).toBeVisible();
  await page.goto("/#certificados");
  await expect(
    page.getByRole("region", { name: "Confirme seu e-mail para emitir certificados" }),
  ).toBeVisible();
  // Confirmar com a sessão aberta atualiza o usuário: o aviso some sem novo login.
  await confirmEmail(page, email, true);
  await page.goto("/#perfil");
  await expect(page.getByRole("heading", { name: "Aluna Lembrete", level: 2 })).toBeVisible();
  await expect(page.getByRole("region", { name: "Confirmação de e-mail" })).toHaveCount(0);
});
test("perfil, calendário, avisos, menu e reinício preservam os fluxos originais", async ({
  page,
}) => {
  await signup(page, "Perfil Restaurado");
  await page.getByRole("link", { name: /Perfil Restaurado/ }).click();
  await page.getByRole("link", { name: /Meus dados Dados pessoais/ }).click();
  await page.getByLabel("Cidade (opcional)").fill("São José dos Campos");
  await page.getByRole("button", { name: "Salvar meus dados" }).click();
  // Recarregar antes da resposta cancela o PUT (máquinas lentas, como a do CI): esperar a confirmação da tela.
  await expect(page.getByText("Dados pessoais atualizados.")).toBeVisible();
  await page.reload();
  await expect(page.getByLabel("Cidade (opcional)")).toHaveValue(
    "São José dos Campos",
  );
  const nav = page.getByLabel("Navegação principal");
  await nav.getByRole("link", { name: "Calendário", exact: true }).click();
  await expect(
    page.getByRole("heading", { name: "Calendário", exact: true }),
  ).toBeVisible();
  await page.getByRole("button", { name: "Próximo mês ›" }).click();
  await nav.getByRole("link", { name: "Avisos", exact: true }).click();
  await expect(
    page.getByRole("heading", { name: "Aviso institucional" }),
  ).toBeVisible();
  await openAds(page);
  await completeLesson(page, /Atividade 1: Introdução/);
  await backToCourse(page);
  await page.getByRole("button", { name: "Reiniciar disciplina" }).click();
  await page.getByRole("button", { name: "Reiniciar", exact: true }).click();
  await expect(page.getByText(/Ciclo de estudo 2/)).toBeVisible();
  await expect(page.locator(".activity-row.done")).toHaveCount(0);
  const beforeCancellation = await page.evaluate(async () => {
    const { api } = await import("/api.js?v=1.5");
    return (await api("/me/enrollments"))[0];
  });
  await page.getByRole("button", { name: "Cancelar matrícula", exact: true }).click();
  await page.getByRole("dialog", { name: "Confirmação" })
    .getByRole("button", { name: "Cancelar matrícula", exact: true }).click();
  await expect.poll(() => page.evaluate(async (courseId) => {
    const { api } = await import("/api.js?v=1.5");
    return (await api("/me/enrollments")).some((e) => e.courseId === courseId);
  }, beforeCancellation.courseId)).toBe(false);
  const canceledPerformance = await page.evaluate(async (courseId) => {
    const { api } = await import("/api.js?v=1.5");
    return (await api("/me/performance")).find((e) => e.courseId === courseId);
  }, beforeCancellation.courseId);
  expect(canceledPerformance.cancelledAt).toEqual(expect.any(String));
  await openAds(page);
  await expect(page.getByText(/Ciclo de estudo 2/)).toBeVisible();
  const afterReenrollment = await page.evaluate(async (courseId) => {
    const { api } = await import("/api.js?v=1.5");
    return (await api("/me/enrollments")).find((e) => e.courseId === courseId);
  }, beforeCancellation.courseId);
  expect([afterReenrollment.id, afterReenrollment.learningCycle, afterReenrollment.progress])
    .toEqual([beforeCancellation.id, beforeCancellation.learningCycle, beforeCancellation.progress]);
  await page.getByRole("link", { name: /Perfil Restaurado/ }).click();
  await page.getByRole("link", { name: /Meus dados Dados pessoais/ }).click();
  const [download] = await Promise.all([
    page.waitForEvent("download"),
    page.getByRole("button", { name: "Baixar meus dados", exact: true }).click(),
  ]);
  expect(download.suggestedFilename()).toBe("educatech-meus-dados.json");
  const exported = JSON.parse(await readFile(await download.path(), "utf8"));
  expect(exported.profile.name).toBe("Perfil Restaurado");
  expect(exported.profile.city).toBe("São José dos Campos");
  expect(exported.history.lessonProgress.map((p) => p.learningCycle)).toEqual([1]);
  expect(exported.history.forumPosts).toEqual([]);
  expect(exported.history.enrollmentChanges.map((e) => e.kind)).toEqual(["enrolled", "cancelled", "reactivated"]);
  expect(exported.history.dependents).toEqual([]);
});
test("quiz restaura navegação, rascunho persistente, cronômetro e imagem do original", async ({
  page,
}) => {
  await signup(page, "Quiz Restaurado");
  await openAds(page);
  await expect(
    page.getByRole("button", { name: /Conclua as atividades anteriores/ }),
  ).toBeDisabled();
  await completeLesson(page, /Atividade 1: Introdução/);
  await page.getByRole("link", { name: "Próxima atividade ›" }).click();
  await page.getByRole("button", { name: "Marcar como feita" }).click();
  await expect(page.getByText("Situação: Concluída")).toBeVisible();
  await backToCourse(page);
  await page
    .locator("aside .content-block")
    .filter({
      has: page.getByRole("heading", {
        name: "Quiz de Fixação — Análise de Sistemas",
      }),
    })
    .getByRole("link", { name: "Abrir avaliação" })
    .click();
  await expect(page.locator("#quiz-map button")).toHaveCount(5);
  await page.getByRole("radio").first().check();
  await expect(page.locator("#quiz-save-status")).toHaveText("Resposta salva.");
  await skipToContent(page);
  await expect(page.getByRole("radio").first()).toBeChecked();
  await page.reload();
  await expect(page.getByRole("radio").first()).toBeChecked();
  await expect(page.locator("#quiz-timer")).toHaveText(/\d\d:\d\d/);
  await page
    .getByRole("button", { name: "Ir para questão 3", exact: true })
    .click();
  await expect(page.locator(".quiz-image")).toBeVisible();
  await expect(
    page.getByLabel("Trilha de navegação").getByRole("link", { name: "Disciplinas" }),
  ).toBeVisible();
  const openQuizUrl = page.url();
  await page
    .getByLabel("Navegação principal")
    .getByRole("link", { name: "Início", exact: true })
    .click();
  await expect(page.getByRole("heading", { name: /Quiz!/ })).toBeVisible();
  await expect(page.locator(".performance-card")).toBeVisible();
  await page.emulateMedia({ reducedMotion: "reduce" });
  await mkdir(".local/visual", { recursive: true });
  await page.screenshot({
    path: ".local/visual/restored-dashboard.png",
    animations: "disabled",
    fullPage: true,
  });
  await page.setViewportSize({ width: 390, height: 844 });
  await page.screenshot({
    path: ".local/visual/restored-mobile-width.png",
    animations: "disabled",
    fullPage: true,
  });
  expect(
    await page.evaluate(
      () => document.documentElement.scrollWidth <= window.innerWidth,
    ),
  ).toBe(true);
  await page.goto(openQuizUrl);
  await expect(page.getByRole("radio").first()).toBeChecked();
  const attemptsBeforeCancellation = await page.evaluate(async () => {
    const { api, getSession } = await import("/api.js?v=1.5");
    const [enrollment] = await api("/me/enrollments");
    await api(`/academic/users/${getSession().user.id}/courses/${enrollment.courseId}/enrollment`, { method: "DELETE" });
    return (await api("/me/attempts")).map((a) => a.id);
  });
  await page.getByRole("radio").last().click();
  await expect(page.getByRole("radio")).toHaveCount(0);
  await expect(page.locator("#quiz-timer")).toHaveCount(0);
  expect(await page.evaluate(async () => {
    const { api } = await import("/api.js?v=1.5");
    return (await api("/me/attempts")).map((a) => a.id);
  })).toEqual(attemptsBeforeCancellation);
});
test("recuperação de senha pela interface cria nova senha e tira o token da barra", async ({
  page,
}) => {
  const email = uniqueEmail("recupera");
  await registerStudent(page, "Senha Recuperada", email);
  // O cadastro já abriu a sessão; a recuperação parte da tela de acesso.
  await page.goto("/#login");
  await page.getByRole("link", { name: "Esqueci minha senha" }).click();
  await expect(
    page.getByRole("heading", { name: "Recuperar acesso" }),
  ).toBeVisible();
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByRole("button", { name: "Enviar link" }).click();
  await expect(
    page.getByText(
      "Se o e-mail estiver cadastrado, enviaremos um link para criar uma nova senha. O link vale por 30 minutos.",
    ),
  ).toBeVisible();
  const token = await waitForToken(
    process.env.TEST_MAIL_DIR,
    email,
    "nova-senha",
  );
  await page.goto(`/#nova-senha/${token}`);
  const newPassword = "uma nova frase bem longa para entrar";
  await page.getByLabel("Nova senha", { exact: true }).fill(newPassword);
  await page
    .getByLabel("Confirmar nova senha", { exact: true })
    .fill("outra frase bem longa e diferente");
  await page.getByRole("button", { name: "Salvar nova senha" }).click();
  await expect(page.getByText("As senhas não coincidem.")).toBeVisible();
  await page
    .getByLabel("Confirmar nova senha", { exact: true })
    .fill(newPassword);
  await page.getByRole("button", { name: "Salvar nova senha" }).click();
  await expect(
    page.getByText("Senha alterada. Entre com a nova senha."),
  ).toBeVisible();
  expect(page.url()).not.toContain(token);
  await signIn(page, email, newPassword);
  await expect(page.getByRole("heading", { name: /Senha!/ })).toBeVisible();
});
test("equipe edita questão no banco e aluno recebe a correção comentada", async ({
  page,
}) => {
  const title = `Avaliação do banco ${Date.now()}`;
  await loginAdmin(page);
  const nav = page.getByLabel("Navegação principal");
  await nav.getByText("Gestão", { exact: true }).click();
  await nav.getByRole("link", { name: "Gestão de conteúdo", exact: true }).click();
  const form = page.locator("#assessment-form");
  await form
    .getByRole("combobox", { name: "Disciplina" })
    .selectOption({ label: "Análise e Desenvolvimento de Sistemas" });
  await form.getByLabel("Título da avaliação").fill(title);
  await form.getByLabel("Embaralhar alternativas").check();
  const first = form.locator("[data-question]").nth(0);
  await first
    .getByLabel("Enunciado", { exact: true })
    .fill("Qual prática torna um formulário acessível?");
  await first
    .getByLabel("Alternativa A", { exact: true })
    .fill("Rótulos associados aos campos.");
  await first.getByLabel("Alternativa B", { exact: true }).fill("Somente cores.");
  await first
    .getByLabel(/^Explicação/)
    .fill("Rótulos permitem que leitores de tela anunciem cada campo.");
  await form.getByRole("button", { name: "Adicionar questão" }).click();
  const second = form.locator("[data-question]").nth(1);
  await second
    .getByLabel("Enunciado", { exact: true })
    .fill("Qual princípio protege o estado de um objeto?");
  await second.getByLabel("Alternativa A", { exact: true }).fill("Duplicação.");
  await second
    .getByLabel("Alternativa B", { exact: true })
    .fill("Encapsulamento.");
  await second
    .getByRole("combobox", { name: "Alternativa correta" })
    .selectOption({ label: "B" });
  await form.getByRole("button", { name: "Publicar avaliação" }).click();
  await expect(page.getByText("Avaliação publicada.")).toBeVisible();

  // Banco de questões pela tela da disciplina.
  await nav.getByRole("link", { name: "Disciplinas", exact: true }).click();
  await page
    .getByRole("article")
    .filter({
      has: page.getByRole("heading", {
        name: "Análise e Desenvolvimento de Sistemas",
        exact: true,
      }),
    })
    .getByRole("button", { name: "Ver conteúdo" })
    .click();
  await page
    .locator("aside .content-block")
    .filter({ has: page.getByRole("heading", { name: title }) })
    .getByRole("link", { name: /Banco de questões/ })
    .click();
  await expect(
    page.getByRole("heading", { level: 1, name: title }),
  ).toBeVisible();
  const original = page
    .locator(".bank-question")
    .filter({ hasText: "Qual princípio protege o estado de um objeto?" });
  await expect(original.getByText("Versão 1")).toBeVisible();
  await expect(
    original.locator("li.correct").getByText("Correta"),
  ).toBeVisible();
  await original.getByRole("button", { name: /^Editar/ }).click();
  const editor = original.locator(".question-form");
  await expect(editor.getByText(/cria a versão 2/)).toBeVisible();
  // Os campos já vêm preenchidos com a versão atual.
  await editor
    .locator('textarea[name="edit-prompt"]')
    .fill("Qual princípio da orientação a objetos protege o estado?");
  await editor
    .locator('textarea[name="edit-explanation"]')
    .fill("Encapsulamento esconde o estado interno e expõe operações seguras.");
  await editor.getByRole("button", { name: "Salvar nova versão" }).click();
  const edited = page
    .locator(".bank-question")
    .filter({ hasText: "Qual princípio da orientação a objetos protege" });
  await expect(edited.getByText("Versão 2")).toBeVisible();
  await expect(page.locator(".bank-question")).toHaveCount(2);
  await page.getByRole("button", { name: "Salvar configuração" }).click();
  await expect(page.getByText("Configuração da avaliação salva.")).toBeVisible();

  // Aluno faz a avaliação e vê a correção comentada.
  // A saída da conta fica em "Perfil e configurações" (não há botão Sair na barra do topo).
  await page.getByRole("link", { name: /perfil e configurações/ }).click();
  await page.getByRole("button", { name: "Sair da conta" }).click();
  await page.getByRole("button", { name: "Confirmar saída" }).click();
  await signup(page, "Aluna Revisao");
  await openAds(page);
  await page
    .locator("aside .content-block")
    .filter({ has: page.getByRole("heading", { name: title }) })
    .getByRole("link", { name: "Abrir avaliação" })
    .click();
  await page.getByRole("radio", { name: /Rótulos associados aos campos/ }).check();
  await page.getByRole("button", { name: "Próxima →" }).click();
  await page.getByRole("radio", { name: /Duplicação\./ }).check();
  await page
    .getByRole("button", { name: "Enviar avaliação", exact: true })
    .click();
  await page.getByRole("button", { name: "Confirmar envio" }).click();
  await expect(page.locator(".score")).toContainText("50");
  const review = page.locator(".review-item");
  await expect(review).toHaveCount(2);
  await expect(review.nth(0).locator(".review-status")).toHaveText("✓ Correta");
  await expect(review.nth(0)).toContainText(
    "Rótulos permitem que leitores de tela anunciem cada campo.",
  );
  await expect(review.nth(1).locator(".review-status")).toHaveText(
    "✗ Incorreta",
  );
  await expect(review.nth(1)).toContainText(
    "Qual princípio da orientação a objetos protege o estado?",
  );
  await expect(review.nth(1)).toContainText("Duplicação.");
  await expect(review.nth(1)).toContainText("Encapsulamento.");
  await expect(review.nth(1)).toContainText(
    "Encapsulamento esconde o estado interno e expõe operações seguras.",
  );
});
// Fórum: roda dentro de um teste que já tem sessão, porque o limite real de login (10 por minuto) vale nos testes.
async function useForum(page) {
  await openAds(page);
  await page.getByRole("link", { name: "Fórum da disciplina" }).click();
  await expect(page.getByRole("heading", { name: "Novo tópico" })).toBeVisible();
  const markup = '<img src=x onerror="alert(1)"> dúvida';
  await page.getByLabel("Título", { exact: true }).fill("Dúvida sobre POO");
  await page.getByLabel("Mensagem", { exact: true }).fill(markup);
  await page.getByRole("button", { name: "Publicar tópico" }).click();
  await expect(page.getByRole("heading", { name: "Dúvida sobre POO", level: 1 })).toBeVisible();
  // Exibido como texto: nenhuma imagem criada a partir da mensagem.
  await expect(page.locator(".forum-body").first()).toHaveText(markup);
  await expect(page.locator(".forum-post img")).toHaveCount(0);
  await page.getByLabel("Sua resposta").fill("Complementando a minha dúvida.");
  await page.getByRole("button", { name: "Publicar resposta" }).click();
  await expect(page.locator(".forum-post")).toHaveCount(2);
  await page.getByRole("button", { name: "Editar sua mensagem" }).first().click();
  await page.getByLabel("Editar mensagem").fill("Dúvida corrigida.");
  await page.getByRole("button", { name: "Salvar mensagem" }).click();
  await expect(page.locator(".forum-post").first()).toContainText("Dúvida corrigida.");
  await expect(page.locator(".forum-post").first()).toContainText("(editada)");
  const richReply = "**Resposta em destaque** e [referência](https://example.org).\n\n[inseguro](javascript:alert%281%29) ![imagem](https://example.org/externa.png)";
  await page.getByRole("combobox", { name: "Formato da mensagem", exact: true }).selectOption("markdown");
  await page.getByLabel("Sua resposta").fill(richReply);
  await page.getByRole("button", { name: "Publicar resposta" }).click();
  await expect(page.locator(".forum-post")).toHaveCount(3);
  const richPost = page.locator(".forum-post").last();
  await expect(richPost.locator(".forum-body strong")).toHaveText("Resposta em destaque");
  await expect(richPost.getByRole("link", { name: "referência", exact: true })).toHaveAttribute("href", /^https:\/\/example\.org\/?$/);
  await expect(richPost.getByRole("link", { name: "inseguro", exact: true })).toHaveCount(0);
  await expect(richPost.locator("img, iframe, script")).toHaveCount(0);
  await richPost.getByRole("button", { name: "Editar sua mensagem" }).click();
  const postEditor = page.getByLabel("Editar mensagem").locator("xpath=ancestor::form");
  await expect(postEditor.getByRole("combobox", { name: "Formato da mensagem", exact: true })).toHaveValue("markdown");
  await postEditor.getByRole("combobox", { name: "Formato da mensagem", exact: true }).selectOption("plain");
  await postEditor.getByRole("button", { name: "Salvar mensagem" }).click();
  await expect(richPost.locator(".forum-body")).toHaveText(richReply);
  await expect(richPost.locator(".forum-body strong")).toHaveCount(0);
}
