// A revisão impede respostas antigas de repor o ciclo anterior, inclusive quando
// a resposta já chegou mas o consumidor ainda aguarda outras requisições.
export class CacheInvalidatedError extends Error {
  constructor() {
    super("O ciclo de estudo foi atualizado. Recarregue os dados da disciplina.");
    this.name = "CacheInvalidatedError";
  }
}

export function createCourseCache({ storage, key, exclusive }) {
  const revisions = new Map();
  const courses = new Map();
  const revision = (name) => revisions.get(name) ?? 0;
  const courseRevision = (user, course) => courses.get(key(user, course)) ?? 0;
  const courseName = (course, name) =>
    name === "lessons" || name === "assessments" ? `${name}-${course}` : name;

  function guard(user, name, course) {
    const nameKey = key(user, name);
    const saved = revision(nameKey);
    const cycle = course === undefined ? null : courseRevision(user, course);
    return () => {
      if (saved !== revision(nameKey) ||
          (course !== undefined && cycle !== courseRevision(user, course)))
        throw new CacheInvalidatedError();
    };
  }

  function result(data, offline, ensureCurrent) {
    return {
      get data() {
        ensureCurrent();
        return data;
      },
      offline,
    };
  }

  async function load(user, name, fetcher, course) {
    const ensureCurrent = guard(user, name, course);
    try {
      const data = await fetcher();
      ensureCurrent();
      await exclusive(async () => {
        ensureCurrent();
        await storage.setItem(key(user, name), JSON.stringify(data));
        ensureCurrent();
      });
      return result(data, false, ensureCurrent);
    } catch (error) {
      ensureCurrent();
      // Autorização/validação e invalidação nunca são escondidas pelo cache.
      if (error instanceof CacheInvalidatedError ||
          (typeof error === "object" && error && "status" in error)) throw error;
      const stored = await storage.getItem(key(user, name));
      ensureCurrent();
      if (!stored) throw error;
      return result(JSON.parse(stored), true, ensureCurrent);
    }
  }

  async function read(user, name, course) {
    const ensureCurrent = guard(user, name, course);
    const stored = await storage.getItem(key(user, name));
    ensureCurrent();
    return stored ? JSON.parse(stored) : null;
  }

  async function invalidateCourse(user, course) {
    courses.set(key(user, course), courseRevision(user, course) + 1);
    const names = [
      `lessons-${course}`,
      `assessments-${course}`,
      "enrollments",
      "performance",
    ];
    for (const name of names) {
      const nameKey = key(user, name);
      revisions.set(nameKey, revision(nameKey) + 1);
    }
    await exclusive(async () => {
      const remove = names.map((name) => key(user, name));
      const details = (await storage.getAllKeys()).filter((name) =>
        name.startsWith(key(user, "lesson-")),
      );
      // Inclui atividades que saíram da lista publicada desde o último acesso.
      for (const name of details) {
        const stored = await storage.getItem(name);
        if (stored && JSON.parse(stored).courseId === course) remove.push(name);
      }
      await storage.multiRemove(remove);
    });
  }

  return {
    cached: (user, name, fetcher) => load(user, name, fetcher),
    readCached: (user, name) => read(user, name),
    cachedCourse: (user, course, name, fetcher) =>
      load(user, courseName(course, name), fetcher, course),
    readCourseCached: (user, course, name) =>
      read(user, courseName(course, name), course),
    courseRevision,
    invalidateCourse,
    guard,
  };
}
