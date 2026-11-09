export type Role = "Student" | "Teacher" | "Coordinator" | "Admin";
export interface User {
  id: string;
  name: string;
  email: string;
  role: Role;
  active: boolean;
  pending: boolean;
  // Conta excluída a pedido (LGPD); só aparece na lista da administração.
  anonymized: boolean;
}
// Cadastro sempre devolve 202: a conta só é ativada pelo link enviado por e-mail.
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
export interface Enrollment {
  id: string;
  courseId: string;
  courseTitle: string;
  totalLessons: number;
  completedLessons: number;
  progress: number;
  learningCycle: number;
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
  | "calendar";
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
