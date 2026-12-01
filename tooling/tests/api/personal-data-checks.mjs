import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

export async function checkPersonalDataExport({ request, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const password = "uma frase para exportar meus dados";
  const own = await registerConfirmed({ name: "Titular da Exportação", email: `export-${randomUUID()}@educatech.test`, password });
  const other = await registerConfirmed({ name: "Outra Pessoa Exportação", email: `other-${randomUUID()}@educatech.test`, password });
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Histórico pessoal", description: "Dados da exportação", published: true }, expected: 201 })).data.id;
  const lesson = (await request(`/courses/${course}/lessons`, { method: "POST", token: admin.accessToken,
    body: { moduleTitle: "Unidade", title: "Atividade", content: "Conteúdo", position: 1 }, expected: 201 })).data.id;
  const assessment = (await request(`/courses/${course}/assessments`, { method: "POST", token: admin.accessToken,
    body: { title: "Avaliação", questions: [{ prompt: "Questão", options: [{ text: "Correta", correct: true }, { text: "Escolha do titular", correct: false }] }] }, expected: 201 })).data.id;
  const fixtures = [];
  for (const student of [own, other]) {
    const token = student.accessToken;
    await request(`/courses/${course}/enrollments`, { method: "POST", token, expected: 204 });
    const session = (await request(`/assessments/${assessment}/sessions`, { method: "POST", token })).data;
    const quiz = (await request(`/assessments/${assessment}`, { token })).data;
    const question = quiz.questions[0];
    const answers = [{ questionId: question.id, optionId: question.options.find((o) => o.text === "Escolha do titular").id }];
    await request(`/assessment-sessions/${session.id}/answers`, { method: "PUT", token, body: { answers }, expected: 204 });
    const attempt = (await request(`/assessments/${assessment}/attempts`, { method: "POST", token,
      body: { operationId: randomUUID(), sessionId: session.id, answers } })).data;
    const topic = (await request(`/courses/${course}/forum`, { method: "POST", token,
      body: { title: `Tópico ${student.user.id}`, body: `Texto original ${student.user.id}` }, expected: 201 })).data.id;
    const detail = (await request(`/forum/topics/${topic}`, { token })).data;
    const post = detail.posts[0].id;
    await request(`/forum/posts/${post}`, { method: "PUT", token, body: { body: `Texto editado ${student.user.id}` }, expected: 204 });
    await request(`/forum/posts/${post}/hide`, { method: "POST", token, body: {}, expected: 204 });
    await request("/sync", { method: "POST", token,
      body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } });
    await request(`/lessons/${lesson}/completion`, { method: "DELETE", token, expected: 204 });
    await request("/sync", { method: "POST", token,
      body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } });
    await request(`/courses/${course}/restart`, { method: "POST", token, expected: 204 });
    await request("/sync", { method: "POST", token,
      body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 2 }] } });
    for (const grade of [6, 8]) await request(`/academic/users/${student.user.id}/courses/${course}/records`, {
      method: "POST", token: admin.accessToken, body: { grade, attendance: 75, reason: `Registro ${grade} ${student.user.id}` }, expected: 204 });
    fixtures.push({ student, session, attempt, topic, post, answers });
  }
  const [mine, theirs] = fixtures;
  // Participar de tópico alheio não autoriza exportar as mensagens do outro autor.
  await request(`/forum/topics/${mine.topic}/posts`, { method: "POST", token: other.accessToken,
    body: { body: "MENSAGEM PRIVADA DO OUTRO AUTOR" }, expected: 201 });
  const crossPost = (await request(`/forum/topics/${theirs.topic}/posts`, { method: "POST", token: own.accessToken,
    body: { body: "Minha resposta no tópico alheio" }, expected: 201 })).data.id;
  // Mais de uma página comum: o arquivo deve conter todos os registros do titular.
  const extraPosts = (await client.query(
    "INSERT INTO saai.forum_posts(topic_id,author_id,body) SELECT $1,$2,'Minha mensagem extra ' || n FROM generate_series(1,55) n RETURNING id",
    [mine.topic, own.user.id],
  )).rows.map((row) => row.id);
  await request("/announcements", { method: "POST", token: admin.accessToken,
    body: { title: "Aviso do titular administrativo", content: "Conteúdo institucional de autoria própria." }, expected: 201 });
  await request("/calendar", { method: "POST", token: admin.accessToken,
    body: { title: "Evento do titular administrativo", description: "Registro institucional próprio.",
      startsAt: "2030-01-15T13:00:00Z", endsAt: "2030-01-15T14:00:00Z" }, expected: 201 });
  // Exportação deve continuar incluindo histórico após arquivamento do conteúdo.
  await request(`/questions/${mine.answers[0].questionId}`, { method: "PUT", token: admin.accessToken,
    body: { prompt: "Nova versão", options: [{ text: "Nova correta", correct: true }, { text: "Outra", correct: false }] }, expected: 204 });
  await request(`/lessons/${lesson}`, { method: "DELETE", token: admin.accessToken, expected: 204 });
  const exported = (await request("/me/export", { token: own.accessToken })).data;
  assert.ok(exported.history, "A exportação precisa incluir o histórico pessoal, não só resumos."); checks++;
  const h = exported.history;
  check(h.answers, [{ attemptId: mine.attempt.id, ...mine.answers[0] }]);
  check(h.drafts, [{ sessionId: mine.session.id, assessmentId: assessment, ...mine.answers[0] }]);
  check(h.assessmentSessions.map((s) => [s.id, s.assessmentId, s.attemptId]), [[mine.session.id, assessment, mine.attempt.id]]);
  check(h.forumTopics.map((t) => t.id), [mine.topic]);
  check(h.forumPosts.map((p) => p.id).sort(), [mine.post, crossPost, ...extraPosts].sort());
  check(h.forumPosts.find((p) => p.id === mine.post).body, `Texto editado ${own.user.id}`);
  check(h.forumPosts.find((p) => p.id === mine.post).hiddenAt !== null, true);
  check(h.forumRevisions.map((r) => [r.postId, r.body]), [[mine.post, `Texto original ${own.user.id}`]]);
  check(h.lessonProgress.map((p) => [p.lessonId, p.learningCycle]).sort(), [[lesson, 1], [lesson, 2]].sort());
  check(h.completionReversals.map((r) => [r.lessonId, r.learningCycle]), [[lesson, 1]]);
  check(h.academicRecords.map((r) => [r.courseId, r.score, r.attendance, r.reason]),
    [6, 8].map((grade) => [course, grade * 10, 75, `Registro ${grade} ${own.user.id}`]));
  check(exported.profile.id, own.user.id);
  const serialized = JSON.stringify(exported);
  check(serialized.includes("MENSAGEM PRIVADA DO OUTRO AUTOR"), false);
  check(serialized.includes(`Texto original ${other.user.id}`), false);
  check(serialized.includes(theirs.attempt.id), false);
  check(serialized.includes(theirs.session.id), false);
  for (const field of ["passwordHash", "password_hash", "tokenHash", "token_hash", "correctOptionId", "isCorrect", "requestHash"])
    check(serialized.includes(`"${field}"`), false);
  check(exported.attempts.every((a) => a.review === null), true);
  const adminData = (await request("/me/export", { token: admin.accessToken })).data;
  check(adminData.history.answers, []);
  const studentPostIds = new Set([mine.post, theirs.post, crossPost, ...extraPosts]);
  check(adminData.history.forumPosts.some((p) => studentPostIds.has(p.id)), false);
  check(h.authoredNotices, []);
  check(h.authoredEvents, []);
  check(adminData.history.authoredNotices.some((n) => n.title === "Aviso do titular administrativo"), true);
  check(adminData.history.authoredEvents.some((e) => e.title === "Evento do titular administrativo"), true);
  check((await client.query("SELECT has_table_privilege('educatech_app','saai.forum_post_revisions','SELECT') AS allowed")).rows[0].allowed, false);
  await request("/me/export", { expected: 401 });
  const beforeDeletion = (await request(`/forum/topics/${mine.topic}`, { token: admin.accessToken })).data;
  await request("/auth/delete-account", { method: "POST", token: own.accessToken, body: { password }, expected: 204 });
  await request(`/forum/topics/${mine.topic}`, { token: other.accessToken, expected: 404 });
  const afterDeletion = (await request(`/forum/topics/${mine.topic}`, { token: admin.accessToken })).data;
  check(afterDeletion.hidden, true);
  check(afterDeletion.posts.map((p) => [p.id, p.body]), beforeDeletion.posts.map((p) => [p.id, p.body]));
  check(afterDeletion.posts.find((p) => p.id === mine.post).hiddenReason,
    h.forumPosts.find((p) => p.id === mine.post).hiddenReason);
  const otherTopic = (await request(`/forum/topics/${theirs.topic}`, { token: other.accessToken })).data;
  check(otherTopic.posts.find((p) => p.id === crossPost).hidden, true);
  check(otherTopic.posts.find((p) => p.id === crossPost).body, null);
  const retainedRevisions = (await client.query(
    "SELECT r.body FROM saai.forum_post_revisions r JOIN saai.forum_posts p ON p.id=r.post_id WHERE p.author_id=$1",
    [own.user.id],
  )).rows.map((r) => r.body);
  check(retainedRevisions, [`Texto original ${own.user.id}`]);
  await request("/me/export", { token: own.accessToken, expected: 401 });
  await request(`/users/${other.user.id}/anonymize`, { method: "POST", token: admin.accessToken, expected: 204 });
  check((await request(`/forum/topics/${theirs.topic}`, { token: admin.accessToken })).data.hidden, true);
  return checks;
}
