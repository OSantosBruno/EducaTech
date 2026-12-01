import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";

export async function checkRichText({ request, client, admin, registerConfirmed }) {
  let checks = 0;
  const check = (actual, expected) => { assert.deepEqual(actual, expected); checks++; };
  const course = (await request("/courses", { method: "POST", token: admin.accessToken,
    body: { title: "Formatos de teste", description: "Verificação isolada de apresentação", published: true, sequential: true }, expected: 201 })).data.id;
  const source = "# Bloco de teste\n\n**destaque** e *ênfase*.\n\n- primeiro\n- segundo\n\n> citação\n\n`a < b`\n\n```text\n<valor> & texto\n```\n\n[referência](https://example.org/referencia)";
  const input = (content, contentFormat) => ({ moduleTitle: "Unidade de teste", title: "Atividade de teste", content, position: 1,
    ...(contentFormat === undefined ? {} : { contentFormat }) });
  const create = async (body) => (await request(`/courses/${course}/lessons`, { method: "POST", token: admin.accessToken, body, expected: 201 })).data.id;
  const lesson = await create(input(source, "markdown"));
  const rendered = (await request(`/lessons/${lesson}`, { token: admin.accessToken })).data;
  check([rendered.content, rendered.contentFormat], [source, "markdown"]);
  for (const fragment of ["<h2>", "<strong>destaque</strong>", "<em>ênfase</em>", "<ul>", "<blockquote>", "<pre><code", "&lt;valor&gt;", "https://example.org/referencia"])
    check(rendered.contentHtml.includes(fragment), true);
  check(/<h1\b/i.test(rendered.contentHtml), false);
  const literal = "**literal** <b>não é HTML</b>";
  const plainId = await create(input(literal));
  const plain = (await request(`/lessons/${plainId}`, { token: admin.accessToken })).data;
  check([plain.content, plain.contentFormat, plain.contentHtml], [literal, "plain", null]);
  for (const contentFormat of ["html", "MARKDOWN", null])
    await request(`/courses/${course}/lessons`, { method: "POST", token: admin.accessToken, body: input(source, contentFormat), expected: 400 });
  const indented = "    linha <valor> & texto";
  const indentedId = await create(input(indented, "markdown"));
  const code = (await request(`/lessons/${indentedId}`, { token: admin.accessToken })).data;
  check(code.content, indented); check(code.contentHtml.includes("<pre><code>"), true);
  const hostile = "[x](javascript:alert%281%29) [d](data:text/html,x) [f](file:///teste) [r](//example.org/externo) [l](/relativo) [h](http://example.org)\n\n![imagem](https://example.org/imagem.png)\n\n<script>alert(1)</script><img src=x onerror=alert(1)><iframe src=\"https://example.org\"></iframe><svg onload=alert(1)></svg>";
  const hostileId = await create(input(hostile, "markdown"));
  const safe = (await request(`/lessons/${hostileId}`, { token: admin.accessToken })).data.contentHtml;
  check(/<(?:script|img|iframe|svg|math|style|object|embed)\b/i.test(safe), false);
  const tags = safe.match(/<[a-z][^>]*>/gi) || [];
  check(tags.some((tag) => /\s(?:on\w+|style)\s*=/i.test(tag)), false);
  check(tags.filter((tag) => /^<a\b/i.test(tag)).some((tag) => /\bhref\s*=/i.test(tag)), false);

  const password = "uma frase segura para guardar meus textos";
  const own = await registerConfirmed({ name: "Titular Formatos", email: `form-${randomUUID()}@educatech.test`, password });
  const other = await registerConfirmed({ name: "Outra Pessoa Formatos", email: `fout-${randomUUID()}@educatech.test`, password });
  for (const learner of [own, other]) await request(`/courses/${course}/enrollments`, { method: "POST", token: learner.accessToken, expected: 204 });
  check((await request(`/lessons/${lesson}`, { token: own.accessToken })).data.contentHtml, rendered.contentHtml);
  const locked = (await request(`/lessons/${plainId}`, { token: own.accessToken })).data;
  check([locked.available, locked.content, locked.contentHtml], [false, "", null]);
  const lockedMarkdown = (await request(`/courses/${course}/lessons`, { token: own.accessToken })).data.find((l) => l.id === hostileId);
  check([lockedMarkdown.available, lockedMarkdown.content, lockedMarkdown.contentHtml], [false, "", null]);
  await request(`/lessons/${lesson}`, { method: "PUT", token: own.accessToken, body: input("Alteração indevida", "markdown"), expected: 403 });
  const topic = (await request(`/courses/${course}/forum`, { method: "POST", token: own.accessToken,
    body: { title: "Tópico de formatos", body: source, contentFormat: "markdown" }, expected: 201 })).data.id;
  const readTopic = async (token) => (await request(`/forum/topics/${topic}`, { token })).data;
  let detail = await readTopic(own.accessToken); const post = detail.posts[0].id;
  check([detail.posts[0].body, detail.posts[0].contentFormat], [source, "markdown"]);
  check(detail.posts[0].bodyHtml.includes("<strong>destaque</strong>"), true);
  const secondBody = "**segunda versão**";
  await request(`/forum/posts/${post}`, { method: "PUT", token: own.accessToken, body: { body: secondBody, contentFormat: "markdown" }, expected: 204 });
  await request(`/forum/posts/${post}`, { method: "PUT", token: own.accessToken, body: { body: secondBody, contentFormat: "plain" }, expected: 204 });
  detail = await readTopic(own.accessToken);
  check([detail.posts[0].body, detail.posts[0].contentFormat, detail.posts[0].bodyHtml], [secondBody, "plain", null]);
  await request(`/forum/posts/${post}`, { method: "PUT", token: other.accessToken, body: { body: source, contentFormat: "markdown" }, expected: 403 });
  await request(`/forum/topics/${topic}/posts`, { method: "POST", token: own.accessToken, body: { body: source, contentFormat: "html" }, expected: 400 });
  await request(`/forum/posts/${post}`, { method: "PUT", token: own.accessToken, body: { body: secondBody, contentFormat: "markdown" }, expected: 204 });
  await request(`/forum/posts/${post}/hide`, { method: "POST", token: own.accessToken, body: {}, expected: 204 });
  const hidden = (await readTopic(other.accessToken)).posts.find((p) => p.id === post);
  check([hidden.hidden, hidden.body, hidden.bodyHtml], [true, null, null]);
  const foreignBody = "**Texto de outro titular**";
  await request(`/forum/topics/${topic}/posts`, { method: "POST", token: other.accessToken, body: { body: foreignBody, contentFormat: "markdown" }, expected: 201 });
  const history = (await request("/me/export", { token: own.accessToken })).data.history;
  check(history.forumPosts.map((p) => [p.id, p.body, p.contentFormat]), [[post, secondBody, "markdown"]]);
  check(history.forumRevisions.map((r) => [r.postId, r.body, r.contentFormat]),
    [[post, source, "markdown"], [post, secondBody, "markdown"], [post, secondBody, "plain"]]);
  check(JSON.stringify(history).includes(foreignBody), false);
  check((await client.query("SELECT has_table_privilege('educatech_app','saai.forum_post_revisions','SELECT') AS allowed")).rows[0].allowed, false);
  await request(`/academic/users/${own.user.id}/courses/${course}/enrollment`, { method: "DELETE", token: own.accessToken, expected: 204 });
  await request(`/lessons/${lesson}`, { token: own.accessToken, expected: 403 });
  await request(`/forum/topics/${topic}`, { token: own.accessToken, expected: 404 });
  return checks;
}
