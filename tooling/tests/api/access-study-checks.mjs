import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

// V1.3/V1.4: perfil pelo domínio do e-mail, aprovação das contas pendentes da V1.3, política de senha,
// tela própria da atividade e desfazer conclusão.
export async function checkAccessAndStudyFlow({
  request,
  client,
  admin,
  teacher,
  registerConfirmed,
}) {
  let checks = 0;
  const check = (actual, expected) => {
    assert.deepEqual(actual, expected);
    checks++;
  };
  const passphrase = "minha casa fica perto do rio azul";
  const register = (body, expected) =>
    request("/auth/register", { method: "POST", body, expected });
  const login = (email, password, expected = 200) =>
    request("/auth/login", {
      method: "POST",
      body: { email, password },
      expected,
    });

  // Senha: tamanho mínimo, senhas comuns e senhas baseadas no contexto são recusadas.
  await register(
    { name: "Senha Curta", email: "curta@educatech.test", password: "curta123456789" },
    400,
  );
  await register(
    { name: "Senha Comum", email: "comum@educatech.test", password: "Password Password" },
    400,
  );
  await register(
    { name: "Contexto", email: "contexto@educatech.test", password: "educatech contexto 1" },
    400,
  );

  // Domínio de aluno, com maiúsculas e espaços nas pontas: perfil aluno depois da confirmação.
  const student = await registerConfirmed({
    name: "Aluna Domínio",
    email: "  Aluna.Dominio@Aluno.EducaTech.edu.br ",
    password: passphrase,
  });
  check(student.user.role, "Student");
  check(student.user.email, "aluna.dominio@aluno.educatech.edu.br");

  // Domínio institucional (V1.4): professor sem disciplinas depois de confirmar o e-mail.
  const professor = await registerConfirmed({
    name: "Professora Domínio",
    email: "professora@educatech.edu.br",
    password: passphrase,
  });
  check([professor.user.role, professor.user.pending], ["Teacher", false]);
  check(
    (
      await request(`/teachers/${professor.user.id}/courses`, {
        token: professor.accessToken,
      })
    ).data,
    [],
  );

  // Contas pendentes criadas na V1.3 continuam dependendo da aprovação do administrador.
  await client.query(
    "UPDATE saai.users SET active=false,pending_approval=true WHERE id=$1",
    [professor.user.id],
  );
  await login("professora@educatech.edu.br", "senha errada qualquer", 401);
  await login("professora@educatech.edu.br", passphrase, 403);
  const listed = (await request("/users", { token: admin.accessToken })).data;
  check([listed[0].id, listed[0].pending], [professor.user.id, true]);

  // Ativar a conta pendente equivale a aprová-la; o perfil promovido não é recalculado pelo domínio.
  await request(`/users/${professor.user.id}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Teacher", active: true },
    expected: 204,
  });
  const approved = (await login("PROFESSORA@educatech.edu.br", passphrase)).data;
  check([approved.user.role, approved.user.pending], ["Teacher", false]);
  await request(`/users/${professor.user.id}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Coordinator", active: true },
    expected: 204,
  });
  check(
    (await login("professora@educatech.edu.br", passphrase)).data.user.role,
    "Coordinator",
  );

  // Lista de domínios: somente administrador; perfil limitado a aluno ou professor.
  await request("/admin/email-domains", {
    token: teacher.accessToken,
    expected: 403,
  });
  const domains = (
    await request("/admin/email-domains", { token: admin.accessToken })
  ).data;
  check(domains, [
    { domain: "aluno.educatech.edu.br", role: "Student" },
    { domain: "educatech.edu.br", role: "Teacher" },
  ]);
  const saveDomains = (body, expected = 200) =>
    request("/admin/email-domains", {
      method: "PUT",
      token: admin.accessToken,
      body,
      expected,
    });
  await saveDomains([...domains, { domain: "parceiro.edu.br", role: "Admin" }], 400);
  await saveDomains([{ domain: "não é domínio", role: "Teacher" }], 400);
  await saveDomains([...domains, { domain: "Educatech.edu.br", role: "Student" }], 400);
  const saved = (
    await saveDomains([...domains, { domain: " Parceiro.EDU.br ", role: "Teacher" }])
  ).data;
  check(
    saved.map((d) => d.domain),
    ["aluno.educatech.edu.br", "educatech.edu.br", "parceiro.edu.br"],
  );
  await register(
    { name: "Parceiro Docente", email: "docente@parceiro.edu.br", password: passphrase },
    202,
  );
  check(
    (
      await client.query(
        "SELECT role FROM saai.users WHERE email='docente@parceiro.edu.br'",
      )
    ).rows[0].role,
    "Teacher",
  );
  check((await saveDomains(domains)).data, domains);
  check(
    Number(
      (
        await client.query(
          "SELECT count(*) FROM saai.audit_log WHERE table_name='email_domains' AND action='DELETE'",
        )
      ).rows[0].count,
    ),
    1,
  );

  // Disciplina sequencial própria para a tela da atividade e o desfazer.
  const courseId = (
    await request("/courses", {
      method: "POST",
      token: admin.accessToken,
      body: {
        title: "Fluxo de estudo V1.3",
        description: "Disciplina de teste da tela de atividade.",
        published: true,
        sequential: true,
        workloadHours: 4,
      },
      expected: 201,
    })
  ).data.id;
  const addLesson = async (title, position, moduleId = null) =>
    (
      await request(`/courses/${courseId}/lessons`, {
        method: "POST",
        token: admin.accessToken,
        body: {
          moduleId,
          moduleTitle: "Unidade única",
          title,
          content: `Conteúdo de ${title}.`,
          position,
        },
        expected: 201,
      })
    ).data.id;
  const first = await addLesson("Primeira atividade", 1);
  const moduleId = (
    await request(`/courses/${courseId}/lessons`, { token: admin.accessToken })
  ).data[0].moduleId;
  const second = await addLesson("Segunda atividade", 2, moduleId);
  const third = await addLesson("Terceira atividade", 3, moduleId);
  const token = student.accessToken;
  await request(`/lessons/${first}`, { token, expected: 403 });
  await request(`/courses/${courseId}/enrollments`, {
    method: "POST",
    token,
    expected: 204,
  });
  const lesson = (id) => request(`/lessons/${id}`, { token }).then((r) => r.data);
  const opening = await lesson(first);
  check(
    [opening.courseTitle, opening.previousId, opening.nextId, opening.available, opening.content],
    ["Fluxo de estudo V1.3", null, second, true, "Conteúdo de Primeira atividade."],
  );
  const locked = await lesson(second);
  check([locked.available, locked.content, locked.previousId, locked.nextId], [false, "", first, third]);
  check((await lesson(third)).nextId, null);
  await request(`/lessons/${first}`, { token: teacher.accessToken, expected: 403 });
  await request(`/lessons/${randomUUID()}`, { token, expected: 404 });

  const complete = (lessonId, operationId = randomUUID()) =>
    request("/sync", {
      method: "POST",
      token,
      body: { operations: [{ operationId, lessonId, learningCycle: 1 }] },
    }).then((r) => r.data.results[0]);
  const undo = (id, expected = 204) =>
    request(`/lessons/${id}/completion`, { method: "DELETE", token, expected });
  check((await complete(first)).success, true);
  const secondOperation = randomUUID();
  check((await complete(second, secondOperation)).success, true);

  // Sequencial: só a última atividade concluída pode ser desfeita.
  const blocked = await lesson(first);
  check([blocked.completed, blocked.canUndo], [true, false]);
  assert.match(blocked.undoBlockedReason, /desmarque antes/);
  checks++;
  await undo(first, 409);
  check((await lesson(second)).canUndo, true);
  await undo(second);
  check((await lesson(second)).completed, false);
  await undo(second); // Nada a desfazer: resposta idempotente.
  check(
    Number(
      (
        await client.query(
          "SELECT count(*) FROM saai.lesson_completion_reversals WHERE lesson_id=$1",
          [second],
        )
      ).rows[0].count,
    ),
    1,
  );
  // Reenviar a operação antiga não refaz a conclusão desfeita.
  check((await complete(second, secondOperation)).success, true);
  check((await lesson(second)).completed, false);
  check((await complete(second)).success, true);
  await request(`/lessons/${second}/completion`, {
    method: "DELETE",
    token: admin.accessToken,
    expected: 403,
  });

  // Com o certificado emitido, a conclusão não pode ser desfeita por nenhum caminho.
  check((await complete(third)).success, true);
  check(
    (await request("/me/certificates", { token })).data.some(
      (c) => c.courseTitle === "Fluxo de estudo V1.3",
    ),
    true,
  );
  const certified = await lesson(third);
  check(certified.canUndo, false);
  assert.match(certified.undoBlockedReason, /certificado/);
  checks++;
  await undo(third, 409);
  await assert.rejects(
    client.query(
      "DELETE FROM saai.lesson_progress WHERE lesson_id=$1",
      [third],
    ),
    /certificado/,
  );
  checks++;

  // Atividade arquivada não abre pela tela própria.
  await request(`/lessons/${third}`, {
    method: "DELETE",
    token: admin.accessToken,
    expected: 204,
  });
  await request(`/lessons/${third}`, { token, expected: 404 });
  check((await lesson(second)).nextId, null);
  return checks;
}
