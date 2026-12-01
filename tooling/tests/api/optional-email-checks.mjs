import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { readFile } from "node:fs/promises";
import { waitForToken, waitForMessage } from "../../scripts/mail.mjs";

// 025: aluno entra sem confirmar o e-mail e recebe um lembrete; a confirmação só é exigida para emitir certificado.
// Contas institucionais continuam dependendo de aprovação e confirmação para entrar.
export async function checkOptionalEmail({ request, client, admin, registerConfirmed, mailDir }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const password = "uma frase longa para confirmar depois";
  const unique = (prefix, domain = "educatech.test") => `${prefix}-${randomUUID()}@${domain}`;
  const register = (body, options = {}) => request("/auth/register", { method: "POST", body, ...options });
  const login = (email, secret = password, expected = 200) =>
    request("/auth/login", { method: "POST", body: { email, password: secret }, expected }).then((r) => r.data);
  const inbox = (token) => request("/me/notifications", { token }).then((r) => r.data);
  const reminders = (user, unread = false) => client.query(
    `SELECT title,body,link,target_id FROM saai.notifications WHERE user_id=$1 AND kind='account'${unread ? " AND read_at IS NULL" : ""}`,
    [user]).then((r) => r.rows);
  const reminder = { title: "Confirme seu e-mail", link: "#perfil", target_id: null,
    body: "Você já pode estudar. Confirme o e-mail pelo link que enviamos para poder emitir certificados." };

  // Web: o cadastro de aluno novo abre sessão com cookie HttpOnly, sem refresh token no JSON.
  const webEmail = unique("optional-web");
  const web = await register({ name: "Aluna Web Sem Confirmar", email: webEmail, password },
    { headers: { "X-EducaTech-Client": "web" } });
  check([web.data.refreshToken, web.data.user.role, web.data.user.emailConfirmed], [null, "Student", false]);
  assert.match(web.response.headers.get("set-cookie"), /httponly/i); checks++;
  check((await request("/auth/me", { token: web.data.accessToken })).data.emailConfirmed, false);
  check(await reminders(web.data.user.id, true), [reminder]);

  // Nativo: sessão com refresh token; o login sem confirmação também funciona para aluno.
  const email = unique("optional-native");
  const native = (await register({ name: "Aluno Sem Confirmar", email, password })).data;
  check([typeof native.refreshToken, native.user.emailConfirmed], ["string", false]);
  const student = await login(email);
  check([student.user.id, student.user.emailConfirmed], [native.user.id, false]);
  let box = await inbox(student.accessToken);
  check([box.unread, box.items.map((n) => [n.kind, n.title, n.link, n.read])], [1, [["account", reminder.title, "#perfil", false]]]);
  const message = await waitForMessage(mailDir, email, /A confirmação libera a emissão de certificados/);
  check(message !== null, true);

  // Conclusão e nota suficientes não emitem certificado antes da confirmação.
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Certificado com e-mail confirmado", description: "Emissão depois da confirmação", published: true }, expected: 201 })).data.id;
  const lesson = (await request(`/courses/${course}/lessons`, { method: "POST", token: admin.accessToken,
    body: { moduleTitle: "Unidade", title: "Atividade única", content: "Conteúdo.", position: 1 }, expected: 201 })).data.id;
  const assessment = (await request(`/courses/${course}/assessments`, { method: "POST", token: admin.accessToken,
    body: { title: "Avaliação única", questions: [{ prompt: "Escolha a certa", options: [{ text: "Certa", correct: true }, { text: "Errada", correct: false }] }] },
    expected: 201 })).data.id;
  await request(`/courses/${course}/enrollments`, { method: "POST", token: student.accessToken, expected: 204 });
  const synced = (await request("/sync", { method: "POST", token: student.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } })).data;
  check([synced.results[0].success, synced.enrollments.find((e) => e.courseId === course).progress], [true, 100]);
  const session = (await request(`/assessments/${assessment}/sessions`, { method: "POST", token: student.accessToken })).data;
  const quiz = (await request(`/assessments/${assessment}`, { token: student.accessToken })).data;
  const answers = [{ questionId: quiz.questions[0].id, optionId: quiz.questions[0].options.find((o) => o.text === "Certa").id }];
  const attempt = (await request(`/assessments/${assessment}/attempts`, { method: "POST", token: student.accessToken,
    body: { operationId: randomUUID(), sessionId: session.id, answers } })).data;
  check([attempt.score, attempt.passed], [100, true]);
  check((await request("/me/certificates", { token: student.accessToken })).data.some((c) => c.courseId === course), false);
  check(Number((await client.query("SELECT count(*) FROM saai.certificates WHERE user_id=$1", [student.user.id])).rows[0].count), 0);

  // Confirmar pelo link emite o certificado conquistado, avisa o aluno e marca o lembrete como lido.
  const token = await waitForToken(mailDir, email, "confirmar");
  await request("/auth/confirm-email", { method: "POST", body: { token }, expected: 204 });
  const certificate = (await request("/me/certificates", { token: student.accessToken })).data.find((c) => c.courseId === course);
  check(certificate?.courseTitle, "Certificado com e-mail confirmado");
  box = await inbox(student.accessToken);
  check(
    box.items.map((n) => [n.kind, n.link, n.read]),
    [["certificate", `#certificado/${certificate.id}`, false], ["account", "#perfil", true]],
  );
  check([box.unread, (await reminders(student.user.id, true)).length], [1, 0]);
  check((await request("/auth/me", { token: student.accessToken })).data.emailConfirmed, true);

  // E-mail já cadastrado: mesma resposta 202 genérica, sem sessão, e o dono recebe o aviso.
  const since = Date.now();
  const duplicate = (await register({ name: "Outra Pessoa", email, password: `${password} diferente` }, { expected: 202 })).data;
  check([duplicate.pending, "accessToken" in duplicate], [true, false]);
  check((await waitForMessage(mailDir, email, /já está cadastrado/, { after: since - 1000 })) !== null, true);
  check(Number((await client.query("SELECT count(*) FROM saai.users WHERE email=$1", [email])).rows[0].count), 1);

  // Conta institucional: cadastro sem sessão, sem lembrete, e o login continua exigindo confirmação e aprovação.
  const teacherEmail = unique("optional-teacher", "educatech.edu.br");
  const pending = (await register({ name: "Professor Sem Confirmar", email: teacherEmail, password }, { expected: 202 })).data;
  check([pending.pending, "accessToken" in pending], [true, false]);
  const teacherId = (await client.query("SELECT id FROM saai.users WHERE email=$1", [teacherEmail])).rows[0].id;
  check(await reminders(teacherId), []);
  check((await login(teacherEmail, password, 403)).code, "email_not_confirmed");
  await client.query("UPDATE saai.users SET active=false,pending_approval=true WHERE id=$1", [teacherId]);
  check((await login(teacherEmail, password, 403)).code, "approval_pending");
  await request(`/users/${teacherId}/access`, { method: "PUT", token: admin.accessToken, body: { role: "Teacher", active: true }, expected: 204 });
  check((await login(teacherEmail, password, 403)).code, "email_not_confirmed");

  // Redefinição de senha também confirma o e-mail (e marca o lembrete como lido).
  const resetEmail = unique("optional-reset");
  const resetUser = (await register({ name: "Aluna Recupera Senha", email: resetEmail, password })).data.user;
  const resetStart = Date.now();
  await request("/auth/password-reset", { method: "POST", body: { email: resetEmail }, expected: 202 });
  const resetToken = await waitForToken(mailDir, resetEmail, "nova-senha", { after: resetStart - 1000 });
  const newPassword = "outra frase longa depois da recuperação";
  await request("/auth/password-reset/confirm", { method: "POST", body: { token: resetToken, password: newPassword }, expected: 204 });
  check((await login(resetEmail, newPassword)).user.emailConfirmed, true);
  check(await reminders(resetUser.id, true), []);

  // Backfill da 025 aplicado a um aluno criado antes da migração (sem lembrete) e repetido sem duplicar.
  // Simula a conta antiga: nasce confirmada (o trigger do lembrete não dispara) e volta a "nunca confirmada".
  const legacyId = (await client.query(
    "INSERT INTO saai.users(name,email,password_hash,role,email_confirmed_at) VALUES('Aluno Anterior',$1,'x','Student',now()) RETURNING id",
    [unique("optional-legacy")])).rows[0].id;
  await client.query("UPDATE saai.users SET email_confirmed_at=NULL WHERE id=$1", [legacyId]);
  check(await reminders(legacyId), []);
  const migration = await readFile(new URL("../../../database/025_optional_email_confirmation.sql", import.meta.url), "utf8");
  const backfill = migration.match(/^INSERT INTO notifications\b[\s\S]*?;$/m)?.[0];
  assert.ok(backfill, "Backfill da 025 não encontrado."); checks++;
  for (let run = 0; run < 2; run++)
    await client.query(`BEGIN; SET LOCAL search_path = saai, public; ${backfill} COMMIT;`);
  check(await reminders(legacyId, true), [reminder]);
  check((await reminders(web.data.user.id)).length, 1);
  check([(await reminders(student.user.id, true)).length, (await reminders(teacherId)).length], [0, 0]);

  // registerConfirmed segue devolvendo a sessão de uma conta confirmada.
  const confirmed = await registerConfirmed({ name: "Aluno Confirmado", email: unique("optional-confirmed"), password });
  check([confirmed.user.emailConfirmed, (await reminders(confirmed.user.id, true)).length], [true, 0]);
  return checks;
}
