interface CacheStorage {
  getItem(name: string): Promise<string | null>;
  setItem(name: string, value: string): Promise<unknown>;
  getAllKeys(): Promise<readonly string[]>;
  multiRemove(names: readonly string[]): Promise<unknown>;
}
interface Cached<T> {
  readonly data: T;
  offline: boolean;
}
type CourseResource = "lessons" | "assessments" | `lesson-${string}`;

export class CacheInvalidatedError extends Error {}
export function createCourseCache(options: {
  storage: CacheStorage;
  key: (user: string, name: string) => string;
  exclusive: <T>(action: () => Promise<T>) => Promise<T>;
}): {
  cached<T>(user: string, name: string, fetcher: () => Promise<T>): Promise<Cached<T>>;
  readCached<T>(user: string, name: string): Promise<T | null>;
  cachedCourse<T>(user: string, course: string, name: CourseResource, fetcher: () => Promise<T>): Promise<Cached<T>>;
  readCourseCached<T>(user: string, course: string, name: CourseResource): Promise<T | null>;
  courseRevision(user: string, course: string): number;
  invalidateCourse(user: string, course: string): Promise<void>;
  guard(user: string, name: string): () => void;
};
