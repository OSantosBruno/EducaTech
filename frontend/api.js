/**
 * Contrato espelhado à mão de Application/Contracts.cs (mudanças de DTO: atualizar também mobile/src/types.ts).
 * @typedef {{ id: string, name: string, email: string, role: "Student" | "Teacher" | "Coordinator" | "Admin", active: boolean, pending: boolean,
 *   anonymized: boolean, emailConfirmed: boolean }} User
 * @typedef {{ accessToken: string, refreshToken: null, expiresAt: string, user: User }} Session
 * @typedef {{ pending: true, message: string }} PendingRegistration
 * @typedef {"plain" | "markdown"} ContentFormat
 * @typedef {{ moduleId: string | null, moduleTitle: string, title: string, content: string, position: number,
 *   availableFrom?: string | null, contentFormat?: ContentFormat }} LessonInput
 * @typedef {{ id: string, moduleId: string, moduleTitle: string, title: string, content: string,
 *   contentFormat: ContentFormat, contentHtml: string | null, position: number, completed: boolean,
 *   available: boolean, learningCycle: number, modulePosition: number, availableFrom: string | null }} LessonDto
 * @typedef {{ id: string, courseId: string, courseTitle: string, sequential: boolean, moduleId: string, moduleTitle: string,
 *   modulePosition: number, title: string, content: string, contentFormat: ContentFormat, contentHtml: string | null,
 *   position: number, completed: boolean, available: boolean,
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
 * @typedef {{ title: string, body: string, contentFormat?: ContentFormat }} ForumTopicInput
 * @typedef {{ body: string, contentFormat?: ContentFormat }} ForumPostInput
 * @typedef {{ id: string, authorName: string, authorRole: User["role"], body: string | null,
 *   contentFormat: ContentFormat, bodyHtml: string | null, createdAt: string,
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
 * @typedef {{ id: string, kind: "notice" | "forum_reply" | "grade" | "certificate" | "calendar" | "account", title: string,
 *   body: string | null, link: string, targetId: string | null, createdAt: string, read: boolean }} NotificationItem
 * @typedef {{ unread: number, items: NotificationItem[] }} NotificationPage
 * @typedef {{ students: number, enrollments: number, averageProgress: number, averageScore: number | null,
 *   risk: { high: number, medium: number, low: number }, completionsByWeek: { weekStart: string, count: number }[],
 *   coursesAtRisk: { courseId: string, courseTitle: string, high: number, medium: number }[] }} ReportsOverview
 * @typedef {{ id: string, name: string, email: string, role: User["role"], registrationNumber: string,
 *   cpf: string | null, phone: string | null, address: string | null, city: string | null,
 *   state: string | null, postalCode: string | null }} PersonalDataProfile
 * @typedef {{ id: string, courseId: string, courseTitle: string, totalLessons: number,
 *   completedLessons: number, progress: number, learningCycle: number, cancelledAt: string | null }} Enrollment
 * @typedef {{ courseId: string, courseTitle: string, progress: number, grade: number | null,
 *   attendance: number | null, completedLessons: number, totalLessons: number, learningCycle: number,
 *   cancelledAt: string | null }} Performance
 * @typedef {{ id: string, studentName: string, courseTitle: string, workloadHours: number,
 *   issuedAt: string, learningCycle: number }} Certificate
 * @typedef {{ attemptId: string, questionId: string, optionId: string }} PersonalDataAnswer
 * @typedef {{ sessionId: string, assessmentId: string, questionId: string, optionId: string }} PersonalDataDraft
 * @typedef {{ id: string, assessmentId: string, startedAt: string, deadline: string,
 *   closedAt: string | null, attemptId: string | null }} PersonalDataAssessmentSession
 * @typedef {{ id: string, courseId: string, title: string, createdAt: string, lastPostAt: string,
 *   hiddenAt: string | null, hiddenReason: string | null }} PersonalDataForumTopic
 * @typedef {{ id: string, topicId: string, body: string, contentFormat: ContentFormat, createdAt: string, editedAt: string | null,
 *   hiddenAt: string | null, hiddenReason: string | null }} PersonalDataForumPost
 * @typedef {{ id: string, postId: string, body: string, contentFormat: ContentFormat, replacedAt: string }} PersonalDataForumRevision Identificador bigint decimal em texto.
 * @typedef {{ lessonId: string, learningCycle: number, completedAt: string }} PersonalDataLessonProgress
 * @typedef {{ id: string, lessonId: string, learningCycle: number, completedAt: string, revertedAt: string }} PersonalDataCompletionReversal
 * @typedef {{ id: string, courseId: string, score: number, attendance: number | null,
 *   reason: string, createdAt: string }} PersonalDataAcademicRecord Nota registrada de 0 a 100, sem recálculo.
 * @typedef {{ id: string, title: string, content: string, createdAt: string }} PersonalDataAuthoredNotice
 * @typedef {{ title: string, description: string }} CohortInput
 * @typedef {{ userId: string }} CohortMemberInput
 * @typedef {{ id: string, courseId: string, courseTitle: string, title: string, description: string,
 *   archived: boolean, canManage: boolean, activeMember: boolean, activeMembers: number }} CohortDto
 * @typedef {{ userId: string, name: string, registrationNumber: string, active: boolean,
 *   joinedAt: string, leftAt: string | null }} CohortMemberDto
 * @typedef {{ id: string, name: string, role: User["role"], registrationNumber: string }} AcademicUserDto
 * @typedef {{ cohortId: string, courseId: string, title: string, archived: boolean,
 *   joinedAt: string, leftAt: string | null }} PersonalCohortMembershipDto
 * @typedef {{ startsAt: string, title: string, content: string }} MeetingInput
 * @typedef {{ id: string, cohortId: string, cohortTitle: string, cohortArchived: boolean, courseId: string,
 *   courseTitle: string, startsAt: string, title: string, content: string, archived: boolean, canManage: boolean,
 *   present: boolean | null, recordedAt: string | null }} MeetingDto
 * @typedef {{ userId: string, name: string, registrationNumber: string, activeMember: boolean,
 *   present: boolean | null, reason: string | null, recordedAt: string | null }} AttendanceRowDto
 * @typedef {{ userId: string, present: boolean, reason: string }} AttendanceEntryInput
 * @typedef {{ records: AttendanceEntryInput[] }} AttendanceBatchInput
 * @typedef {{ id: string, meetingId: string, cohortId: string, courseId: string, startsAt: string,
 *   title: string, present: boolean, reason: string, createdAt: string }} PersonalAttendanceDto
 * @typedef {{ id: string, cohortId: string, startsAt: string, title: string, content: string,
 *   archived: boolean, createdAt: string }} PersonalMeetingDto
 * @typedef {{ id: string, title: string, description: string, startsAt: string, endsAt: string }} PersonalDataAuthoredEvent
 * @typedef {{ id: string, lessonId: string, fileName: string, byteLength: number,
 *   archived: boolean, createdAt: string }} LessonAttachmentDto
 * @typedef {{ canManage: boolean, items: LessonAttachmentDto[] }} AttachmentListDto
 * @typedef {{ id: string, name: string, relationship: string | null, archived: boolean,
 *   createdAt: string, updatedAt: string }} Dependent
 * @typedef {{ name: string, relationship?: string | null }} DependentInput
 * @typedef {{ id: string, enrollmentId: string, courseId: string, kind: "enrolled" | "cancelled" | "reactivated",
 *   occurredAt: string }} PersonalEnrollmentChange
 * @typedef {{ answers: PersonalDataAnswer[], drafts: PersonalDataDraft[],
 *   assessmentSessions: PersonalDataAssessmentSession[], forumTopics: PersonalDataForumTopic[],
 *   forumPosts: PersonalDataForumPost[], forumRevisions: PersonalDataForumRevision[],
 *   lessonProgress: PersonalDataLessonProgress[], completionReversals: PersonalDataCompletionReversal[],
 *   academicRecords: PersonalDataAcademicRecord[], teachingCourseIds: string[], cohortMemberships: PersonalCohortMembershipDto[],
 *   authoredNotices: PersonalDataAuthoredNotice[], authoredEvents: PersonalDataAuthoredEvent[],
 *   attendanceRecords: PersonalAttendanceDto[], authoredMeetings: PersonalMeetingDto[],
 *   authoredAttachments: LessonAttachmentDto[], enrollmentChanges: PersonalEnrollmentChange[],
 *   dependents: Dependent[] }} PersonalDataHistory
 * @typedef {Omit<NotificationItem, "body"> & { body: string }} PersonalDataNotification
 * @typedef {{ generatedAt: string, profile: PersonalDataProfile, enrollments: Enrollment[], performance: Performance[],
 *   attempts: AttemptDto[], certificates: Certificate[], notifications: PersonalDataNotification[],
 *   history: PersonalDataHistory }} PersonalDataExport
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
  // Cadastro: aluno novo recebe sessão (200) como no login; conta institucional ou e-mail já
  // cadastrado recebe 202 "pendente", sem sessão (só entra depois de confirmar e ser aprovada).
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
// Relê o usuário da sessão (ex.: depois de confirmar o e-mail) para a interface refletir o estado atual.
/** @returns {Promise<User>} */
export async function refreshUser() {
  const me = await api("/auth/me");
  if (session && me?.id === session.user.id) session = { ...session, user: me };
  return me;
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
async function request(path, { method = "GET", body, retry = true } = {}, binary = false) {
  const uid = session?.user.id;
  const multipart = body instanceof FormData;
  const headers = multipart ? {} : { "Content-Type": "application/json" };
  if (session) headers.Authorization = `Bearer ${session.accessToken}`;
  const response = await fetch(`/api/v1${path}`, {
    method,
    headers,
    credentials: "same-origin",
    body: multipart ? body : body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  if (session?.user.id !== uid)
    throw new ApiError("A conta foi alterada. Abra a atividade novamente.", 401);
  if (response.status === 401 && retry && session) {
    try {
      await restore();
    } catch {
      session = null;
      window.dispatchEvent(new Event("session-expired"));
      throw new ApiError("Sessão expirada. Entre novamente.", 401);
    }
    if (session?.user.id !== uid)
      throw new ApiError("A conta foi alterada. Abra a atividade novamente.", 401);
    return request(path, { method, body, retry: false }, binary);
  }
  if (binary && response.ok) return response.blob();
  return decode(response);
}
export async function api(path, { method = "GET", body, retry = true } = {}) {
  return request(path, { method, body, retry });
}
/** @returns {Promise<Blob>} */
export async function apiBlob(path) {
  return request(path, {}, true);
}
