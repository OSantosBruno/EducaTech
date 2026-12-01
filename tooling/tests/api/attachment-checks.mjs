import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { makePdf } from "../pdf-fixture.mjs";

export async function checkAttachments({ request, base, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const teacher = await registerConfirmed({ name: "Docente dos Materiais", email: `files-teacher-${randomUUID()}@educatech.edu.br`, password: "uma frase longa para organizar documentos" });
  const outsider = await registerConfirmed({ name: "Docente de Outra Equipe", email: `files-outsider-${randomUUID()}@educatech.edu.br`, password: "uma frase longa para acompanhar conteudos" });
  const learner = await registerConfirmed({ name: "Aluno dos Materiais", email: `files-student-${randomUUID()}@educatech.test`, password: "uma frase longa para estudar documentos" });
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Materiais de apoio", description: "Anexos de atividades", published: true, sequential: true }, expected: 201 })).data.id;
  await request(`/teachers/${teacher.user.id}/courses`, { method: "PUT", token: admin.accessToken, body: { courseIds: [course] }, expected: 204 });
  const lessons = [];
  for (const position of [1, 2]) lessons.push((await request(`/courses/${course}/lessons`, { method: "POST", token: teacher.accessToken,
    body: { moduleTitle: "Documentos", title: `Atividade ${position}`, content: "Conteúdo da atividade", position }, expected: 201 })).data.id);
  const pdf = makePdf();
  const upload = async (lesson, bytes = pdf, { token = teacher.accessToken, expected = 201, name = "material.pdf", type = "application/pdf", copies = 1 } = {}) => {
    const body = new FormData();
    const file = new Blob([bytes], { type });
    for (let index = 0; index < copies; index++) body.append("file", file, name);
    const response = await fetch(`${base}/api/v1/lessons/${lesson}/attachments`, { method: "POST", body,
      headers: { Authorization: `Bearer ${token}`, "X-EducaTech-Client": "native" } });
    const text = await response.text();
    const data = text ? JSON.parse(text) : null;
    assert.equal(response.status, expected, `Upload de PDF: ${JSON.stringify(data)}`); checks++;
    return data;
  };
  const download = async (id, token, expected = 200) => {
    const response = await fetch(`${base}/api/v1/attachments/${id}/content`, {
      headers: { Authorization: `Bearer ${token}`, "X-EducaTech-Client": "native" } });
    assert.equal(response.status, expected, "Download autorizado do material"); checks++;
    if (expected !== 200) { await response.arrayBuffer(); return null; }
    check(response.headers.get("content-type"), "application/octet-stream");
    assert.match(response.headers.get("content-disposition"), /^attachment;/); checks++;
    check(response.headers.get("x-content-type-options"), "nosniff");
    assert.match(response.headers.get("content-security-policy"), /sandbox/); checks++;
    assert.match(response.headers.get("cache-control"), /no-store/); checks++;
    return Buffer.from(await response.arrayBuffer());
  };
  const first = (await upload(lessons[0], pdf, { name: "../../material\u202e.html", type: "application/octet-stream" })).id;
  const list = (await request(`/lessons/${lessons[0]}/attachments`, { token: teacher.accessToken })).data;
  check([list.canManage, list.items.map((f) => f.id)], [true, [first]]);
  check(list.items[0].byteLength, pdf.length);
  assert.doesNotMatch(list.items[0].fileName, /[\\/\u0000-\u001f\u202a-\u202e]/); checks++;
  assert.match(list.items[0].fileName, /\.pdf$/); checks++;
  check(await download(first, teacher.accessToken), pdf);
  await request(`/lessons/${lessons[0]}/attachments`, { token: learner.accessToken, expected: 403 });
  await download(first, learner.accessToken, 403);
  await request(`/lessons/${lessons[0]}/attachments`, { token: outsider.accessToken, expected: 403 });
  await download(first, outsider.accessToken, 403);
  await upload(lessons[0], pdf, { token: outsider.accessToken, expected: 403 });
  await request(`/attachments/${first}`, { method: "DELETE", token: outsider.accessToken, expected: 403 });
  await upload(lessons[0], Buffer.from("<html><script>alert(1)</script></html>"), { expected: 415 });
  await upload(lessons[0], Buffer.alloc(0), { expected: 400 });
  await upload(lessons[0], pdf, { copies: 2, expected: 400 });
  const oversized = Buffer.alloc(10485761, 32); oversized.write("%PDF-1.4\n"); oversized.write("%%EOF\n", oversized.length - 6);
  await upload(lessons[0], oversized, { expected: 413 });
  check((await request(`/lessons/${lessons[0]}/attachments`, { token: teacher.accessToken })).data.items.map((f) => f.id), [first]);
  await request(`/courses/${course}/enrollments`, { method: "POST", token: learner.accessToken, expected: 204 });
  check((await request(`/lessons/${lessons[0]}/attachments`, { token: learner.accessToken })).data.canManage, false);
  check(await download(first, learner.accessToken), pdf);
  await upload(lessons[0], pdf, { token: learner.accessToken, expected: 403 });
  await request(`/attachments/${first}`, { method: "DELETE", token: learner.accessToken, expected: 403 });
  const second = (await upload(lessons[1], makePdf("Outra atividade"))).id;
  await request(`/lessons/${lessons[1]}/attachments`, { token: learner.accessToken, expected: 403 });
  await download(second, learner.accessToken, 403);
  await request("/sync", { method: "POST", token: learner.accessToken,
    body: { operations: [{ operationId: randomUUID(), lessonId: lessons[0], learningCycle: 1, kind: "complete" }] } });
  check((await request(`/lessons/${lessons[1]}/attachments`, { token: learner.accessToken })).data.items.map((f) => f.id), [second]);
  const institutional = (await upload(lessons[0], makePdf("Material institucional"), { token: admin.accessToken })).id;
  await request(`/attachments/${first}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  await request(`/attachments/${first}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  const studentList = (await request(`/lessons/${lessons[0]}/attachments`, { token: learner.accessToken })).data.items;
  check(studentList.map((f) => f.id), [institutional]);
  await download(first, learner.accessToken, 404);
  check(await download(first, teacher.accessToken), pdf);
  const exported = (await request("/me/export", { token: teacher.accessToken })).data.history.authoredAttachments;
  check(exported.map((f) => [f.id, f.archived]), [[first, true], [second, false]]);
  check(exported.some((f) => "content" in f || "createdBy" in f), false);
  check((await request("/me/export", { token: learner.accessToken })).data.history.authoredAttachments, []);
  check((await request("/me/export", { token: admin.accessToken })).data.history.authoredAttachments.map((f) => f.id), [institutional]);
  await assert.rejects(client.query("UPDATE saai.lesson_attachment_files SET content=$2 WHERE attachment_id=$1", [first, makePdf("Alteracao proibida")]), { code: "P0001" }); checks++;
  check((await client.query("SELECT content FROM saai.lesson_attachment_files WHERE attachment_id=$1", [first])).rows[0].content, pdf);
  await request(`/lessons/${lessons[1]}`, { method: "DELETE", token: teacher.accessToken, expected: 204 });
  await upload(lessons[1], pdf, { expected: 409 });
  await download(second, learner.accessToken, 404);
  await request(`/lessons/${lessons[0]}/attachments?page=0`, { token: teacher.accessToken, expected: 400 });
  await request(`/lessons/${lessons[0]}/attachments`, { expected: 401 });
  return checks;
}
