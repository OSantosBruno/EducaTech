import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { waitForToken, countMessages } from "../../scripts/mail.mjs";

// V1.4: confirmação de e-mail, recuperação de senha, banco de questões com versionamento,
// sorteio por sessão, correção comentada e desfazer pela fila offline.
export async function checkQuestionBankAndEmail({
  request,
  client,
  admin,
  teacher,
  registerConfirmed,
  mailDir,
}) {
  let checks = 0;
  const check = (actual, expected) => {
    assert.deepEqual(actual, expected);
    checks++;
  };
  const passphrase = "uma frase longa para estudar sempre";
  const count = async (sql, params = []) =>
    Number((await client.query(sql, params)).rows[0].count);

  // ===== E-mail =====
  // Desde a 025, o aluno entra sem confirmar o e-mail; o link continua sendo enviado e vale para os certificados.
  const email = "confirma@educatech.test";
  const registered = (
    await request("/auth/register", {
      method: "POST",
      body: { name: "Confirma Email", email, password: passphrase },
    })
  ).data;
  check(
    ["pending" in registered, typeof registered.accessToken, registered.user.emailConfirmed],
    [false, "string", false],
  );
  const unconfirmed = (
    await request("/auth/login", {
      method: "POST",
      body: { email, password: passphrase },
    })
  ).data;
  check([unconfirmed.user.role, unconfirmed.user.emailConfirmed], ["Student", false]);
  await request("/auth/confirm-email", {
    method: "POST",
    body: { token: "token-que-nao-existe-123456789012345" },
    expected: 400,
  });
  // Reenvio no mesmo minuto não gera outra mensagem; e-mail desconhecido também responde 202.
  const outboxBefore = await count("SELECT count(*) FROM saai.email_outbox");
  await request("/auth/confirm-email/resend", {
    method: "POST",
    body: { email },
    expected: 202,
  });
  await request("/auth/confirm-email/resend", {
    method: "POST",
    body: { email: "ninguem@educatech.test" },
    expected: 202,
  });
  check(await count("SELECT count(*) FROM saai.email_outbox"), outboxBefore);
  const token = await waitForToken(mailDir, email, "confirmar");
  check(await countMessages(mailDir, email), 1);
  // Endereço e token não ficam na fila nem na auditoria; só o hash do token é guardado.
  check(
    await count("SELECT count(*) FROM saai.email_tokens WHERE token_hash=$1", [token]),
    0,
  );
  check(
    await count(
      "SELECT count(*) FROM saai.audit_log WHERE table_name IN ('email_tokens','email_outbox') OR new_data::text LIKE '%' || $1 || '%'",
      [token],
    ),
    0,
  );
  await request("/auth/confirm-email", {
    method: "POST",
    body: { token },
    expected: 204,
  });
  await request("/auth/confirm-email", {
    method: "POST",
    body: { token },
    expected: 400,
  });
  const confirmed = (
    await request("/auth/login", {
      method: "POST",
      body: { email, password: passphrase },
    })
  ).data;

  // Link expirado é recusado.
  const late = "expirado@educatech.test";
  await request("/auth/register", {
    method: "POST",
    body: { name: "Link Expirado", email: late, password: passphrase },
    expected: 200,
  });
  const lateToken = await waitForToken(mailDir, late, "confirmar");
  await client.query(
    "UPDATE saai.email_tokens t SET created_at=now()-interval '2 days',expires_at=now()-interval '1 day' FROM saai.users u WHERE u.id=t.user_id AND u.email=$1",
    [late],
  );
  await request("/auth/confirm-email", {
    method: "POST",
    body: { token: lateToken },
    expected: 400,
  });

  // Recuperação de senha: resposta igual para e-mail existente ou não.
  await request("/auth/password-reset", {
    method: "POST",
    body: { email: "ninguem@educatech.test" },
    expected: 202,
  });
  const resetStart = Date.now();
  await request("/auth/password-reset", {
    method: "POST",
    body: { email },
    expected: 202,
  });
  const resetToken = await waitForToken(mailDir, email, "nova-senha", {
    after: resetStart - 1000,
  });
  await request("/auth/password-reset/confirm", {
    method: "POST",
    body: { token: resetToken, password: "curta" },
    expected: 400,
  });
  const newPassword = "outra frase longa e bem diferente";
  await request("/auth/password-reset/confirm", {
    method: "POST",
    body: { token: resetToken, password: newPassword },
    expected: 204,
  });
  await request("/auth/password-reset/confirm", {
    method: "POST",
    body: { token: resetToken, password: newPassword },
    expected: 400,
  });
  await request("/auth/refresh", {
    method: "POST",
    body: { refreshToken: confirmed.refreshToken },
    expected: 401,
  });
  await request("/auth/login", {
    method: "POST",
    body: { email, password: passphrase },
    expected: 401,
  });

  // ===== Banco de questões =====
  const courseId = (
    await request("/courses", {
      method: "POST",
      token: admin.accessToken,
      body: {
        title: "Banco de questões V1.4",
        description: "Disciplina de teste do sorteio.",
        published: true,
        workloadHours: 2,
      },
      expected: 201,
    })
  ).data.id;
  const lessonId = (
    await request(`/courses/${courseId}/lessons`, {
      method: "POST",
      token: admin.accessToken,
      body: {
        moduleId: null,
        moduleTitle: "Unidade",
        title: "Leitura",
        content: "Conteúdo.",
        position: 1,
      },
      expected: 201,
    })
  ).data.id;
  const questions = Array.from({ length: 10 }, (_, i) => ({
    prompt: `Questão ${i + 1}`,
    explanation: `A alternativa certa da questão ${i + 1} é a A.`,
    options: [
      { text: `Certa ${i + 1}`, correct: true },
      { text: `Errada ${i + 1}`, correct: false },
    ],
  }));
  await request(`/courses/${courseId}/assessments`, {
    method: "POST",
    token: admin.accessToken,
    body: { title: "Sorteio maior", questions: questions.slice(0, 3), drawCount: 4 },
    expected: 400,
  });
  const assessmentId = (
    await request(`/courses/${courseId}/assessments`, {
      method: "POST",
      token: admin.accessToken,
      body: { title: "Prova sorteada", questions, drawCount: 5, timeLimitMinutes: 20 },
      expected: 201,
    })
  ).data.id;
  const bank = () =>
    request(`/assessments/${assessmentId}/questions`, { token: admin.accessToken }).then(
      (r) => r.data,
    );
  const initial = await bank();
  check([initial.questions.length, initial.drawCount], [10, 5]);
  check(
    initial.questions.every((q) => q.options.filter((o) => o.correct).length === 1),
    true,
  );
  await request(`/assessments/${assessmentId}/questions`, {
    token: teacher.accessToken,
    expected: 403,
  });
  const configure = (body, expected = 204) =>
    request(`/assessments/${assessmentId}`, {
      method: "PUT",
      token: admin.accessToken,
      body: { title: "Prova sorteada", timeLimitMinutes: 20, shuffleOptions: false, ...body },
      expected,
    });
  await configure({ drawCount: 11 }, 409);
  await configure({ drawCount: 10 });
  await request(`/questions/${initial.questions[0].id}`, {
    method: "DELETE",
    token: admin.accessToken,
    expected: 409,
  });
  await configure({ drawCount: 5, shuffleOptions: true });

  // Três alunos: cada sessão recebe 5 questões distintas do banco, e os conjuntos variam.
  const students = [];
  for (const name of ["Ana", "Bia", "Caio"])
    students.push(
      await registerConfirmed({
        name: `${name} Sorteio`,
        email: `${name.toLowerCase()}.sorteio@educatech.test`,
        password: passphrase,
      }),
    );
  const sets = [];
  for (const s of students) {
    await request(`/courses/${courseId}/enrollments`, {
      method: "POST",
      token: s.accessToken,
      expected: 204,
    });
    check(
      (await request(`/assessments/${assessmentId}`, { token: s.accessToken })).data
        .questions.length,
      0,
    );
    const session = (
      await request(`/assessments/${assessmentId}/sessions`, {
        method: "POST",
        token: s.accessToken,
      })
    ).data;
    const quiz = (await request(`/assessments/${assessmentId}`, { token: s.accessToken }))
      .data;
    check(new Set(quiz.questions.map((q) => q.id)).size, 5);
    check(JSON.stringify(quiz).includes("correct"), false);
    sets.push({ session, quiz, token: s.accessToken });
  }
  check(
    new Set(sets.map((s) => s.quiz.questions.map((q) => q.id).sort().join())).size > 1,
    true,
  );
  check(
    (
      await request(`/courses/${courseId}/assessments`, { token: sets[0].token })
    ).data[0].questions,
    5,
  );

  // Só questões sorteadas: rascunho e envio de outra questão são recusados.
  const [first, second] = sets;
  const drawn = new Set(first.quiz.questions.map((q) => q.id));
  const outside = initial.questions.find((q) => !drawn.has(q.id));
  await request(`/assessment-sessions/${first.session.id}/answers`, {
    method: "PUT",
    token: first.token,
    body: { answers: [{ questionId: outside.id, optionId: outside.options[0].id }] },
    expected: 409,
  });
  await request(`/assessments/${assessmentId}/attempts`, {
    method: "POST",
    token: first.token,
    body: {
      operationId: randomUUID(),
      sessionId: first.session.id,
      answers: [{ questionId: outside.id, optionId: outside.options[0].id }],
    },
    expected: 409,
  });

  // Envio: nota calculada só com as sorteadas e correção comentada depois do envio.
  const correctOf = (id) =>
    initial.questions.find((q) => q.id === id).options.find((o) => o.correct).id;
  const answered = first.quiz.questions.slice(0, 4).map((q) => ({
    questionId: q.id,
    optionId: correctOf(q.id),
  }));
  const attempt = (
    await request(`/assessments/${assessmentId}/attempts`, {
      method: "POST",
      token: first.token,
      body: { operationId: randomUUID(), sessionId: first.session.id, answers: answered },
    })
  ).data;
  check(attempt.score, 80);
  check(attempt.review.length, 5);
  check(attempt.review.filter((r) => r.correct).length, 4);
  check(attempt.review.find((r) => r.selectedOptionId === null).correct, false);
  check(attempt.review.every((r) => r.explanation?.startsWith("A alternativa certa")), true);

  // Editar cria uma nova versão; nota antiga e sessão aberta continuam com a versão sorteada.
  const edited = first.quiz.questions[0].id;
  await request(`/questions/${edited}`, {
    method: "PUT",
    token: admin.accessToken,
    body: {
      prompt: "Questão revisada",
      explanation: "Explicação revisada.",
      options: [
        { text: "Nova errada", correct: false },
        { text: "Nova certa", correct: true },
      ],
    },
    expected: 204,
  });
  await request(`/questions/${edited}`, {
    method: "PUT",
    token: admin.accessToken,
    body: { prompt: "Duas corretas", options: [{ text: "A", correct: true }, { text: "B", correct: true }] },
    expected: 400,
  });
  const after = await bank();
  const successor = after.questions.find((q) => q.prompt === "Questão revisada");
  check([after.questions.length, successor.version, after.questions.some((q) => q.id === edited)], [10, 2, false]);
  check(
    Number((await client.query("SELECT score FROM saai.attempts WHERE id=$1", [attempt.id])).rows[0].score),
    80,
  );
  await assert.rejects(
    client.query("UPDATE saai.questions SET prompt='alterada' WHERE id=$1", [successor.id]),
    /nova versão/,
  );
  await assert.rejects(
    client.query("DELETE FROM saai.question_options WHERE question_id=$1", [successor.id]),
    /imutável/,
  );
  checks += 2;
  const secondQuiz = (
    await request(`/assessments/${assessmentId}`, { token: second.token })
  ).data;
  check(
    secondQuiz.questions.map((q) => q.id).sort(),
    second.quiz.questions.map((q) => q.id).sort(),
  );
  const secondAttempt = (
    await request(`/assessments/${assessmentId}/attempts`, {
      method: "POST",
      token: second.token,
      body: {
        operationId: randomUUID(),
        sessionId: second.session.id,
        answers: second.quiz.questions.map((q) => ({
          questionId: q.id,
          optionId: correctOf(q.id),
        })),
      },
    })
  ).data;
  check(secondAttempt.score, 100);

  // ===== Desfazer pela fila offline (aluno sem tentativa, para não emitir certificado) =====
  const third = sets[2];
  const sync = (operations) =>
    request("/sync", { method: "POST", token: third.token, body: { operations } }).then(
      (r) => r.data.results,
    );
  check((await sync([{ operationId: randomUUID(), lessonId, learningCycle: 1 }]))[0].success, true);
  const undo = { operationId: randomUUID(), lessonId, learningCycle: 1, kind: "undo" };
  check((await sync([undo]))[0].success, true);
  check((await sync([undo]))[0].success, true);
  check(
    (await request(`/lessons/${lessonId}`, { token: third.token })).data.completed,
    false,
  );
  check(
    (await sync([{ operationId: randomUUID(), lessonId, learningCycle: 1, kind: "apagar" }]))[0]
      .success,
    false,
  );
  return checks;
}
