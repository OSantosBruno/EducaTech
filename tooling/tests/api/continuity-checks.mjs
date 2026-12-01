import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { makePdf } from "../pdf-fixture.mjs";

export async function checkContinuity({ request, base, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const password = "uma frase longa para guardar meus estudos";
  const create = async (name, prefix, domain = "educatech.test") => {
    const email = `${prefix}-${randomUUID()}@${domain}`;
    return { ...await registerConfirmed({ name, email, password }), fixtureEmail: email };
  };
  const own = await create("Titular Continuidade", "continuity-own");
  const other = await create("Outra Pessoa Continuidade", "continuity-other");
  const teacher = await create("Professor da Continuidade", "continuity-teacher", "educatech.edu.br");
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Disciplina da continuidade", description: "Histórico preservado", published: true }, expected: 201 })).data.id;
  await request(`/teachers/${teacher.user.id}/courses`, { method: "PUT", token: admin.accessToken, body: { courseIds: [course] }, expected: 204 });
  const lesson = (await request(`/courses/${course}/lessons`, { method: "POST", token: teacher.accessToken,
    body: { moduleTitle: "Continuidade", title: "Atividade continuidade", content: "Conteúdo da disciplina", position: 1 }, expected: 201 })).data.id;
  const assessment = (await request(`/courses/${course}/assessments`, { method: "POST", token: teacher.accessToken,
    body: { title: "Avaliação continuidade", questions: [{ prompt: "Questão de continuidade", options: [{ text: "Certo", correct: true }, { text: "Outro", correct: false }] }] }, expected: 201 })).data.id;
  for (const learner of [own, other]) await request(`/courses/${course}/enrollments`, { method: "POST", token: learner.accessToken, expected: 204 });
  const enrollment = (await request("/me/enrollments", { token: own.accessToken })).data.find((e) => e.courseId === course);
  const session = (await request(`/assessments/${assessment}/sessions`, { method: "POST", token: own.accessToken })).data;
  const quiz = (await request(`/assessments/${assessment}`, { token: own.accessToken })).data;
  const answers = [{ questionId: quiz.questions[0].id, optionId: quiz.questions[0].options.find((o) => o.text === "Certo").id }];
  const attempt = (await request(`/assessments/${assessment}/attempts`, { method: "POST", token: own.accessToken,
    body: { operationId: session.id, sessionId: session.id, answers } })).data;
  await request("/sync", { method: "POST", token: own.accessToken, body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } });
  const certificates = (await request("/me/certificates", { token: own.accessToken })).data;
  check(certificates.map((c) => [c.studentName, c.courseTitle, c.learningCycle]), [["Titular Continuidade", "Disciplina da continuidade", 1]]);
  await request(`/academic/users/${own.user.id}/courses/${course}/records`, { method: "POST", token: teacher.accessToken,
    body: { grade: 9, attendance: 93, reason: "Registro anterior ao cancelamento" }, expected: 204 });
  const topic = (await request(`/courses/${course}/forum`, { method: "POST", token: own.accessToken,
    body: { title: "Continuidade no fórum", body: "Publicação preservada" }, expected: 201 })).data.id;
  const groups = [];
  for (const title of ["Turma ativa continuidade", "Turma arquivada continuidade"]) {
    const group = (await request(`/courses/${course}/cohorts`, { method: "POST", token: teacher.accessToken, body: { title, description: "" }, expected: 201 })).data.id;
    await request(`/cohorts/${group}/members`, { method: "POST", token: teacher.accessToken, body: { userId: own.user.id }, expected: 204 });
    groups.push(group);
  }
  const meeting = (await request(`/cohorts/${groups[0]}/meetings`, { method: "POST", token: teacher.accessToken,
    body: { startsAt: new Date(Date.now() - 86400000).toISOString(), title: "Aula continuidade", content: "Conteúdo da turma" }, expected: 201 })).data.id;
  await request(`/meetings/${meeting}/attendance`, { method: "PUT", token: teacher.accessToken,
    body: { records: [{ userId: own.user.id, present: true, reason: "Presença anterior ao cancelamento" }] }, expected: 204 });
  await request(`/cohorts/${groups[1]}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  const pdfBody = new FormData(); pdfBody.append("file", new Blob([makePdf()], { type: "application/pdf" }), "continuidade.pdf");
  const upload = await fetch(`${base}/api/v1/lessons/${lesson}/attachments`, { method: "POST", body: pdfBody,
    headers: { Authorization: `Bearer ${teacher.accessToken}`, "X-EducaTech-Client": "native" } });
  check(upload.status, 201); const file = (await upload.json()).id;
  const openSession = (await request(`/assessments/${assessment}/sessions`, { method: "POST", token: own.accessToken })).data;
  const activeSessionStatus = (await request(`/assessment-sessions/${openSession.id}`, { token: own.accessToken })).data;
  check([activeSessionStatus.id, activeSessionStatus.closedAt, activeSessionStatus.attemptId], [openSession.id, null, null]);
  await request(`/assessment-sessions/${openSession.id}`, { token: other.accessToken, expected: 404 });
  await request(`/assessment-sessions/${openSession.id}`, { token: admin.accessToken, expected: 404 });
  const cancelPath = `/academic/users/${own.user.id}/courses/${course}/enrollment`;
  await request(cancelPath, { method: "DELETE", token: teacher.accessToken, expected: 403 });
  await request(cancelPath, { method: "DELETE", token: other.accessToken, expected: 403 });
  await request(cancelPath, { method: "DELETE", token: own.accessToken, expected: 204 });
  await request(cancelPath, { method: "DELETE", token: own.accessToken, expected: 204 });
  check((await request("/me/enrollments", { token: own.accessToken })).data.some((e) => e.courseId === course), false);
  const exported = (await request("/me/export", { token: own.accessToken })).data;
  const canceled = exported.enrollments.find((e) => e.id === enrollment.id);
  check([canceled.learningCycle, canceled.progress, canceled.cancelledAt !== null], [1, 100, true]);
  check(exported.history.enrollmentChanges.map((e) => e.kind), ["enrolled", "cancelled"]);
  check(exported.history.cohortMemberships.map((m) => [m.cohortId, m.leftAt !== null]).sort(), groups.map((id) => [id, true]).sort());
  check(exported.history.attendanceRecords.map((a) => [a.meetingId, a.present]), [[meeting, true]]);
  check(exported.attempts.map((a) => a.id), [attempt.id]);
  check(exported.certificates.map((c) => c.id), certificates.map((c) => c.id));
  const closedSession = exported.history.assessmentSessions.find((s) => s.id === openSession.id);
  check([closedSession.closedAt !== null, closedSession.attemptId], [true, null]);
  check((await request(`/assessment-sessions/${openSession.id}`, { token: own.accessToken })).data, closedSession);
  check((await request("/me/enrollment-changes", { token: own.accessToken })).data, exported.history.enrollmentChanges);
  const performance = (await request("/me/performance", { token: own.accessToken })).data.find((p) => p.courseId === course);
  check([performance.grade, performance.attendance, performance.cancelledAt !== null], [9, 93, true]);
  check((await request(`/academic/users/${own.user.id}/performance`, { token: teacher.accessToken })).data.some((p) => p.courseId === course), true);
  const report = (await request("/reports/courses", { token: teacher.accessToken })).data.find((r) => r.courseId === course);
  check([report.students, report.averageProgress, report.averageScore], [1, 0, null]);
  check((await request(`/courses/${course}/risk`, { token: teacher.accessToken })).data.map((r) => r.userId), [other.user.id]);
  check((await request(`/cohorts/${groups[0]}/candidates`, { token: teacher.accessToken })).data.map((c) => c.id), [other.user.id]);
  for (const path of [`/courses/${course}/lessons`, `/lessons/${lesson}`, `/assessments/${assessment}`, `/courses/${course}/forum`, `/cohorts/${groups[0]}`, `/meetings/${meeting}`])
    await request(path, { token: own.accessToken, expected: 403 });
  await request(`/forum/topics/${topic}`, { token: own.accessToken, expected: 404 });
  const download = await fetch(`${base}/api/v1/attachments/${file}/content`, { headers: { Authorization: `Bearer ${own.accessToken}` } });
  check(download.status, 403); await download.arrayBuffer();
  await request(`/courses/${course}/restart`, { method: "POST", token: own.accessToken, expected: 409 });
  await request(`/assessments/${assessment}/attempts`, { method: "POST", token: own.accessToken,
    body: { operationId: openSession.id, sessionId: openSession.id, answers }, expected: 409 });
  const sync = (await request("/sync", { method: "POST", token: own.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1, kind: "undo" }] } })).data;
  check(sync.results[0].success, false);
  const search = (await request("/search?q=continuidade", { token: own.accessToken })).data;
  check(search.lessons.some((l) => l.id === lesson), false); check(search.topics.some((t) => t.id === topic), false);
  check((await request(`/me/cohorts`, { token: own.accessToken })).data, []);
  check((await request(`/me/attendance`, { token: own.accessToken })).data.map((a) => a.meetingId), [meeting]);
  await request(`/courses/${course}/enrollments`, { method: "POST", token: own.accessToken, expected: 204 });
  const restored = (await request("/me/enrollments", { token: own.accessToken })).data.find((e) => e.courseId === course);
  check([restored.id, restored.learningCycle, restored.progress, restored.cancelledAt], [enrollment.id, 1, 100, null]);
  const restoredExport = (await request("/me/export", { token: own.accessToken })).data;
  check(restoredExport.history.enrollmentChanges.map((e) => e.kind), ["enrolled", "cancelled", "reactivated"]);
  check((await request("/me/enrollment-changes", { token: own.accessToken })).data, restoredExport.history.enrollmentChanges);
  check((await request(`/assessment-sessions/${openSession.id}`, { token: own.accessToken })).data.closedAt !== null, true);
  check((await client.query("SELECT count(*)::int AS total FROM saai.cohort_members WHERE user_id=$1 AND cohort_id=ANY($2::uuid[]) AND left_at IS NULL", [own.user.id, groups])).rows[0].total, 0);
  const coordinatorAccount = await create("Coordenacao Continuidade", "continuity-coord");
  await request(`/academic/users/${coordinatorAccount.user.id}/courses/${course}/enrollment`,
    { method: "DELETE", token: coordinatorAccount.accessToken, expected: 404 });
  await request(`/users/${coordinatorAccount.user.id}/access`, { method: "PUT", token: admin.accessToken, body: { role: "Coordinator", active: true }, expected: 204 });
  const coordinator = (await request("/auth/login", { method: "POST", body: { email: coordinatorAccount.fixtureEmail, password } })).data;
  const otherCancel = `/academic/users/${other.user.id}/courses/${course}/enrollment`;
  await request(otherCancel, { method: "DELETE", token: coordinator.accessToken, expected: 204 });
  const refusedCompletion = (await request("/sync", { method: "POST", token: other.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } })).data;
  check(refusedCompletion.results[0].success, false);
  await request(`/courses/${course}/enrollments`, { method: "POST", token: other.accessToken, expected: 204 });
  const completedOther = (await request("/sync", { method: "POST", token: other.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1 }] } })).data;
  check(completedOther.results[0].success, true);
  await request(otherCancel, { method: "DELETE", token: admin.accessToken, expected: 204 });
  check((await request("/me/enrollments", { token: other.accessToken })).data, []);
  const refusedUndo = (await request("/sync", { method: "POST", token: other.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lesson, learningCycle: 1, kind: "undo" }] } })).data;
  check(refusedUndo.results[0].success, false);
  check((await client.query("SELECT count(*)::int AS total FROM saai.lesson_progress WHERE user_id=$1 AND lesson_id=$2", [other.user.id, lesson])).rows[0].total, 1);

  const dependent = async (owner, name) => (await request("/me/dependents", { method: "POST", token: owner.accessToken,
    body: { name, relationship: "Vínculo autorizado" }, expected: 201 })).data.id;
  const ownDep = await dependent(own, "Dependente Privado Primeiro");
  const activeDep = await dependent(own, "Dependente Privado Segundo");
  const otherDep = await dependent(other, "Dependente de Outro Titular");
  check((await request("/me/dependents", { token: own.accessToken })).data.map((d) => d.id).sort(), [ownDep, activeDep].sort());
  await request(`/me/dependents/${otherDep}`, { method: "PUT", token: own.accessToken, body: { name: "Sem acesso", relationship: null }, expected: 404 });
  await request(`/me/dependents/${ownDep}`, { method: "DELETE", token: admin.accessToken, expected: 404 });
  await request("/me/dependents", { method: "POST", token: own.accessToken, body: { name: " ", relationship: null }, expected: 400 });
  await request("/me/dependents", { method: "POST", token: own.accessToken, body: { name: "Inválido", ownerId: other.user.id }, expected: 400 });
  await request(`/me/dependents/${ownDep}`, { method: "PUT", token: own.accessToken, body: { name: "Dependente Privado Atualizado", relationship: null }, expected: 204 });
  await request(`/me/dependents/${ownDep}`, { method: "DELETE", token: own.accessToken, expected: 204 });
  await request(`/me/dependents/${ownDep}`, { method: "DELETE", token: own.accessToken, expected: 204 });
  await request(`/me/dependents/${ownDep}`, { method: "PUT", token: own.accessToken, body: { name: "Não reabre", relationship: null }, expected: 409 });
  const ownHistory = (await request("/me/export", { token: own.accessToken })).data.history;
  check(ownHistory.dependents.map((d) => [d.id, d.archived]), [[ownDep, true], [activeDep, false]]);
  check(ownHistory.dependents.some((d) => d.id === otherDep), false);
  const otherHistory = (await request("/me/export", { token: other.accessToken })).data.history;
  check(otherHistory.dependents.map((d) => d.id), [otherDep]);
  check(otherHistory.enrollmentChanges.some((e) => e.enrollmentId === enrollment.id), false);
  const adminHistory = (await request("/me/export", { token: admin.accessToken })).data.history;
  check(adminHistory.dependents.some((d) => [ownDep, activeDep, otherDep].includes(d.id)), false);
  check(adminHistory.enrollmentChanges.some((e) => e.enrollmentId === enrollment.id), false);
  check((await client.query("SELECT has_table_privilege('educatech_app','saai.dependents','INSERT,UPDATE,DELETE') AS allowed")).rows[0].allowed, false);
  check((await client.query("SELECT has_table_privilege('educatech_app','saai.enrollment_changes','INSERT,UPDATE,DELETE') AS allowed")).rows[0].allowed, false);
  const audit = JSON.stringify((await client.query("SELECT old_data,new_data FROM saai.audit_log WHERE table_name='dependents'", [])).rows);
  for (const value of ["Dependente Privado", "Dependente de Outro", "Vínculo autorizado"]) check(audit.includes(value), false);
  await request("/auth/delete-account", { method: "POST", token: own.accessToken, body: { password }, expected: 204 });
  check((await client.query("SELECT name,relationship,archived,removed_at IS NOT NULL AS removed FROM saai.dependents WHERE owner_id=$1 ORDER BY id", [own.user.id])).rows,
    [{ name: null, relationship: null, archived: true, removed: true }, { name: null, relationship: null, archived: true, removed: true }]);
  check((await request("/me/dependents", { token: other.accessToken })).data.map((d) => d.id), [otherDep]);
  await request("/me/dependents", { token: own.accessToken, expected: 401 });
  await request("/me/dependents?page=0", { token: other.accessToken, expected: 400 });
  return checks;
}
