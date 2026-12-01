import AsyncStorage from "@react-native-async-storage/async-storage";
import * as Crypto from "expo-crypto";
import { api, ApiError, getSession } from "./api";
import { enqueue, acknowledge, refusedUndos } from "./sync-core.mjs";
import { CacheInvalidatedError, createCourseCache } from "./course-cache.mjs";
import type {
  Operation,
  OperationKind,
  SyncOutcome,
  SyncResult,
} from "./types";

const key = (user: string, name: string) => `educatech.v1.${user}.${name}`;
let storageLock: Promise<unknown> = Promise.resolve();
function exclusive<T>(action: () => Promise<T>): Promise<T> {
  const next = storageLock.then(action, action);
  storageLock = next.catch(() => {});
  return next;
}
const cache = createCourseCache({ storage: AsyncStorage, key, exclusive });
export const cached = cache.cached;
export const readCached = cache.readCached;
export const cachedCourse = cache.cachedCourse;
export const readCourseCached = cache.readCourseCached;
export const courseCacheRevision = cache.courseRevision;
export async function pending(user: string): Promise<Operation[]> {
  return JSON.parse(
    (await AsyncStorage.getItem(key(user, "queue"))) || "[]",
  ) as Operation[];
}
// A leitura final da fila e a mutação dividem o bloqueio das gravações locais.
// A revisão muda antes de liberar o bloqueio: uma ação antiga não entra depois.
async function changeCourse(
  user: string,
  courseId: string,
  path: string,
  method: "POST" | "DELETE",
  confirmedOtherOperationIds?: readonly string[],
) {
  const confirmed = confirmedOtherOperationIds
    ? new Set(confirmedOtherOperationIds)
    : null;
  const { invalidated } = await exclusive(async () => {
    if (confirmed) {
      const latest = await pending(user);
      if (latest.some((operation) => !confirmed.has(operation.operationId)))
        throw new Error(
          "Há operações novas ou não confirmadas. Sincronize as pendências desta disciplina antes de continuar; a fila foi preservada.",
        );
    }
    if (getSession()?.user.id !== user)
      throw new ApiError("A conta foi alterada durante a solicitação.", 409);
    await api<void>(path, method, undefined, false);
    return { invalidated: cache.invalidateCourse(user, courseId) };
  });
  try {
    await invalidated;
    return { cacheError: null };
  } catch (cacheError) {
    // A mutação já foi confirmada; não alegar falha nem repetir a solicitação.
    return { cacheError };
  }
}
export function restartCourse(
  user: string,
  courseId: string,
  confirmedOtherOperationIds: readonly string[],
) {
  return changeCourse(user, courseId, `/courses/${courseId}/restart`, "POST",
    confirmedOtherOperationIds);
}
export function cancelCourseEnrollment(
  user: string,
  courseId: string,
  confirmedOtherOperationIds: readonly string[],
) {
  return changeCourse(user, courseId,
    `/academic/users/${user}/courses/${courseId}/enrollment`, "DELETE",
    confirmedOtherOperationIds);
}
export function enrollCourse(user: string, courseId: string) {
  return changeCourse(user, courseId, `/courses/${courseId}/enrollments`, "POST");
}
export async function queueLesson(
  user: string,
  courseId: string,
  lessonId: string,
  learningCycle = 1,
  kind: OperationKind = "complete",
) {
  const revision = cache.courseRevision(user, courseId);
  return exclusive(async () => {
    const queue = await pending(user);
    if (revision !== cache.courseRevision(user, courseId))
      throw new CacheInvalidatedError();
    if (queue.length >= 1000)
      throw new Error("Sincronize as operações pendentes antes de continuar.");
    await AsyncStorage.setItem(
      key(user, "queue"),
      JSON.stringify(
        enqueue(queue, {
          operationId: Crypto.randomUUID(),
          lessonId,
          learningCycle,
          kind,
        }),
      ),
    );
  });
}
const inFlight = new Map<string, Promise<SyncOutcome | null>>();
export function sync(user: string): Promise<SyncOutcome | null> {
  if (!inFlight.has(user))
    inFlight.set(
      user,
      (async () => {
        const ensureCurrent = cache.guard(user, "enrollments");
        const batch = (await pending(user)).slice(0, 100);
        if (!batch.length) return null;
        const result = await api<SyncResult>("/sync", "POST", {
          operations: batch,
        });
        const refused = await exclusive(async () => {
          const latest = await pending(user);
          await AsyncStorage.setItem(
            key(user, "queue"),
            JSON.stringify(acknowledge(latest, result.results)),
          );
          ensureCurrent();
          await AsyncStorage.setItem(
            key(user, "enrollments"),
            JSON.stringify(result.enrollments),
          );
          return refusedUndos(latest, result.results);
        });
        ensureCurrent();
        return {
          get result() {
            ensureCurrent();
            return result;
          },
          refusedUndos: refused,
        };
      })().finally(() => {
        inFlight.delete(user);
      }),
    );
  return inFlight.get(user)!;
}
export async function clearUserData(user: string) {
  await exclusive(async () => {
    const keys = (await AsyncStorage.getAllKeys()).filter((item) =>
      item.startsWith(`educatech.v1.${user}.`),
    );
    await AsyncStorage.multiRemove(keys);
  });
}
