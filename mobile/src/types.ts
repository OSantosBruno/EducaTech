export type Role = "Student" | "Teacher" | "Coordinator" | "Admin";
export type ContentFormat = "plain" | "markdown";
export interface User {
  id: string;
  name: string;
  email: string;
  role: Role;
  active: boolean;
  pending: boolean;
  // Conta excluída a pedido (LGPD); só aparece na lista da administração.
  anonymized: boolean;
  // Aluno não confirmado usa a plataforma, mas só emite certificado depois de confirmar o e-mail.
  emailConfirmed: boolean;
}
// 202 genérico: e-mail já cadastrado ou conta institucional aguardando confirmação e aprovação.
export interface PendingRegistration {
  pending: true;
  message: string;
}
export interface Session {
  accessToken: string;
  refreshToken: string;
  expiresAt: string;
  user: User;
}
// Aluno novo recebe a sessão (200); os demais casos seguem pendentes (202).
export type RegistrationResult = Session | PendingRegistration;
export interface Course {
  id: string;
  title: string;
  description: string;
  published: boolean;
  lessonCount: number;
  // Capa: chaves fixas (mesma lista da API e da Web), resolvidas em components/theme.tsx.
  color: string;
  icon: string;
}
export interface Lesson {
  id: string;
  moduleId: string;
  moduleTitle: string;
  title: string;
  content: string;
  contentFormat: ContentFormat;
  contentHtml: string | null;
  completed: boolean;
  position: number;
  available: boolean;
  learningCycle: number;
  modulePosition: number;
  availableFrom: string | null;
}
export interface LessonDetail {
  id: string;
  courseId: string;
  courseTitle: string;
  sequential: boolean;
  moduleId: string;
  moduleTitle: string;
  modulePosition: number;
  title: string;
  content: string;
  contentFormat: ContentFormat;
  contentHtml: string | null;
  position: number;
  completed: boolean;
  available: boolean;
  availableFrom: string | null;
  learningCycle: number;
  previousId: string | null;
  nextId: string | null;
  canUndo: boolean;
  undoBlockedReason: string | null;
}
export interface LessonAttachmentDto {
  id: string;
  lessonId: string;
  fileName: string;
  byteLength: number;
  archived: boolean;
  createdAt: string;
}
export interface AttachmentListDto {
  canManage: boolean;
  items: LessonAttachmentDto[];
}
export interface Enrollment {
  id: string;
  courseId: string;
  courseTitle: string;
  totalLessons: number;
  completedLessons: number;
  progress: number;
  learningCycle: number;
  cancelledAt: string | null;
}
export interface AssessmentSummary {
  id: string;
  title: string;
  questions: number;
  available: boolean;
}
export interface Assessment {
  id: string;
  title: string;
  courseId: string;
  timeLimitMinutes: number;
  // null = todas as questões ativas; aluno recebe só as sorteadas na sessão aberta.
  drawCount: number | null;
  shuffleOptions: boolean;
  // Tentativas permitidas por aluno e já enviadas pelo próprio aluno (vale a maior nota).
  maxAttempts: number;
  attemptsUsed: number;
  questions: {
    id: string;
    prompt: string;
    imagePath?: string | null;
    imageAlt?: string | null;
    options: { id: string; text: string }[];
  }[];
}
// Correção por questão: só vem na resposta do envio, na ordem da sessão.
export interface ReviewItem {
  questionId: string;
  selectedOptionId: string | null;
  correctOptionId: string;
  correct: boolean;
  explanation: string | null;
}
export interface Attempt {
  id: string;
  assessmentId: string;
  score: number;
  submittedAt: string;
  passed: boolean;
  review?: ReviewItem[] | null;
}
// Ausente = "complete" (filas gravadas antes da V1.4).
export type OperationKind = "complete" | "undo";
export interface Operation {
  operationId: string;
  lessonId: string;
  learningCycle?: number;
  kind?: OperationKind;
}
export interface QuizSession {
  id: string;
  assessmentId: string;
  deadline: string;
  serverTime: string;
  answers: { questionId: string; optionId: string }[];
}
export interface SyncItem {
  operationId: string;
  success: boolean;
  error: string | null;
}
export interface SyncResult {
  results: SyncItem[];
  enrollments: Enrollment[];
  serverTime: string;
}
// Desfazer recusado pelo servidor (definitivo), com a mensagem para o aluno.
export interface RefusedUndo {
  operationId: string;
  lessonId: string;
  learningCycle: number;
  error: string | null;
}
export interface SyncOutcome {
  result: SyncResult;
  refusedUndos: RefusedUndo[];
}
export interface CalendarEvent {
  id: string;
  title: string;
  description: string;
  startsAt: string;
  endsAt: string;
}
export interface Notice {
  id: string;
  title: string;
  content: string;
  authorName: string;
  createdAt: string;
}
export interface Certificate {
  id: string;
  studentName: string;
  courseTitle: string;
  workloadHours: number;
  issuedAt: string;
  learningCycle: number;
}
export interface Performance {
  courseId: string;
  courseTitle: string;
  progress: number;
  grade: number | null;
  attendance: number | null;
  completedLessons: number;
  totalLessons: number;
  learningCycle: number;
  cancelledAt: string | null;
}
export interface ForumTopicSummary {
  id: string;
  title: string;
  authorName: string;
  createdAt: string;
  lastPostAt: string;
  replies: number;
  hidden: boolean;
}
export type ForumRole = "Student" | "Teacher" | "Coordinator" | "Admin";
export interface ForumPost {
  id: string;
  authorName: string;
  authorRole: ForumRole;
  body: string | null;
  contentFormat: ContentFormat;
  bodyHtml: string | null;
  createdAt: string;
  editedAt: string | null;
  hidden: boolean;
  hiddenByAuthor: boolean;
  hiddenReason: string | null;
  mine: boolean;
  canEdit: boolean;
  canHide: boolean;
}
export interface ForumTopic {
  id: string;
  courseId: string;
  courseTitle: string;
  title: string;
  hidden: boolean;
  hiddenReason: string | null;
  canHide: boolean;
  canModerate: boolean;
  posts: ForumPost[];
}
// Busca global (GET /search?q=): até 8 itens por grupo, só títulos que a pessoa pode ver.
export interface SearchResults {
  courses: { id: string; title: string; color: string; icon: string }[];
  lessons: {
    id: string;
    courseId: string;
    courseTitle: string;
    title: string;
  }[];
  topics: {
    id: string;
    courseId: string;
    courseTitle: string;
    title: string;
  }[];
}
// Notificações internas (sem push). `link` é a rota da Web; o app navega pelo `kind` e `targetId`.
export type NotificationKind =
  | "notice"
  | "forum_reply"
  | "grade"
  | "certificate"
  | "calendar"
  | "account";
export interface AppNotification {
  id: string;
  kind: NotificationKind;
  title: string;
  body: string;
  link: string;
  // Tópico (forum_reply), certificado (certificate), disciplina (grade) ou null.
  targetId: string | null;
  createdAt: string;
  read: boolean;
}
export interface NotificationPage {
  unread: number;
  items: AppNotification[];
}

export interface CohortInput {
  title: string;
  description: string;
}
export interface CohortMemberInput {
  userId: string;
}
export interface CohortDto {
  id: string;
  courseId: string;
  courseTitle: string;
  title: string;
  description: string;
  archived: boolean;
  canManage: boolean;
  activeMember: boolean;
  activeMembers: number;
}
export interface CohortMemberDto {
  userId: string;
  name: string;
  registrationNumber: string;
  active: boolean;
  joinedAt: string;
  leftAt: string | null;
}
export interface AcademicUserDto {
  id: string;
  name: string;
  role: Role;
  registrationNumber: string;
}
export interface PersonalCohortMembershipDto {
  cohortId: string;
  courseId: string;
  title: string;
  archived: boolean;
  joinedAt: string;
  leftAt: string | null;
}

export interface MeetingInput {
  startsAt: string;
  title: string;
  content: string;
}
export interface MeetingDto {
  id: string;
  cohortId: string;
  cohortTitle: string;
  cohortArchived: boolean;
  courseId: string;
  courseTitle: string;
  startsAt: string;
  title: string;
  content: string;
  archived: boolean;
  canManage: boolean;
  present: boolean | null;
  recordedAt: string | null;
}
export interface AttendanceRowDto {
  userId: string;
  name: string;
  registrationNumber: string;
  activeMember: boolean;
  present: boolean | null;
  reason: string | null;
  recordedAt: string | null;
}
export interface AttendanceEntryInput {
  userId: string;
  present: boolean;
  reason: string;
}
export interface AttendanceBatchInput {
  records: AttendanceEntryInput[];
}
export interface PersonalAttendanceDto {
  id: string;
  meetingId: string;
  cohortId: string;
  courseId: string;
  startsAt: string;
  title: string;
  present: boolean;
  reason: string;
  createdAt: string;
}
export interface PersonalMeetingDto {
  id: string;
  cohortId: string;
  startsAt: string;
  title: string;
  content: string;
  archived: boolean;
  createdAt: string;
}

export interface PersonalDataProfile {
  id: string;
  name: string;
  email: string;
  role: Role;
  registrationNumber: string;
  cpf: string | null;
  phone: string | null;
  address: string | null;
  city: string | null;
  state: string | null;
  postalCode: string | null;
}
export interface PersonalDataAnswer {
  attemptId: string;
  questionId: string;
  optionId: string;
}
export interface PersonalDataDraft {
  sessionId: string;
  assessmentId: string;
  questionId: string;
  optionId: string;
}
export interface PersonalDataAssessmentSession {
  id: string;
  assessmentId: string;
  startedAt: string;
  deadline: string;
  closedAt: string | null;
  attemptId: string | null;
}
export interface PersonalDataForumTopic {
  id: string;
  courseId: string;
  title: string;
  createdAt: string;
  lastPostAt: string;
  hiddenAt: string | null;
  hiddenReason: string | null;
}
export interface PersonalDataForumPost {
  id: string;
  topicId: string;
  body: string;
  contentFormat: ContentFormat;
  createdAt: string;
  editedAt: string | null;
  hiddenAt: string | null;
  hiddenReason: string | null;
}
export interface PersonalDataForumRevision {
  // Identificador bigint decimal preservado como texto, sem perda de precisão.
  id: string;
  postId: string;
  body: string;
  contentFormat: ContentFormat;
  replacedAt: string;
}
export interface PersonalDataLessonProgress {
  lessonId: string;
  learningCycle: number;
  completedAt: string;
}
export interface PersonalDataCompletionReversal extends PersonalDataLessonProgress {
  id: string;
  revertedAt: string;
}
export interface PersonalDataAcademicRecord {
  id: string;
  courseId: string;
  // Nota registrada na escala de 0 a 100, sem recálculo pelo cliente.
  score: number;
  attendance: number | null;
  reason: string;
  createdAt: string;
}
export interface PersonalDataAuthoredNotice {
  id: string;
  title: string;
  content: string;
  createdAt: string;
}
export interface PersonalEnrollmentChangeDto {
  id: string;
  enrollmentId: string;
  courseId: string;
  kind: "enrolled" | "cancelled" | "reactivated";
  occurredAt: string;
}
export interface DependentDto {
  id: string;
  name: string;
  relationship: string | null;
  archived: boolean;
  createdAt: string;
  updatedAt: string;
}
export interface DependentInput {
  name: string;
  relationship?: string | null;
}
export interface PersonalDataHistory {
  answers: PersonalDataAnswer[];
  drafts: PersonalDataDraft[];
  assessmentSessions: PersonalDataAssessmentSession[];
  forumTopics: PersonalDataForumTopic[];
  forumPosts: PersonalDataForumPost[];
  forumRevisions: PersonalDataForumRevision[];
  lessonProgress: PersonalDataLessonProgress[];
  completionReversals: PersonalDataCompletionReversal[];
  cohortMemberships: PersonalCohortMembershipDto[];
  academicRecords: PersonalDataAcademicRecord[];
  teachingCourseIds: string[];
  authoredNotices: PersonalDataAuthoredNotice[];
  authoredEvents: CalendarEvent[];
  attendanceRecords: PersonalAttendanceDto[];
  authoredMeetings: PersonalMeetingDto[];
  authoredAttachments: LessonAttachmentDto[];
  enrollmentChanges: PersonalEnrollmentChangeDto[];
  dependents: DependentDto[];
}
export interface PersonalDataExport {
  generatedAt: string;
  profile: PersonalDataProfile;
  enrollments: Enrollment[];
  performance: Performance[];
  attempts: Attempt[];
  certificates: Certificate[];
  notifications: AppNotification[];
  history: PersonalDataHistory;
}
// Painel da equipe (GET /reports/overview), usado pela Web; o tipo acompanha o contrato da API.
export interface ReportsOverview {
  students: number;
  enrollments: number;
  averageProgress: number;
  averageScore: number | null;
  risk: { high: number; medium: number; low: number };
  completionsByWeek: { weekStart: string; count: number }[];
  coursesAtRisk: {
    courseId: string;
    courseTitle: string;
    high: number;
    medium: number;
  }[];
}
