// Tipos das funções puras de sync-core.mjs (o .mjs é usado também pelos testes em Node).
import type { Operation, OperationKind, RefusedUndo, SyncItem } from "./types";

export function pendingKind(
  queue: readonly Operation[],
  lessonId: string,
  learningCycle?: number,
): OperationKind | null;
export function enqueue(
  queue: readonly Operation[],
  operation: Operation,
): Operation[];
export function acknowledge(
  latestQueue: readonly Operation[],
  results: readonly SyncItem[],
): Operation[];
export function refusedUndos(
  latestQueue: readonly Operation[],
  results: readonly SyncItem[],
): RefusedUndo[];
