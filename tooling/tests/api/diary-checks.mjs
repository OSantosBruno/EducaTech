import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

export async function checkDiary({ request, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const teacher = await registerConfirmed({ name: "Docente do Diário", email: `diary-teacher-${randomUUID()}@educatech.edu.br`, password: "uma frase longa para organizar encontros" });
  const own = await registerConfirmed({ name: "Aluno do Diário", email: `diary-student-${randomUUID()}@educatech.test`, password: "uma frase longa para acompanhar encontros" });
  const other = await registerConfirmed({ name: "Colega do Diário", email: `diary-other-${randomUUID()}@educatech.test`, password: "uma frase longa para estudar em conjunto" });
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Disciplina do diário", description: "Registro de aulas", published: true }, expected: 201 })).data.id;
  await request(`/teachers/${teacher.user.id}/courses`, { method: "PUT", token: admin.accessToken, body: { courseIds: [course] }, expected: 204 });
  const group = (await request(`/courses/${course}/cohorts`, { method: "POST", token: teacher.accessToken,
    body: { title: "Turma do diário", description: "" }, expected: 201 })).data.id;
  for (const learner of [own, other]) await request(`/courses/${course}/enrollments`, { method: "POST", token: learner.accessToken, expected: 204 });
  await request(`/cohorts/${group}/members`, { method: "POST", token: teacher.accessToken, body: { userId: own.user.id }, expected: 204 });
  const input = { startsAt: new Date(Date.now() - 86400000).toISOString(), title: "Aula realizada", content: "Conteúdo ministrado em aula." };
  const meeting = (await request(`/cohorts/${group}/meetings`, { method: "POST", token: teacher.accessToken, body: input, expected: 201 })).data.id;
  check((await request(`/meetings/${meeting}`, { token: own.accessToken })).data.present, null);
  await request(`/meetings/${meeting}`, { token: other.accessToken, expected: 404 });
  await request(`/meetings/${meeting}/attendance`, { token: own.accessToken, expected: 403 });
  await request(`/cohorts/${group}/meetings`, { method: "POST", token: own.accessToken, body: input, expected: 403 });
  const foreignCourse = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Outra disciplina do diário", description: "Disciplina de outra equipe", published: true }, expected: 201 })).data.id;
  const foreignGroup = (await request(`/courses/${foreignCourse}/cohorts`, { method: "POST", token: admin.accessToken,
    body: { title: "Turma de outra equipe", description: "" }, expected: 201 })).data.id;
  const foreignMeeting = (await request(`/cohorts/${foreignGroup}/meetings`, { method: "POST", token: admin.accessToken,
    body: input, expected: 201 })).data.id;
  await request(`/meetings/${foreignMeeting}`, { token: teacher.accessToken, expected: 403 });
  await request(`/meetings/${foreignMeeting}/attendance`, { token: teacher.accessToken, expected: 403 });
  await request(`/meetings/${foreignMeeting}/attendance`, { method: "PUT", token: teacher.accessToken,
    body: { records: [{ userId: own.user.id, present: true, reason: "Fora da disciplina" }] }, expected: 403 });
  const write = (records, expected = 204) => request(`/meetings/${meeting}/attendance`, {
    method: "PUT", token: teacher.accessToken, body: { records }, expected });
  await write([{ userId: own.user.id, reason: "Sem presença explícita" }], 400);
  await write([{ userId: own.user.id, present: null, reason: "Sem presença explícita" }], 400);
  await write([], 400);
  await write(Array.from({ length: 101 }, () => ({ userId: randomUUID(), present: true, reason: "Lote acima do limite" })), 400);
  await write([{ userId: own.user.id, present: true, reason: "Justificativa completa", grade: 10 }], 400);
  await write([{ userId: own.user.id, present: true, reason: "Não" }], 400);
  await write([{ userId: own.user.id, present: true, reason: "Duplicada" }, { userId: own.user.id, present: false, reason: "Duplicada" }], 400);
  await write([{ userId: own.user.id, present: true, reason: "Lote a reverter" },
    { userId: other.user.id, present: true, reason: "Sem vínculo com a turma" }], 409);
  check((await request(`/meetings/${meeting}`, { token: own.accessToken })).data.present, null);
  await request(`/cohorts/${group}/members`, { method: "POST", token: teacher.accessToken, body: { userId: other.user.id }, expected: 204 });
  await request(`/academic/users/${own.user.id}/courses/${course}/records`, { method: "POST", token: teacher.accessToken,
    body: { grade: 9, attendance: 87, reason: "Lançamento manual preservado" }, expected: 204 });
  await write([{ userId: own.user.id, present: true, reason: "Chamada inicial" }, { userId: other.user.id, present: false, reason: "Ausência registrada" }]);
  check((await request(`/meetings/${meeting}`, { token: own.accessToken })).data.present, true);
  check((await request(`/meetings/${meeting}`, { token: other.accessToken })).data.present, false);
  await write([{ userId: own.user.id, present: false, reason: "Correção com justificativa" }]);
  check((await request(`/meetings/${meeting}`, { token: own.accessToken })).data.present, false);
  const roster = (await request(`/meetings/${meeting}/attendance`, { token: teacher.accessToken })).data;
  check(roster.map((r) => [r.userId, r.present]).sort(), [[own.user.id, false], [other.user.id, false]].sort());
  check(roster.some((r) => "email" in r || "cpf" in r), false);
  await request(`/meetings/${meeting}`, { method: "PUT", token: teacher.accessToken,
    body: { ...input, startsAt: new Date(Date.now() - 172800000).toISOString() }, expected: 409 });
  await request(`/meetings/${meeting}`, { method: "PUT", token: teacher.accessToken,
    body: { ...input, title: "Aula com descrição corrigida" }, expected: 204 });
  await request(`/cohorts/${group}/members/${own.user.id}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  await write([{ userId: own.user.id, present: true, reason: "Correção de registro anterior" }]);
  const exported = (await request("/me/export", { token: own.accessToken })).data;
  check(exported.history.attendanceRecords.map((r) => [r.meetingId, r.present]), [[meeting, true], [meeting, false], [meeting, true]]);
  check(exported.history.authoredMeetings, []);
  check((await request("/me/attendance", { token: own.accessToken })).data.map((r) => r.present), [true, false, true]);
  const teacherData = (await request("/me/export", { token: teacher.accessToken })).data;
  check(teacherData.history.attendanceRecords, []);
  check(teacherData.history.authoredMeetings.map((m) => m.id), [meeting]);
  const performance = (await request("/me/performance", { token: own.accessToken })).data.find((r) => r.courseId === course);
  check([performance.grade, performance.attendance], [9, 87]);
  const future = (await request(`/cohorts/${group}/meetings`, { method: "POST", token: teacher.accessToken,
    body: { ...input, startsAt: new Date(Date.now() + 86400000).toISOString(), title: "Aula futura" }, expected: 201 })).data.id;
  await request(`/meetings/${future}/attendance`, { method: "PUT", token: teacher.accessToken,
    body: { records: [{ userId: other.user.id, present: true, reason: "Ainda não ocorreu" }] }, expected: 409 });
  await request(`/meetings/${meeting}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  check((await request(`/meetings/${meeting}`, { token: own.accessToken })).data.archived, true);
  await write([{ userId: own.user.id, present: false, reason: "Aula arquivada" }], 409);
  check((await client.query("SELECT count(*)::int AS total FROM saai.class_attendance_records WHERE meeting_id=$1", [meeting])).rows[0].total, 4);
  await assert.rejects(client.query("UPDATE saai.class_attendance_records SET present=false WHERE meeting_id=$1 AND user_id=$2", [meeting, own.user.id]), { code: "P0001" }); checks++;
  check((await request("/me/export", { token: own.accessToken })).data.history.attendanceRecords.map((r) => r.present), [true, false, true]);
  await request(`/meetings/${future}`, { method: "PUT", token: teacher.accessToken,
    body: { ...input, title: "Aula sem chamada" }, expected: 204 });
  await request(`/cohorts/${group}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  const readonly = (await request(`/meetings/${future}`, { token: own.accessToken })).data;
  check([readonly.archived, readonly.cohortArchived], [false, true]);
  await request(`/meetings/${future}`, { method: "PUT", token: teacher.accessToken, body: input, expected: 409 });
  await request(`/meetings/${future}/attendance`, { method: "PUT", token: teacher.accessToken,
    body: { records: [{ userId: other.user.id, present: true, reason: "Turma arquivada" }] }, expected: 409 });
  await request("/me/attendance?page=0", { token: own.accessToken, expected: 400 });
  await request(`/cohorts/${group}/meetings`, { expected: 401 });
  return checks;
}
