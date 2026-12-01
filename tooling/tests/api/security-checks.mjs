import assert from "node:assert/strict";
import { createHash, randomUUID } from "node:crypto";
import { waitForMessage, waitForToken } from "../../scripts/mail.mjs";

// Correções da auditoria de segurança: cabeçalhos, limite de autenticação, cadastro sem enumeração,
// limite por conta, sessão de refresh e revalidação do administrador.
export async function checkSecurityHardening({
  request,
  client,
  base,
  admin,
  registerConfirmed,
  mailDir,
}) {
  let checks = 0;
  const check = (actual, expected) => {
    assert.deepEqual(actual, expected);
    checks++;
  };
  const password = "uma frase longa para a auditoria";

  // Cabeçalhos: sem identificação do servidor e com Permissions-Policy.
  const page = await fetch(`${base}/`);
  check(page.headers.get("server"), null);
  check(page.headers.get("permissions-policy")?.includes("camera=()"), true);
  check(page.headers.get("content-security-policy")?.includes("form-action 'self'"), true);

  // O limite vale por rota: grafias diferentes e X-Forwarded-For trocado não abrem cota nova.
  const variants = [
    "/auth/password-reset",
    "/Auth/password-reset",
    "/auth/Password-Reset",
    "/auth/password-reset/",
  ];
  for (let index = 0; index < 11; index++)
    await request(variants[index % variants.length], {
      method: "POST",
      body: { email: `ninguem${index}@educatech.test` },
      headers: { "X-Forwarded-For": `203.0.113.${index + 1}` },
      expected: index < 10 ? 202 : 429,
    });

  // Cadastro com e-mail existente: mesma resposta, aviso ao dono e nenhum texto do atacante no e-mail.
  const email = "auditoria@educatech.test";
  const owner = await registerConfirmed({ name: "Dona da Conta", email, password });
  const since = Date.now();
  const duplicate = (
    await request("/auth/register", {
      method: "POST",
      body: { name: "Acesse golpe exemplo", email, password: `${password} diferente` },
      expected: 202,
    })
  ).data;
  check(duplicate.pending, true);
  const notice = await waitForMessage(mailDir, email, /já está cadastrado[\s\S]*/, { after: since });
  check(notice !== null, true);
  check(notice[0].includes("golpe"), false);
  // A senha original continua valendo.
  const session = (
    await request("/auth/login", { method: "POST", body: { email, password } })
  ).data;

  // Limite por conta: falhas registradas para o e-mail bloqueiam até o login correto.
  const key = createHash("sha256").update(email).digest("hex").toUpperCase();
  await client.query(
    "INSERT INTO saai.login_failures(email_hash) SELECT $1 FROM generate_series(1,20)",
    [key],
  );
  const throttled = (
    await request("/auth/login", { method: "POST", body: { email, password }, expected: 429 })
  ).data;
  check(throttled.code, "account_throttled");
  await client.query("DELETE FROM saai.login_failures WHERE email_hash=$1", [key]);

  // Refresh: o token novo herda o prazo do primeiro; reuso derruba também o access token.
  const rotated = (
    await request("/auth/refresh", {
      method: "POST",
      body: { refreshToken: session.refreshToken },
    })
  ).data;
  const expiries = (
    await client.query(
      "SELECT count(DISTINCT expires_at) AS count FROM saai.refresh_tokens WHERE family_id=(SELECT family_id FROM saai.refresh_tokens r JOIN saai.users u ON u.id=r.user_id WHERE u.email=$1 ORDER BY r.created_at DESC LIMIT 1)",
      [email],
    )
  ).rows[0].count;
  check(Number(expiries), 1);
  await request("/me/enrollments", { token: rotated.accessToken });
  await request("/auth/refresh", {
    method: "POST",
    body: { refreshToken: session.refreshToken },
    expected: 401,
  });
  await request("/me/enrollments", { token: rotated.accessToken, expected: 401 });

  // Administrador rebaixado com JWT ainda válido não altera acessos.
  const formerAdmin = await registerConfirmed({
    name: "Admin Temporario",
    email: "admin-temporario@educatech.test",
    password,
  });
  await client.query(
    "UPDATE saai.users SET role='Admin' WHERE email='admin-temporario@educatech.test'",
  );
  const promoted = (
    await request("/auth/login", {
      method: "POST",
      body: { email: "admin-temporario@educatech.test", password },
    })
  ).data;
  await client.query(
    "UPDATE saai.users SET role='Student' WHERE email='admin-temporario@educatech.test'",
  );
  await request(`/users/${owner.user.id}/access`, {
    method: "PUT",
    token: promoted.accessToken,
    body: { role: "Teacher", active: true },
    expected: 403,
  });
  check(formerAdmin.user.role, "Student");
  // O administrador real continua alterando acessos normalmente.
  await request(`/users/${owner.user.id}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Student", active: true },
    expected: 204,
  });

  // A conta da aplicação não muda perfil diretamente nem cria administradores.
  const asApp = async (sql, params) => {
    await client.query("BEGIN");
    try {
      await client.query("SET LOCAL ROLE educatech_app");
      await client.query(sql, params);
      return null;
    } catch (error) {
      return error.code;
    } finally {
      await client.query("ROLLBACK");
    }
  };
  check(await asApp("UPDATE saai.users SET role='Admin' WHERE email=$1", [email]), "42501");
  check(
    await asApp(
      "INSERT INTO saai.users(name,email,password_hash,role,email_confirmed_at) VALUES('X','x-admin@educatech.test','x','Admin',now())",
    ),
    "P0001",
  );

  // A troca de acesso acima encerrou as sessões da conta: novo login como aluna.
  const student = (
    await request("/auth/login", { method: "POST", body: { email, password } })
  ).data;

  // Limite de tentativas: padrão 3, configurável de 1 a 20, envio vazio recusado no prazo.
  const courseId = (
    await request("/courses", {
      method: "POST",
      token: admin.accessToken,
      body: { title: "Tentativas limitadas", description: "Teste.", published: true, workloadHours: 1 },
      expected: 201,
    })
  ).data.id;
  const questions = [1, 2].map((n) => ({
    prompt: `Pergunta ${n}`,
    options: [
      { text: "Certa", correct: true },
      { text: "Errada", correct: false },
    ],
  }));
  const create = (body) =>
    request(`/courses/${courseId}/assessments`, {
      method: "POST",
      token: admin.accessToken,
      body: { title: "Prova", questions, ...body },
      expected: 201,
    }).then((r) => r.data.id);
  const standard = await create({});
  check(
    (await request(`/assessments/${standard}/questions`, { token: admin.accessToken })).data.maxAttempts,
    3,
  );
  const limited = await create({ maxAttempts: 2 });
  for (const maxAttempts of [0, 21])
    await request(`/assessments/${limited}`, {
      method: "PUT",
      token: admin.accessToken,
      body: { title: "Prova", timeLimitMinutes: 30, drawCount: null, shuffleOptions: false, maxAttempts },
      expected: 400,
    });
  await request(`/courses/${courseId}/enrollments`, {
    method: "POST",
    token: student.accessToken,
    expected: 204,
  });
  const attempt = async (answer) => {
    const quizSession = (
      await request(`/assessments/${limited}/sessions`, { method: "POST", token: student.accessToken })
    ).data;
    const quiz = (await request(`/assessments/${limited}`, { token: student.accessToken })).data;
    const body = (answers) => ({ operationId: randomUUID(), sessionId: quizSession.id, answers });
    await request(`/assessments/${limited}/attempts`, {
      method: "POST",
      token: student.accessToken,
      body: body([]),
      expected: 409,
    });
    const q = quiz.questions[0];
    await request(`/assessments/${limited}/attempts`, {
      method: "POST",
      token: student.accessToken,
      body: body([{ questionId: q.id, optionId: q.options.find((o) => o.text === answer).id }]),
    });
    return quiz;
  };
  check((await attempt("Certa")).attemptsUsed, 0);
  check((await attempt("Errada")).attemptsUsed, 1);
  await request(`/assessments/${limited}/sessions`, {
    method: "POST",
    token: student.accessToken,
    expected: 409,
  });

  // Exportação LGPD: só os dados do próprio titular, com todas as tentativas.
  const exported = (await request("/me/export", { token: student.accessToken })).data;
  check(exported.profile.email, email);
  check(exported.attempts.filter((a) => a.assessmentId === limited).length, 2);
  check(exported.enrollments.some((e) => e.courseId === courseId), true);
  await request("/me/export", { expected: 401 });

  // O perfil (que pode responder "CPF já cadastrado") tem o mesmo limite das rotas de autenticação.
  for (let index = 0; index < 11; index++)
    await request("/me/profile", {
      method: "PUT",
      token: student.accessToken,
      body: { name: "Dona da Conta" },
      expected: index < 10 ? 204 : 429,
    });

  // Exclusão a pedido (LGPD): anonimização imediata, histórico mantido, certificado com o nome.
  const ownerId = owner.user.id;
  await client.query(
    "INSERT INTO saai.user_profiles(user_id,cpf,phone) VALUES($1,'11144477735','11999990000') ON CONFLICT (user_id) DO UPDATE SET cpf=EXCLUDED.cpf,phone=EXCLUDED.phone",
    [ownerId],
  );
  const certificateId = (
    await client.query(
      "INSERT INTO saai.certificates(user_id,course_id,learning_cycle,student_name,course_title,workload_hours) VALUES($1,$2,1,'Dona da Conta','Tentativas limitadas',1) RETURNING id",
      [ownerId, courseId],
    )
  ).rows[0].id;
  await request("/auth/delete-account", {
    method: "POST",
    token: student.accessToken,
    body: { password: "senha errada de propósito" },
    expected: 400,
  });
  await request("/me/export", { token: student.accessToken });
  await request("/auth/delete-account", {
    method: "POST",
    token: student.accessToken,
    body: { password },
    expected: 204,
  });
  const removed = (
    await client.query(
      "SELECT name,email,active,anonymized_at IS NOT NULL AS anonymized,(SELECT count(*) FROM saai.user_profiles WHERE user_id=u.id)::int AS profiles,(SELECT count(*) FROM saai.attempts WHERE user_id=u.id)::int AS attempts FROM saai.users u WHERE id=$1",
      [ownerId],
    )
  ).rows[0];
  check(
    [removed.name, removed.active, removed.anonymized, removed.profiles, removed.attempts],
    ["Conta removida", false, true, 0, 2],
  );
  check(removed.email.endsWith("@anonimo.invalid"), true);
  await request("/me/export", { token: student.accessToken, expected: 401 });
  await request("/auth/login", { method: "POST", body: { email, password }, expected: 401 });
  check((await request(`/certificates/${certificateId}`)).data.studentName, "Dona da Conta");
  // Conta excluída não volta a ser ativada, e o e-mail fica livre para um novo cadastro.
  await request(`/users/${ownerId}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Student", active: true },
    expected: 409,
  });
  const reRegistered = Date.now();
  // O e-mail liberado é uma conta nova de aluno: o cadastro abre sessão (025).
  const reborn = (
    await request("/auth/register", { method: "POST", body: { name: "Nova Conta", email, password } })
  ).data;
  check(reborn.user.id !== ownerId, true);
  const fresh = await waitForToken(mailDir, email, "confirmar", { after: reRegistered });
  await request("/auth/confirm-email", { method: "POST", body: { token: fresh }, expected: 204 });
  const again = (await request("/auth/login", { method: "POST", body: { email, password } })).data;
  check(again.user.id !== ownerId, true);

  // Pela administração: só administrador ativo (o ex-admin, com JWT antigo, é recusado); uma vez só;
  // nunca o último administrador.
  await request(`/users/${again.user.id}/anonymize`, {
    method: "POST",
    token: promoted.accessToken,
    expected: 403,
  });
  await request(`/users/${formerAdmin.user.id}/anonymize`, {
    method: "POST",
    token: admin.accessToken,
    expected: 204,
  });
  await request(`/users/${formerAdmin.user.id}/anonymize`, {
    method: "POST",
    token: admin.accessToken,
    expected: 409,
  });
  await request(`/users/${admin.user.id}/anonymize`, {
    method: "POST",
    token: admin.accessToken,
    expected: 409,
  });
  await client.query("BEGIN");
  try {
    await client.query("UPDATE saai.users SET active=false WHERE role='Admin' AND id<>$1", [
      admin.user.id,
    ]);
    await assert.rejects(
      client.query("CALL saai.sp_anonymize_user($1,$1,'x')", [admin.user.id]),
      /ao menos um administrador/,
    );
    checks++;
  } finally {
    await client.query("ROLLBACK");
  }
  return checks;
}
