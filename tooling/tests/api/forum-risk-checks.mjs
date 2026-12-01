import assert from "node:assert/strict";

// V1.5: fórum por disciplina (participação, edição em 15 min, ocultação pelo autor e pela equipe, nada apagado)
// e indicadores de risco (somente equipe da disciplina, pontuação explicada).
export async function checkForumAndRisk({ request, client, admin, teacher, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => {
    assert.deepEqual(actual, expected);
    checks++;
  };
  const password = "uma frase longa para o forum da turma";
  const courseId = (
    await request("/courses", {
      method: "POST",
      token: admin.accessToken,
      body: { title: "Fórum e risco", description: "Disciplina de teste da V1.5.", published: true, workloadHours: 4 },
      expected: 201,
    })
  ).data.id;
  for (let position = 1; position <= 4; position++)
    await request(`/courses/${courseId}/lessons`, {
      method: "POST",
      token: admin.accessToken,
      body: { moduleId: null, moduleTitle: "Unidade", title: `Atividade ${position}`, content: "Conteúdo.", position },
      expected: 201,
    });
  const students = [];
  for (const name of ["Ana", "Bia", "Caio"])
    students.push(
      await registerConfirmed({ name: `${name} Forum`, email: `${name.toLowerCase()}.forum@educatech.test`, password }),
    );
  const [first, second, outsider] = students;
  // Fixture histórica desde a criação; a matrícula não permite reescrever sua data.
  await client.query(
    "INSERT INTO saai.enrollments(user_id,course_id,enrolled_at) VALUES($1,$2,now()-interval '20 days')",
    [first.user.id, courseId],
  );
  for (const s of [first, second])
    await request(`/courses/${courseId}/enrollments`, { method: "POST", token: s.accessToken, expected: 204 });

  // ===== Fórum =====
  // Quem não é matriculado nem da equipe da disciplina não participa (professor sem vínculo incluído).
  for (const token of [outsider.accessToken, teacher.accessToken])
    await request(`/courses/${courseId}/forum`, { token, expected: 403 });
  await request(`/courses/${courseId}/forum`, {
    method: "POST",
    token: outsider.accessToken,
    body: { title: "Intruso", body: "Não deveria entrar." },
    expected: 403,
  });
  await request(`/courses/${courseId}/forum`, {
    method: "POST",
    token: first.accessToken,
    body: { title: "   ", body: "Sem título." },
    expected: 400,
  });
  const topicId = (
    await request(`/courses/${courseId}/forum`, {
      method: "POST",
      token: first.accessToken,
      body: { title: "Dúvida na unidade 1", body: "Alguém entendeu a atividade 2? <script>alert(1)</script>" },
      expected: 201,
    })
  ).data.id;
  const replyId = (
    await request(`/forum/topics/${topicId}/posts`, {
      method: "POST",
      token: second.accessToken,
      body: { body: "Entendi sim, posso explicar." },
      expected: 201,
    })
  ).data.id;
  const topic = (token) => request(`/forum/topics/${topicId}`, { token }).then((r) => r.data);
  let view = await topic(first.accessToken);
  const opening = view.posts[0];
  // O texto volta exatamente como foi escrito; quem exibe é que escapa.
  check(opening.body.includes("<script>"), true);
  check(view.posts.map((p) => [p.mine, p.canEdit, p.canHide]), [
    [true, true, true],
    [false, false, false],
  ]);
  check(view.canModerate, false);
  check(
    (await request(`/courses/${courseId}/forum`, { token: second.accessToken })).data.map((t) => [t.title, t.replies]),
    [["Dúvida na unidade 1", 1]],
  );

  // Edição: só o autor, em até 15 minutos; o texto anterior fica guardado.
  await request(`/forum/posts/${opening.id}`, {
    method: "PUT",
    token: second.accessToken,
    body: { body: "Editando a mensagem de outra pessoa." },
    expected: 403,
  });
  await request(`/forum/posts/${opening.id}`, {
    method: "PUT",
    token: first.accessToken,
    body: { body: "Alguém entendeu a atividade 2?" },
    expected: 204,
  });
  check(
    Number((await client.query("SELECT count(*) FROM saai.forum_post_revisions WHERE post_id=$1", [opening.id])).rows[0].count),
    1,
  );
  await client.query("UPDATE saai.forum_posts SET created_at=created_at-interval '20 minutes' WHERE id=$1", [opening.id]);
  await request(`/forum/posts/${opening.id}`, {
    method: "PUT",
    token: first.accessToken,
    body: { body: "Tarde demais." },
    expected: 409,
  });

  // Ocultar: colega não pode; equipe precisa de motivo; autor oculta o que é seu sem motivo.
  await request(`/forum/posts/${opening.id}/hide`, { method: "POST", token: second.accessToken, body: {}, expected: 403 });
  await request(`/forum/posts/${replyId}/hide`, { method: "POST", token: admin.accessToken, body: {}, expected: 409 });
  await request(`/forum/posts/${replyId}/hide`, {
    method: "POST",
    token: admin.accessToken,
    body: { reason: "Fora do tema da disciplina." },
    expected: 204,
  });
  await request(`/forum/posts/${opening.id}/hide`, { method: "POST", token: first.accessToken, body: {}, expected: 204 });
  view = await topic(first.accessToken);
  check(
    view.posts.map((p) => [p.hidden, p.hiddenByAuthor, p.hiddenReason, p.body === null]),
    [
      [true, true, null, false],
      [true, false, "Fora do tema da disciplina.", true],
    ],
  );
  check((await topic(admin.accessToken)).posts[1].body, "Entendi sim, posso explicar.");

  // Tópico oculto pela equipe some para os alunos e não aceita respostas; a equipe ainda o vê.
  await request(`/forum/topics/${topicId}/hide`, {
    method: "POST",
    token: admin.accessToken,
    body: { reason: "Tópico duplicado." },
    expected: 204,
  });
  await request(`/forum/topics/${topicId}`, { token: first.accessToken, expected: 404 });
  check((await request(`/courses/${courseId}/forum`, { token: first.accessToken })).data.length, 0);
  check((await request(`/courses/${courseId}/forum`, { token: admin.accessToken })).data[0].hidden, true);
  await request(`/forum/topics/${topicId}/posts`, {
    method: "POST",
    token: second.accessToken,
    body: { body: "Ainda dá para responder?" },
    expected: 409,
  });

  // Nada é apagado, e a conta da aplicação não escreve direto nas tabelas.
  await assert.rejects(client.query("DELETE FROM saai.forum_posts WHERE id=$1", [replyId]), /imutável/);
  checks++;
  await client.query("BEGIN");
  try {
    await client.query("SET LOCAL ROLE educatech_app");
    await assert.rejects(
      client.query("UPDATE saai.forum_posts SET hidden_at=NULL,hidden_by=NULL WHERE id=$1", [replyId]),
      /permission denied/,
    );
    checks++;
  } finally {
    await client.query("ROLLBACK");
  }

  // ===== Indicadores de risco =====
  // Ana: matriculada há 20 dias, sem nenhuma atividade. Bia: matrícula recente, nota 4,0 e frequência de 60%.
  await client.query(
    "INSERT INTO saai.academic_adjustments(user_id,course_id,actor_id,score,attendance,reason) VALUES($1,$2,$3,40,60,'Lançamento de teste')",
    [second.user.id, courseId, admin.user.id],
  );
  const risk = (await request(`/courses/${courseId}/risk`, { token: admin.accessToken })).data;
  check(
    risk.map((r) => [r.studentName, r.points, r.level, r.reasons.length]),
    [
      ["Ana Forum", 60, "high", 2],
      ["Bia Forum", 40, "medium", 2],
    ],
  );
  check(risk[1].grade, 4);
  check(risk[0].reasons[0], "20 dias sem atividade.");
  // Só a equipe com vínculo na disciplina vê os indicadores.
  await request(`/courses/${courseId}/risk`, { token: first.accessToken, expected: 403 });
  await request(`/courses/${courseId}/risk`, { token: teacher.accessToken, expected: 403 });
  return checks;
}
