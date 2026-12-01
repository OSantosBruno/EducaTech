import type { NativeStackScreenProps } from "@react-navigation/native-stack";

// Rotas da pilha. Parâmetros só com dados serializáveis (ids e títulos).
export type RootStackParamList = {
  Login: { email?: string } | undefined;
  Register: undefined;
  ForgotPassword: { email?: string } | undefined;
  Home: undefined;
  Courses: undefined;
  // Cor e ícone da capa vêm de quem abre a disciplina; ausentes, a capa usa o padrão.
  Course: { courseId: string; title: string; color?: string; icon?: string };
  Lesson: { lessonId: string; courseId: string; courseTitle: string };
  Assessment: { assessmentId: string; title: string };
  Profile: undefined;
  Dependents: undefined;
  Sync: undefined;
  Calendar: undefined;
  Notices: undefined;
  Certificates: undefined;
  Performance: undefined;
  Forum: { courseId: string; title: string };
  Cohorts: { courseId: string; title: string };
  Cohort: { cohortId: string };
  Diary: { cohortId: string; title: string };
  Meeting: { meetingId: string };
  ForumTopic: { topicId: string };
  Search: undefined;
  Notifications: undefined;
};

export type ScreenProps<Name extends keyof RootStackParamList> =
  NativeStackScreenProps<RootStackParamList, Name>;

declare global {
  namespace ReactNavigation {
    interface RootParamList extends RootStackParamList {}
  }
}
