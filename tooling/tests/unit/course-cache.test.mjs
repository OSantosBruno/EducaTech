import test from "node:test";
import assert from "node:assert/strict";
import {
  CacheInvalidatedError,
  createCourseCache,
} from "../../../mobile/src/course-cache.mjs";

function setup() {
  const entries = new Map();
  let lock = Promise.resolve();
  const exclusive = (action) => {
    const next = lock.then(action, action);
    lock = next.catch(() => {});
    return next;
  };
  const key = (user, name) => `${user}.${name}`;
  const cache = createCourseCache({
    key,
    exclusive,
    storage: {
      getItem: async (name) => entries.get(name) ?? null,
      setItem: async (name, value) => { entries.set(name, value); },
      getAllKeys: async () => [...entries.keys()],
      multiRemove: async (names) => { for (const name of names) entries.delete(name); },
    },
  });
  return { cache, entries, key };
}

function deferred() {
  let resolve;
  let reject;
  const promise = new Promise((yes, no) => { resolve = yes; reject = no; });
  return { promise, resolve, reject };
}

test("reiniciar invalida só progresso e atividades da disciplina, sem apagar fila ou histórico", async () => {
  const { cache, entries, key } = setup();
  const saved = {
    "lessons-a": [{ id: "one", completed: true }],
    "assessments-a": [{ id: "quiz", available: true }],
    "lesson-one": { id: "one", courseId: "a", completed: true },
    "lesson-archived": { id: "archived", courseId: "a", completed: true },
    enrollments: [{ courseId: "a", progress: 100 }],
    performance: [{ courseId: "a", progress: 100 }],
    queue: [{ lessonId: "other", operationId: "pending" }],
    attempts: [{ id: "attempt" }],
    certificates: [{ id: "certificate" }],
    "lessons-b": [{ id: "other", completed: true }],
    "lesson-other": { id: "other", courseId: "b", completed: true },
  };
  for (const [name, data] of Object.entries(saved)) entries.set(key("u", name), JSON.stringify(data));
  entries.set(key("other-user", "lessons-a"), "[]");

  await cache.invalidateCourse("u", "a");

  for (const name of ["lessons-a", "assessments-a", "lesson-one", "lesson-archived", "enrollments", "performance"])
    assert.equal(entries.has(key("u", name)), false, name);
  for (const name of ["queue", "attempts", "certificates", "lessons-b", "lesson-other"])
    assert.deepEqual(JSON.parse(entries.get(key("u", name))), saved[name], name);
  assert.equal(entries.get(key("other-user", "lessons-a")), "[]");
});

test("resposta anterior ao reinício não restaura o cache nem pode ser aplicada depois", async () => {
  const { cache, entries, key } = setup();
  const request = deferred();
  const loading = cache.cachedCourse("u", "a", "lesson-one", () => request.promise);
  await cache.invalidateCourse("u", "a");
  request.resolve({ courseId: "a", completed: true, learningCycle: 1 });
  await assert.rejects(loading, CacheInvalidatedError);
  assert.equal(entries.has(key("u", "lesson-one")), false);

  const result = await cache.cachedCourse("u", "a", "lessons", async () => [{ learningCycle: 2 }]);
  await cache.invalidateCourse("u", "a");
  assert.throws(() => result.data, CacheInvalidatedError);
});

test("resumo já recebido mas ainda aguardando outra resposta não reaplica o ciclo antigo", async () => {
  const { cache } = setup();
  const result = await cache.cached("u", "enrollments", async () => [{ learningCycle: 1 }]);
  await cache.invalidateCourse("u", "a");
  assert.throws(() => result.data, CacheInvalidatedError);
});

test("falha de uma leitura antiga não usa fallback do ciclo anterior após o reinício", async () => {
  const { cache, entries, key } = setup();
  entries.set(key("u", "lessons-a"), JSON.stringify([{ learningCycle: 1 }]));
  const request = deferred();
  const loading = cache.cachedCourse("u", "a", "lessons", () => request.promise);
  await cache.invalidateCourse("u", "a");
  request.reject(new TypeError("offline"));
  await assert.rejects(loading, CacheInvalidatedError);
});

test("leitura offline continua disponível antes do reinício e recebe só dados reais do novo ciclo depois", async () => {
  const { cache } = setup();
  await cache.cachedCourse("u", "a", "lessons", async () => [{ completed: true, learningCycle: 1 }]);
  const offline = async () => { throw new TypeError("offline"); };
  assert.equal((await cache.cachedCourse("u", "a", "lessons", offline)).data[0].completed, true);
  await cache.invalidateCourse("u", "a");
  await assert.rejects(cache.cachedCourse("u", "a", "lessons", offline), TypeError);
  const actual = [{ completed: false, available: true, learningCycle: 2 }];
  await cache.cachedCourse("u", "a", "lessons", async () => actual);
  assert.deepEqual((await cache.cachedCourse("u", "a", "lessons", offline)).data, actual);
});
