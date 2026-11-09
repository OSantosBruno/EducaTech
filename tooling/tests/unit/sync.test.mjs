import test from "node:test";
import assert from "node:assert/strict";
import {
  enqueue,
  acknowledge,
  pendingKind,
  refusedUndos,
} from "../../../mobile/src/sync-core.mjs";

test("uma aula pode ter operações diferentes em ciclos de estudo distintos", () => {
  const previous = { operationId: "a", lessonId: "lesson-1", learningCycle: 1 };
  const current = { operationId: "b", lessonId: "lesson-1", learningCycle: 2 };
  assert.deepEqual(enqueue([previous], current), [previous, current]);
  assert.deepEqual(enqueue([previous], { ...previous, operationId: "c" }), [
    previous,
  ]);
});

test("concluir a mesma aula offline não cria duas operações", () => {
  const original = [{ operationId: "a", lessonId: "lesson-1" }];
  assert.deepEqual(
    enqueue(original, { operationId: "b", lessonId: "lesson-1" }),
    original,
  );
});
test("confirmações removem apenas sucessos e preservam falhas e novas operações concorrentes", () => {
  const queue = [
    { operationId: "a", lessonId: "1" },
    { operationId: "b", lessonId: "2" },
    { operationId: "c", lessonId: "3" },
  ];
  assert.deepEqual(
    acknowledge(queue, [
      { operationId: "a", success: true },
      { operationId: "b", success: false },
    ]),
    queue.slice(1),
  );
  assert.equal(queue.length, 3);
});
test("respostas fora do lote ou repetidas não removem outras operações", () => {
  const queue = [{ operationId: "a", lessonId: "1" }];
  assert.deepEqual(
    acknowledge(queue, [{ operationId: "b", success: true }]),
    queue,
  );
  assert.deepEqual(acknowledge(queue, []), queue);
});

test("concluir e desfazer alternados são acrescentados no fim, sem cancelar operações", () => {
  const complete = { operationId: "a", lessonId: "1", kind: "complete" };
  const undo = { operationId: "b", lessonId: "1", kind: "undo" };
  const again = { operationId: "c", lessonId: "1" };
  const queue = enqueue(enqueue([complete], undo), again);
  assert.deepEqual(queue, [complete, undo, again]);
  assert.equal(pendingKind(queue, "1"), "complete");
  assert.equal(pendingKind([complete, undo], "1"), "undo");
  assert.equal(pendingKind(queue, "2"), null);
  assert.equal(pendingKind(queue, "1", 2), null);
});

test("repetir o mesmo pedido em sequência é ignorado", () => {
  const queue = [
    { operationId: "a", lessonId: "1" },
    { operationId: "b", lessonId: "1", kind: "undo" },
  ];
  assert.equal(
    enqueue(queue, { operationId: "c", lessonId: "1", kind: "undo" }),
    queue,
  );
  // Outra atividade no meio não muda a comparação com a última operação da mesma atividade.
  const mixed = [...queue, { operationId: "d", lessonId: "2" }];
  assert.equal(
    enqueue(mixed, { operationId: "e", lessonId: "1", kind: "undo" }),
    mixed,
  );
});

test("desfazer recusado sai da fila e devolve a mensagem do servidor", () => {
  const queue = [
    { operationId: "a", lessonId: "1", learningCycle: 2, kind: "undo" },
    { operationId: "b", lessonId: "2" },
  ];
  const results = [
    { operationId: "a", success: false, error: "Certificado já emitido." },
  ];
  assert.deepEqual(acknowledge(queue, results), [queue[1]]);
  assert.deepEqual(refusedUndos(queue, results), [
    {
      operationId: "a",
      lessonId: "1",
      learningCycle: 2,
      error: "Certificado já emitido.",
    },
  ]);
});

test("conclusão recusada continua na fila e não gera aviso de desfazer", () => {
  const queue = [{ operationId: "a", lessonId: "1", kind: "complete" }];
  const results = [
    { operationId: "a", success: false, error: "Atividade bloqueada." },
  ];
  assert.deepEqual(acknowledge(queue, results), queue);
  assert.deepEqual(refusedUndos(queue, results), []);
});
