import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

export async function checkCohorts({ request, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const course = async (title) => (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title, description: "Turmas por disciplina", published: true }, expected: 201 })).data.id;
  const a = await course("Disciplina com turmas");
  const b = await course("Disciplina de outra equipe");
  const teacher = await registerConfirmed({ name: "Professor das Turmas", email: `cohort-teacher-${randomUUID()}@educatech.edu.br`, password: "uma frase longa para organizar o semestre" });
  const student = await registerConfirmed({ name: "Aluno de Turma", email: `cohort-student-${randomUUID()}@educatech.test`, password: "uma frase longa para minhas disciplinas" });
  const other = await registerConfirmed({ name: "Outro Aluno de Turma", email: `cohort-other-${randomUUID()}@educatech.test`, password: "uma frase longa para estudar com colegas" });
  await request(`/teachers/${teacher.user.id}/courses`, { method: "PUT", token: admin.accessToken,
    body: { courseIds: [a] }, expected: 204 });
  const group = (await request(`/courses/${a}/cohorts`, { method: "POST", token: teacher.accessToken,
    body: { title: "Turma A", description: "Primeiro grupo" }, expected: 201 })).data.id;
  check((await request(`/cohorts/${group}`, { token: teacher.accessToken })).data.courseId, a);
  await request(`/courses/${b}/cohorts`, { method: "POST", token: teacher.accessToken,
    body: { title: "Sem permissão", description: "" }, expected: 403 });
  await request(`/courses/${a}/cohorts`, { method: "POST", token: student.accessToken,
    body: { title: "Não pode", description: "" }, expected: 403 });
  await request(`/courses/${a}/cohorts`, { method: "POST", token: teacher.accessToken,
    body: { title: " ", description: "" }, expected: 400 });
  await request(`/courses/${a}/cohorts`, { method: "POST", token: teacher.accessToken,
    body: { title: "Turma A", description: "Duplicada" }, expected: 409 });
  for (const learner of [student, other]) await request(`/courses/${a}/enrollments`, {
    method: "POST", token: learner.accessToken, expected: 204 });
  const candidates = (await request(`/cohorts/${group}/candidates`, { token: teacher.accessToken })).data;
  check(candidates.map((u) => u.id).sort(), [student.user.id, other.user.id].sort());
  check(candidates.some((u) => "email" in u || "cpf" in u), false);
  for (let repeat = 0; repeat < 2; repeat++) await request(`/cohorts/${group}/members`, {
    method: "POST", token: teacher.accessToken, body: { userId: student.user.id }, expected: 204 });
  const members = (await request(`/cohorts/${group}/members`, { token: teacher.accessToken })).data;
  check(members.map((m) => [m.userId, m.active]), [[student.user.id, true]]);
  check((await request(`/me/cohorts`, { token: student.accessToken })).data.map((g) => g.id), [group]);
  check((await request(`/courses/${a}/cohorts`, { token: other.accessToken })).data, []);
  await request(`/cohorts/${group}`, { token: other.accessToken, expected: 404 });
  await request(`/cohorts/${group}/members`, { token: student.accessToken, expected: 403 });
  await request(`/cohorts/${group}/candidates`, { token: student.accessToken, expected: 403 });
  await request(`/cohorts/${group}/members`, { method: "POST", token: student.accessToken,
    body: { userId: other.user.id }, expected: 403 });
  const foreignGroup = (await request(`/courses/${b}/cohorts`, { method: "POST", token: admin.accessToken,
    body: { title: "Turma alheia", description: "" }, expected: 201 })).data.id;
  await request(`/cohorts/${foreignGroup}`, { token: teacher.accessToken, expected: 403 });
  await request(`/cohorts/${foreignGroup}/members`, { method: "POST", token: admin.accessToken,
    body: { userId: student.user.id }, expected: 409 });
  await request(`/cohorts/${group}/members/${student.user.id}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  check((await request(`/cohorts/${group}`, { token: student.accessToken })).data.activeMember, false);
  await request(`/cohorts/${group}/members`, { method: "POST", token: teacher.accessToken,
    body: { userId: student.user.id }, expected: 204 });
  const history = (await request("/me/export", { token: student.accessToken })).data.history.cohortMemberships;
  check(history.map((m) => [m.cohortId, m.courseId, m.leftAt === null]), [[group, a, false], [group, a, true]]);
  check((await request("/me/export", { token: other.accessToken })).data.history.cohortMemberships, []);
  await request(`/cohorts/${group}`, { method: "PUT", token: teacher.accessToken,
    body: { title: "Turma A atualizada", description: "Grupo atualizado" }, expected: 204 });
  check((await request(`/cohorts/${group}`, { token: student.accessToken })).data.title, "Turma A atualizada");
  await request(`/cohorts/${group}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  check((await request(`/me/cohorts`, { token: student.accessToken })).data.find((g) => g.id === group).archived, true);
  await request(`/cohorts/${group}/members`, { method: "POST", token: teacher.accessToken,
    body: { userId: other.user.id }, expected: 409 });
  const preserved = (await client.query("SELECT (SELECT count(*) FROM saai.cohorts WHERE id=$1)::int AS groups, (SELECT count(*) FROM saai.cohort_members WHERE cohort_id=$1 AND user_id=$2)::int AS memberships, (SELECT count(*) FROM saai.enrollments WHERE course_id=$3 AND user_id=$2)::int AS enrollments", [group, student.user.id, a])).rows[0];
  check(preserved, { groups: 1, memberships: 2, enrollments: 1 });
  await request(`/courses/${a}/cohorts?page=0`, { token: teacher.accessToken, expected: 400 });
  await request(`/me/cohorts`, { expected: 401 });
  return checks;
}
