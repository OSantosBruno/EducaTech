// Funções puras da fila offline, compartilhadas pelos testes; operações reconhecidas são removidas por ID.
// Cada operação tem kind "complete" (padrão, inclusive em filas antigas sem o campo) ou "undo".
const kindOf = (operation) => operation.kind ?? "complete";

// Kind da última operação pendente da atividade no ciclo; null quando não há nada na fila.
export function pendingKind(queue, lessonId, learningCycle = 1) {
  for (let index = queue.length - 1; index >= 0; index--) {
    const item = queue[index];
    if (
      item.lessonId === lessonId &&
      (item.learningCycle ?? 1) === learningCycle
    )
      return kindOf(item);
  }
  return null;
}

// Repetir o mesmo pedido não cria operação nova. Pedidos alternados são acrescentados no fim,
// sem cancelar os anteriores, porque um deles pode já estar sendo enviado ao servidor.
export function enqueue(queue, operation) {
  if (
    pendingKind(queue, operation.lessonId, operation.learningCycle ?? 1) ===
    kindOf(operation)
  )
    return queue;
  return [...queue, operation];
}

// Desfazer recusado pela regra (certificado, atividade posterior) é definitivo:
// sai da fila junto com os sucessos. Conclusões recusadas continuam para nova tentativa.
export function acknowledge(latestQueue, results) {
  const removed = new Set(
    results.filter((item) => item.success).map((item) => item.operationId),
  );
  for (const refused of refusedUndos(latestQueue, results))
    removed.add(refused.operationId);
  return latestQueue.filter((item) => !removed.has(item.operationId));
}

// Recusas de desfazer, com a mensagem do servidor, para a interface avisar o aluno.
export function refusedUndos(latestQueue, results) {
  const undos = new Map(
    latestQueue
      .filter((item) => kindOf(item) === "undo")
      .map((item) => [item.operationId, item]),
  );
  return results
    .filter((item) => !item.success && undos.has(item.operationId))
    .map((item) => {
      const operation = undos.get(item.operationId);
      return {
        operationId: item.operationId,
        lessonId: operation.lessonId,
        learningCycle: operation.learningCycle ?? 1,
        error: item.error ?? null,
      };
    });
}
