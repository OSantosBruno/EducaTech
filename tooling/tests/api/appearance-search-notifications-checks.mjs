import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

// V1.5: aparência da disciplina (cor e ícone), busca global, notificações internas, visão geral da equipe e
// exportação LGPD com as notificações. Tudo contra o banco real, pela API e conferido no SQL.
export async function checkAppearanceSearchNotifications({ request, client, admin, teacher, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => {
    assert.deepEqual(actual, expected);
    checks++;
  };
  const rejects = async (promise, pattern) => {
    await assert.rejects(promise, pattern);
    checks++;
  };
  // Executa como a conta da aplicação, sempre desfazendo ao final.
  const asApp = async (sql, params) => {
    await client.query("BEGIN");
    try {
      await client.query("SET LOCAL ROLE educatech_app");
      await rejects(client.query(sql, params), /permission denied/);
    } finally {
      await client.query("ROLLBACK");
    }
  };
  const password = "uma frase longa para os recursos do terceiro marco";
  const course = (id) =>
    request("/courses", { token: admin.accessToken }).then((r) => r.data.find((c) => c.id === id));
  const createCourse = async (body, expected = 201) =>
    (await request("/courses", { method: "POST", token: admin.accessToken, body, expected })).data?.id;
  const addLesson = async (courseId, title, position) =>
    (
      await request(`/courses/${courseId}/lessons`, {
        method: "POST",
        token: admin.accessToken,
        body: { moduleId: null, moduleTitle: "Unidade", title, content: "Conteúdo.", position },
        expected: 201,
      })
    ).data.id;

  // ===== Aparência da disciplina =====
  // Disciplinas que já existiam ganharam cores distintas (ordem do título) e ícone pela palavra-chave.
  const seeded = (
    await client.query(
      "SELECT color,icon FROM saai.courses WHERE id::text LIKE '10000000-0000-0000-0000-00000000000_' ORDER BY id",
    )
  ).rows;
  check(
    seeded.map((r) => [r.color, r.icon]),
    [
      ["violet", "code-xml"],
      ["indigo", "cpu"],
      ["blue", "palette"],
      ["green", "network"],
      ["teal", "cpu"],
    ],
  );
  check((await course("10000000-0000-0000-0000-000000000003")).icon, "palette");

  const plainId = await createCourse({ title: "V1.5 cor padrão", description: "Sem aparência informada.", published: true });
  check(
    [(await course(plainId)).color, (await course(plainId)).icon],
    ["violet", "book-open"],
  );
  await createCourse({ title: "V1.5 cor inválida", description: "Teste.", published: true, color: "pink" }, 400);
  await createCourse({ title: "V1.5 ícone inválido", description: "Teste.", published: true, icon: "rocket" }, 400);
  const courseA = await createCourse({
    title: "Disciplina Quimérica",
    description: "Disciplina de teste da busca e das notificações.",
    published: true,
    color: "teal",
    icon: "database",
  });
  let a = await course(courseA);
  check([a.color, a.icon], ["teal", "database"]);
  const edit = { title: "Disciplina Quimérica", description: "Disciplina de teste.", published: true };
  // Edição sem cor e ícone mantém os atuais; informar só a cor troca só a cor.
  await request(`/courses/${courseA}`, { method: "PUT", token: admin.accessToken, body: edit, expected: 204 });
  a = await course(courseA);
  check([a.color, a.icon], ["teal", "database"]);
  await request(`/courses/${courseA}`, {
    method: "PUT",
    token: admin.accessToken,
    body: { ...edit, color: "rose" },
    expected: 204,
  });
  a = await course(courseA);
  check([a.color, a.icon], ["rose", "database"]);
  await request(`/courses/${courseA}`, {
    method: "PUT",
    token: admin.accessToken,
    body: { ...edit, color: "" },
    expected: 400,
  });
  await rejects(client.query("UPDATE saai.courses SET color='pink' WHERE id=$1", [courseA]), /ck_courses_color/);

  // ===== Preparação: alunos, professor e disciplinas =====
  const users = [];
  for (const name of ["Davi", "Eva", "Fabio", "Gil"])
    users.push(
      await registerConfirmed({ name: `${name} Marco`, email: `${name.toLowerCase()}.v15@educatech.test`, password }),
    );
  const [first, second, third] = users;
  await request(`/users/${users[3].user.id}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Teacher", active: true },
    expected: 204,
  });
  const linked = (
    await request("/auth/login", { method: "POST", body: { email: "gil.v15@educatech.test", password } })
  ).data;

  const openLesson = await addLesson(courseA, "Aula quimérica de abertura", 1);
  const archivedLesson = await addLesson(courseA, "Aula quimérica arquivada", 2);
  await request(`/lessons/${archivedLesson}`, { method: "DELETE", token: admin.accessToken, expected: 204 });
  const courseB = await createCourse({ title: "Painel de acompanhamento V1.5", description: "Visão geral.", published: true });
  const stepOne = await addLesson(courseB, "Etapa 1", 1);
  await addLesson(courseB, "Etapa 2", 2);
  await request(`/teachers/${linked.user.id}/courses`, {
    method: "PUT",
    token: admin.accessToken,
    body: { courseIds: [courseB] },
    expected: 204,
  });
  for (const s of [first, third])
    await request(`/courses/${courseA}/enrollments`, { method: "POST", token: s.accessToken, expected: 204 });
  // A data histórica pertence à criação da fixture, não à edição de uma matrícula.
  await client.query(
    "INSERT INTO saai.enrollments(user_id,course_id,enrolled_at) VALUES($1,$2,now()-interval '20 days')",
    [second.user.id, courseB],
  );
  for (const s of [first, second, third])
    await request(`/courses/${courseB}/enrollments`, { method: "POST", token: s.accessToken, expected: 204 });

  const topicId = (
    await request(`/courses/${courseA}/forum`, {
      method: "POST",
      token: first.accessToken,
      body: { title: "Dúvida quimérica", body: "Como funciona a primeira aula?" },
      expected: 201,
    })
  ).data.id;
  const hiddenTopic = (
    await request(`/courses/${courseA}/forum`, {
      method: "POST",
      token: first.accessToken,
      body: { title: "Tópico quimérico oculto", body: "Será ocultado pela equipe." },
      expected: 201,
    })
  ).data.id;
  await request(`/forum/topics/${hiddenTopic}/hide`, {
    method: "POST",
    token: admin.accessToken,
    body: { reason: "Tópico duplicado." },
    expected: 204,
  });

  // ===== Busca global =====
  const search = (q, token, expected = 200) =>
    request(`/search?q=${encodeURIComponent(q)}`, { token, expected }).then((r) => r.data);
  const ids = (list) => list.map((item) => item.id);
  await search("quimer", undefined, 401);
  await search("a", first.accessToken, 400);
  await search("   a   ", first.accessToken, 400);
  await search("x".repeat(81), first.accessToken, 400);
  // Sem diferenciar maiúsculas e acentos; arquivadas e tópicos ocultos ficam de fora para o aluno.
  let found = await search("QUIMÉR", first.accessToken);
  check(found.courses, [{ id: courseA, title: "Disciplina Quimérica", color: "rose", icon: "database" }]);
  check(found.lessons, [{ id: openLesson, courseId: courseA, courseTitle: "Disciplina Quimérica", title: "Aula quimérica de abertura" }]);
  check(ids(found.topics), [topicId]);
  check(found.topics[0].courseId, courseA);
  // Aluno sem matrícula vê a disciplina publicada, mas não as atividades nem o fórum dela.
  found = await search("quimerica", second.accessToken);
  check([ids(found.courses), found.lessons, found.topics], [[courseA], [], []]);
  // A equipe da disciplina encontra o tópico oculto.
  found = await search("Quiméric", admin.accessToken);
  check(ids(found.topics).sort(), [topicId, hiddenTopic].sort());
  // Curingas do LIKE são texto comum: não trazem tudo.
  for (const q of ["%%", "__", "%_"]) {
    found = await search(q, admin.accessToken);
    check([found.courses.length, found.lessons.length, found.topics.length], [0, 0, 0]);
  }

  // ===== Notificações =====
  const notified = async (kind, extra = "", params = []) =>
    Object.fromEntries(
      (
        await client.query(
          `SELECT user_id,count(*)::integer AS n FROM saai.notifications WHERE kind=$1 ${extra} GROUP BY user_id`,
          [kind, ...params],
        )
      ).rows.map((r) => [r.user_id, r.n]),
    );
  // A mensagem que abre o tópico não é resposta.
  check(await notified("forum_reply", "AND target_id=ANY($2::uuid[])", [[topicId, hiddenTopic]]), {});
  const reply = (token) =>
    request(`/forum/topics/${topicId}/posts`, { method: "POST", token, body: { body: "Resposta." }, expected: 201 });
  await reply(third.accessToken);
  await reply(admin.accessToken);
  // Conta inativa não recebe mais notificações.
  await request(`/users/${third.user.id}/access`, {
    method: "PUT",
    token: admin.accessToken,
    body: { role: "Student", active: false },
    expected: 204,
  });
  await reply(first.accessToken);
  // Autor do tópico e quem já respondeu, sem quem acabou de responder e sem a conta inativa.
  check(await notified("forum_reply", "AND target_id=$2", [topicId]), {
    [first.user.id]: 2,
    [third.user.id]: 1,
    [admin.user.id]: 1,
  });

  await request("/announcements", {
    method: "POST",
    token: admin.accessToken,
    body: { title: "Aviso quimérico", content: "Conteúdo do aviso." },
    expected: 201,
  });
  const notice = await notified("notice", "AND title=$2", ["Novo aviso: Aviso quimérico"]);
  check(
    [notice[admin.user.id], notice[third.user.id], notice[first.user.id], notice[second.user.id]],
    [undefined, undefined, 1, 1],
  );
  const startsAt = new Date(Date.now() + 86400000).toISOString();
  await request("/calendar", {
    method: "POST",
    token: linked.accessToken,
    body: { title: "Evento quimérico", description: "Encontro.", startsAt, endsAt: startsAt },
    expected: 201,
  });
  const event = await notified("calendar", "AND title=$2", ["Novo evento: Evento quimérico"]);
  check(
    [event[linked.user.id], event[third.user.id], event[first.user.id], event[admin.user.id]],
    [undefined, undefined, 1, 1],
  );

  // Nota lançada: só o aluno, sem o valor no texto; conta inativa não é notificada.
  for (const user of [first, third])
    await request(`/academic/users/${user.user.id}/courses/${courseA}/records`, {
      method: "POST",
      token: admin.accessToken,
      body: { grade: 8, attendance: 90, reason: "Lançamento do terceiro marco" },
      expected: 204,
    });
  const grades = (
    await client.query("SELECT user_id,title,body,link,target_id FROM saai.notifications WHERE kind='grade' AND target_id=$1", [
      courseA,
    ])
  ).rows;
  check(
    grades.map((g) => [g.user_id, g.title, g.link]),
    [[first.user.id, "Nota lançada em Disciplina Quimérica", "#desempenho"]],
  );
  check(/\d/.test(grades[0].body), false);

  // Certificado emitido ao concluir a única atividade (nota já lançada acima do mínimo).
  const sync = (token, lessonId) =>
    request("/sync", {
      method: "POST",
      token,
      body: { operations: [{ operationId: randomUUID(), lessonId }] },
    }).then((r) => r.data.results[0].success);
  check(await sync(first.accessToken, openLesson), true);
  const certificate = (await request("/me/certificates", { token: first.accessToken })).data.find(
    (c) => c.courseTitle === "Disciplina Quimérica",
  );

  // Sino do aluno: 6 não lidas, mais recentes primeiro, com rota e alvo de cada tipo. O lembrete de confirmação
  // do cadastro (025) é o mais antigo e já está lido, porque registerConfirmed confirmou o e-mail.
  const inbox = (token) => request("/me/notifications", { token }).then((r) => r.data);
  let box = await inbox(first.accessToken);
  check(box.unread, 6);
  check(
    box.items.map((n) => n.kind),
    ["certificate", "grade", "calendar", "notice", "forum_reply", "forum_reply", "account"],
  );
  check([box.items[6].link, box.items[6].read], ["#perfil", true]);
  check(
    [box.items[0].link, box.items[0].targetId, box.items[0].read],
    [`#certificado/${certificate.id}`, certificate.id, false],
  );
  check([box.items[1].targetId, box.items[2].link, box.items[3].targetId], [courseA, "#calendario", null]);
  check([box.items[4].link, box.items[4].targetId], [`#topico/${topicId}`, topicId]);
  await request("/me/notifications", { expected: 401 });
  await request("/me/notifications?page=0", { token: first.accessToken, expected: 400 });
  await request("/me/notifications/read", {
    method: "POST",
    token: first.accessToken,
    body: { ids: Array.from({ length: 101 }, () => randomUUID()) },
    expected: 400,
  });
  // Marca uma pelo id; outra conta não consegue marcar as notificações deste aluno.
  await request("/me/notifications/read", {
    method: "POST",
    token: first.accessToken,
    body: { ids: [box.items[1].id] },
    expected: 204,
  });
  await request("/me/notifications/read", {
    method: "POST",
    token: second.accessToken,
    body: { ids: [box.items[0].id] },
    expected: 204,
  });
  box = await inbox(first.accessToken);
  check([box.unread, box.items[0].read, box.items[1].read], [5, false, true]);
  await request("/me/notifications/read", { method: "POST", token: first.accessToken, body: { ids: null }, expected: 204 });
  box = await inbox(first.accessToken);
  check([box.unread, box.items.every((n) => n.read)], [0, true]);

  // Exportação LGPD inclui as notificações do titular.
  const exported = (await request("/me/export", { token: first.accessToken })).data;
  check(exported.notifications.map((n) => n.kind), box.items.map((n) => n.kind));

  // A aplicação não cria nem reescreve notificações; ninguém apaga.
  await asApp("INSERT INTO saai.notifications(user_id,kind,title,body,link) VALUES($1,'notice','x','x','#avisos')", [
    first.user.id,
  ]);
  await asApp("UPDATE saai.notifications SET title='Alterado' WHERE user_id=$1", [first.user.id]);
  await rejects(client.query("DELETE FROM saai.notifications WHERE user_id=$1", [first.user.id]), /imutável/);

  // ===== Visão geral da equipe =====
  // Davi: progresso 50%, nota 4,0 e frequência 60% (médio). Eva: matrícula há 20 dias, sem atividade (alto).
  // Fabio está inativo e fica de fora.
  check(await sync(first.accessToken, stepOne), true);
  await request(`/academic/users/${first.user.id}/courses/${courseB}/records`, {
    method: "POST",
    token: linked.accessToken,
    body: { grade: 4, attendance: 60, reason: "Lançamento do painel" },
    expected: 204,
  });
  const overview = (await request("/reports/overview", { token: linked.accessToken })).data;
  check(
    [overview.students, overview.enrollments, overview.averageProgress, overview.averageScore, overview.risk],
    [2, 2, 25, 40, { high: 1, medium: 1, low: 0 }],
  );
  check(overview.coursesAtRisk, [{ courseId: courseB, courseTitle: "Painel de acompanhamento V1.5", high: 1, medium: 1 }]);
  const weeks = overview.completionsByWeek;
  check(
    [weeks.length, weeks.at(-1).count, weeks.reduce((sum, w) => sum + w.count, 0)],
    [8, 1, 1],
  );
  check(
    weeks.every(
      (w, i) =>
        /^\d{4}-\d{2}-\d{2}$/.test(w.weekStart) &&
        new Date(`${w.weekStart}T00:00:00Z`).getUTCDay() === 1 &&
        (i === 0 || Date.parse(w.weekStart) - Date.parse(weeks[i - 1].weekStart) === 7 * 86400000),
    ),
    true,
  );
  // Professor sem vínculo com a disciplina: só o próprio escopo. Aluno não acessa.
  const other = (await request("/reports/overview", { token: teacher.accessToken })).data;
  check(other.coursesAtRisk.some((c) => c.courseId === courseB), false);
  const scoped = (
    await client.query(
      `SELECT count(*)::integer AS n FROM saai.enrollments e JOIN saai.users u ON u.id=e.user_id AND u.active AND u.role='Student'
       WHERE saai.fn_can_manage_course($1,e.course_id)`,
      [teacher.user.id],
    )
  ).rows[0].n;
  check(other.enrollments, scoped);
  await request("/reports/overview", { token: first.accessToken, expected: 403 });
  return checks;
}
