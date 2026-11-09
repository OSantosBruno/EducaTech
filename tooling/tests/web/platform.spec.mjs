import { test, expect } from "@playwright/test";
import { mkdir } from "node:fs/promises";
import { waitForToken } from "../../scripts/mail.mjs";

const passphrase = "minha casa fica perto do rio azul";
const studentPassword = "Browser!TesteSeguro2026";
// Endereços curtos: o cabeçalho To: do .eml não pode ser quebrado em duas linhas para o leitor de e-mails de teste.
const uniqueEmail = (prefix = "browser", domain = "educatech.test") =>
  `${prefix}-${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}@${domain}`;
// Cadastro pela interface: a API sempre responde 202 e envia o link de confirmação.
async function register(page, name, email, password = studentPassword) {
  await page.goto("/#login");
  await page.getByRole("tab", { name: "Criar conta" }).click();
  await page.getByLabel("Nome completo", { exact: true }).fill(name);
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByLabel("Confirmar senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Criar minha conta" }).click();
  await expect(
    page.getByText(/Enviamos um link de confirmação para o seu e-mail/),
  ).toBeVisible();
  await expect(page.getByRole("tab", { name: "Entrar" })).toHaveAttribute(
    "aria-selected",
    "true",
  );
}
// Abre o link do e-mail gravado pela API; o token sai da barra de endereço.
async function confirmEmail(page, email) {
  const token = await waitForToken(process.env.TEST_MAIL_DIR, email, "confirmar");
  await page.goto(`/#confirmar/${token}`);
  await expect(
    page.getByText("E-mail confirmado! Agora você já pode entrar."),
  ).toBeVisible();
  expect(page.url()).not.toContain(token);
  await page.getByRole("button", { name: "Ir para o login" }).click();
}
async function signIn(page, email, password) {
  await page.getByLabel("E-mail", { exact: true }).fill(email);
  await page.getByLabel("Senha", { exact: true }).fill(password);
  await page.getByRole("button", { name: "Entrar na minha conta" }).click();
  await expect(
    page.getByRole("link", { name: /perfil e configurações/ }),
  ).toBeVisible();
}
async function signup(page, name = "Aluno Navegador") {
  const email = uniqueEmail();
  await register(page, name, email);
  await confirmEmail(page, email);
  await signIn(page, email, studentPassword);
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
  await openMenuLink(page, "Relatórios");
  await expect(
    page.getByRole("heading", { name: "Relatórios gerenciais" }),
  ).toBeVisible();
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
  await register(page, name, email, passphrase);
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
});
test("recuperação de senha pela interface cria nova senha e tira o token da barra", async ({
  page,
}) => {
  const email = uniqueEmail("recupera");
  await register(page, "Senha Recuperada", email);
  await confirmEmail(page, email);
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
}
