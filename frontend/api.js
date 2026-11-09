/**
 * Contrato espelhado à mão de Application/Contracts.cs (mudanças de DTO: atualizar também mobile/src/types.ts).
 * @typedef {{ id: string, name: string, email: string, role: "Student" | "Teacher" | "Coordinator" | "Admin", active: boolean, pending: boolean,
 *   anonymized: boolean }} User
 * @typedef {{ accessToken: string, refreshToken: null, expiresAt: string, user: User }} Session
 * @typedef {{ pending: true, message: string }} PendingRegistration
 * @typedef {{ id: string, courseId: string, courseTitle: string, sequential: boolean, moduleId: string, moduleTitle: string,
 *   modulePosition: number, title: string, content: string, position: number, completed: boolean, available: boolean,
 *   availableFrom: string | null, learningCycle: number, previousId: string | null, nextId: string | null,
 *   canUndo: boolean, undoBlockedReason: string | null }} LessonDetail
 * @typedef {{ domain: string, role: "Student" | "Teacher" }} EmailDomain
 * @typedef {{ id: string, text: string }} Option
 * @typedef {{ id: string, prompt: string, options: Option[], imagePath: string | null, imageAlt: string | null }} Question
 * @typedef {{ id: string, courseId: string, title: string, questions: Question[], timeLimitMinutes: number,
 *   drawCount: number | null, shuffleOptions: boolean, maxAttempts: number, attemptsUsed: number }} AssessmentDto
 * @typedef {{ id: string, title: string, questions: number, available: boolean }} AssessmentSummary
 * @typedef {{ id: string, assessmentId: string, deadline: string, serverTime: string,
 *   answers: { questionId: string, optionId: string }[] }} AssessmentSession
 * @typedef {{ questionId: string, selectedOptionId: string | null, correctOptionId: string, correct: boolean,
 *   explanation: string | null }} ReviewItem
 * @typedef {{ id: string, assessmentId: string, score: number, submittedAt: string, passed: boolean,
 *   review: ReviewItem[] | null }} AttemptDto
 * @typedef {{ id: string, text: string, correct: boolean }} BankOption
 * @typedef {{ id: string, prompt: string, explanation: string | null, position: number, version: number,
 *   options: BankOption[], imagePath: string | null }} BankQuestion
 * @typedef {{ assessmentId: string, courseId: string, title: string, timeLimitMinutes: number, drawCount: number | null,
 *   shuffleOptions: boolean, questions: BankQuestion[], maxAttempts: number }} QuestionBank
 * @typedef {{ operationId: string, lessonId: string, learningCycle: number, kind?: "complete" | "undo" }} ProgressOperation
 * @typedef {{ id: string, title: string, authorName: string, createdAt: string, lastPostAt: string, replies: number,
 *   hidden: boolean }} ForumTopicSummary
 * @typedef {{ id: string, authorName: string, authorRole: User["role"], body: string | null, createdAt: string,
 *   editedAt: string | null, hidden: boolean, hiddenByAuthor: boolean, hiddenReason: string | null, mine: boolean,
 *   canEdit: boolean, canHide: boolean }} ForumPost
 * @typedef {{ id: string, courseId: string, courseTitle: string, title: string, hidden: boolean, hiddenReason: string | null,
 *   canHide: boolean, canModerate: boolean, posts: ForumPost[] }} ForumTopic
 * @typedef {{ userId: string, studentName: string, registrationNumber: string, progress: number, daysInactive: number,
 *   grade: number | null, attendance: number | null, points: number, level: "high" | "medium" | "low",
 *   reasons: string[] }} RiskIndicator
 * @typedef {"violet" | "indigo" | "blue" | "teal" | "green" | "amber" | "rose" | "slate"} CourseColor
 * @typedef {"book-open" | "code-xml" | "database" | "palette" | "cpu" | "cloud" | "network" | "brain"} CourseIcon
 * @typedef {{ id: string, title: string, description: string, enrolled: boolean, canManage: boolean,
 *   color: CourseColor, icon: CourseIcon }} CourseCover Campos da capa (cor e ícone de lista fixa) somados ao CourseDto.
 * @typedef {{ courses: { id: string, title: string, color: CourseColor, icon: CourseIcon }[],
 *   lessons: { id: string, courseId: string, courseTitle: string, title: string }[],
 *   topics: { id: string, courseId: string, courseTitle: string, title: string }[] }} SearchResult
 * @typedef {{ id: string, kind: "notice" | "forum_reply" | "grade" | "certificate" | "calendar", title: string,
 *   body: string | null, link: string, targetId: string | null, createdAt: string, read: boolean }} NotificationItem
 * @typedef {{ unread: number, items: NotificationItem[] }} NotificationPage
 * @typedef {{ students: number, enrollments: number, averageProgress: number, averageScore: number | null,
 *   risk: { high: number, medium: number, low: number }, completionsByWeek: { weekStart: string, count: number }[],
 *   coursesAtRisk: { courseId: string, courseTitle: string, high: number, medium: number }[] }} ReportsOverview
 */
// `code` identifica casos que a interface trata de forma especial (ex.: "email_not_confirmed").
export class ApiError extends Error {
  constructor(message, status, code) {
    super(message);
    this.status = status;
    this.code = code;
  }
}
let session = null;
let refreshing = null;
export const getSession = () => session;
const authHeaders = {
  "Content-Type": "application/json",
  "X-EducaTech-Client": "web",
};
async function decode(response) {
  if (response.status === 204) return null;
  const data = await response.json().catch(() => ({}));
  if (!response.ok)
    throw new ApiError(
      data.title || "Não foi possível concluir a operação.",
      response.status,
      typeof data.code === "string" ? data.code : undefined,
    );
  return data;
}
/** @returns {Promise<Session | PendingRegistration>} */
export async function authenticate(action, body) {
  const response = await fetch(`/api/v1/auth/${action}`, {
    method: "POST",
    headers: authHeaders,
    credentials: "same-origin",
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  const data = await decode(response);
  // Cadastro (202) não abre sessão: a conta só entra depois de confirmar o e-mail.
  session = data?.pending ? null : data;
  return data;
}
/**
 * Ações públicas de conta (confirmar e-mail, reenviar link, pedir e criar nova senha).
 * Usam os mesmos cabeçalhos do login, mas nunca alteram a sessão atual.
 * @param {"confirm-email" | "confirm-email/resend" | "password-reset" | "password-reset/confirm"} action
 * @param {{ token?: string, email?: string, password?: string }} body
 */
export async function account(action, body) {
  const response = await fetch(`/api/v1/auth/${action}`, {
    method: "POST",
    headers: authHeaders,
    credentials: "same-origin",
    body: JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  await decode(response);
}
export async function restore() {
  const refresh = () => authenticate("refresh", {});
  if (!refreshing)
    refreshing = (
      navigator.locks
        ? navigator.locks.request("educatech-refresh", refresh)
        : refresh()
    ).finally(() => {
      refreshing = null;
    });
  return refreshing;
}
export async function logout() {
  try {
    await fetch("/api/v1/auth/logout", {
      method: "POST",
      headers: authHeaders,
      credentials: "same-origin",
      body: "{}",
      signal: AbortSignal.timeout(15000),
    });
  } finally {
    session = null;
  }
}
// Exclusão da própria conta (LGPD): anonimização imediata no servidor, confirmada pela senha.
// Usa os cabeçalhos das rotas de conta (cliente + mesma origem) e, no sucesso, encerra a sessão local.
export async function deleteAccount(password) {
  const response = await fetch("/api/v1/auth/delete-account", {
    method: "POST",
    headers: { ...authHeaders, Authorization: `Bearer ${session?.accessToken}` },
    credentials: "same-origin",
    body: JSON.stringify({ password }),
    signal: AbortSignal.timeout(15000),
  });
  await decode(response);
  session = null;
}
export async function api(path, { method = "GET", body, retry = true } = {}) {
  const headers = { "Content-Type": "application/json" };
  if (session) headers.Authorization = `Bearer ${session.accessToken}`;
  const response = await fetch(`/api/v1${path}`, {
    method,
    headers,
    credentials: "same-origin",
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  if (response.status === 401 && retry && session) {
    try {
      await restore();
    } catch {
      session = null;
      window.dispatchEvent(new Event("session-expired"));
      throw new ApiError("Sessão expirada. Entre novamente.", 401);
    }
    return api(path, { method, body, retry: false });
  }
  return decode(response);
}
