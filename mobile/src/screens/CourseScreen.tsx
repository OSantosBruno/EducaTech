import React, { useCallback, useRef, useState } from "react";
import { Alert, Pressable, StyleSheet, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  cached,
  cachedCourse,
  courseCacheRevision,
  restartCourse,
  cancelCourseEnrollment,
  enrollCourse,
  pending,
  readCached,
} from "../storage";
import { pendingKind } from "../sync-core.mjs";
import { Icon } from "../components/icon";
import {
  Button,
  Card,
  CourseBadge,
  EmptyState,
  Heading,
  ProgressBar,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import {
  useStyles,
  useTheme,
  useThemedStyles,
  type Theme,
} from "../components/theme";
import { fonts, radius, space, text } from "../components/tokens";
import type { ScreenProps } from "../navigation";
import type { AssessmentSummary, Enrollment, Lesson, LessonDetail, Operation } from "../types";

type StepState = "done" | "current" | "available" | "locked";

const NODE = 24;
const RAIL = 2;

const trailStyles = ({ palette: p, size }: Theme) =>
  StyleSheet.create({
    unitHead: {
      flexDirection: "row",
      alignItems: "center",
      justifyContent: "space-between",
      gap: space[3],
    },
    unitTitle: {
      fontFamily: fonts.displaySemiBold,
      fontSize: size(text.lg),
      color: p.violet,
    },
    trail: { marginTop: space[1] },
    row: {
      flexDirection: "row",
      alignItems: "stretch",
      gap: space[3],
      minHeight: 64,
      paddingHorizontal: space[1],
      borderRadius: radius.control,
      borderWidth: 2,
      borderColor: "transparent",
    },
    rowPressed: { backgroundColor: p.paper },
    rail: { width: NODE + 8, alignItems: "center" },
    segment: { flex: 1, width: RAIL, backgroundColor: p.line },
    segmentDone: { backgroundColor: p.violet },
    segmentHidden: { backgroundColor: "transparent" },
    halo: {
      width: NODE + 8,
      height: NODE + 8,
      borderRadius: radius.pill,
      alignItems: "center",
      justifyContent: "center",
    },
    haloCurrent: { backgroundColor: p.violetSoft },
    node: {
      width: NODE,
      height: NODE,
      borderRadius: radius.pill,
      borderWidth: RAIL,
      borderColor: p.inkMuted,
      backgroundColor: p.surface,
      alignItems: "center",
      justifyContent: "center",
    },
    nodeDone: { backgroundColor: p.violet, borderColor: p.violet },
    nodeCurrent: { borderWidth: 3, borderColor: p.violet },
    nodeLocked: { borderStyle: "dashed", borderColor: p.line },
    textBox: { flex: 1, justifyContent: "center", paddingVertical: space[2] },
    title: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.md),
      lineHeight: size(22),
      color: p.ink,
    },
    titleCurrent: { fontFamily: fonts.bodyBold },
    titleLocked: { color: p.inkMuted },
    chevron: { justifyContent: "center" },
    header: { flexDirection: "row", alignItems: "center", gap: space[3] },
  });

// Mesmos textos da Web para cada situação da atividade na trilha.
function statusText(lesson: Lesson, state: StepState) {
  if (state === "done") return "Concluída";
  if (state === "current") return "Próxima atividade";
  if (state === "available") return "Disponível";
  return lesson.availableFrom &&
    new Date(lesson.availableFrom).getTime() > Date.now()
    ? `Disponível em ${new Date(lesson.availableFrom).toLocaleString("pt-BR")}`
    : "Conclua a atividade anterior para desbloquear.";
}

// Um ponto da trilha: nó ligado ao anterior e ao próximo por um trilho de 2 px.
// O trilho fica violeta até o último ponto concluído.
function TrailStep({
  lesson,
  state,
  status,
  railBefore,
  railAfter,
  onPress,
}: {
  lesson: Lesson;
  state: StepState;
  status: string;
  railBefore: "none" | "done" | "todo";
  railAfter: "none" | "done" | "todo";
  onPress: () => void;
}) {
  const local = useThemedStyles(trailStyles);
  const styles = useStyles();
  const { palette } = useTheme();
  const [focused, setFocused] = useState(false);
  const segment = (kind: "none" | "done" | "todo") => [
    local.segment,
    kind === "done" && local.segmentDone,
    kind === "none" && local.segmentHidden,
  ];
  return (
    // Bloqueadas continuam abrindo a atividade, que explica quando e como será liberada.
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={`Abrir atividade ${lesson.title}. ${status}`}
      onPress={onPress}
      onFocus={() => setFocused(true)}
      onBlur={() => setFocused(false)}
      style={({ pressed }) => [
        local.row,
        pressed && local.rowPressed,
        focused && styles.focused,
      ]}
    >
      <View style={local.rail}>
        <View style={segment(railBefore)} />
        <View style={[local.halo, state === "current" && local.haloCurrent]}>
          <View
            style={[
              local.node,
              state === "done" && local.nodeDone,
              state === "current" && local.nodeCurrent,
              state === "locked" && local.nodeLocked,
            ]}
          >
            {state === "done" && (
              <Icon
                name="check"
                size={14}
                strokeWidth={2.5}
                color={palette.onViolet}
              />
            )}
            {state === "locked" && (
              <Icon
                name="lock"
                size={12}
                strokeWidth={2}
                color={palette.inkMuted}
              />
            )}
          </View>
        </View>
        <View style={segment(railAfter)} />
      </View>
      <View style={local.textBox}>
        <Text
          style={[
            local.title,
            state === "current" && local.titleCurrent,
            state === "locked" && local.titleLocked,
          ]}
        >
          {lesson.title}
        </Text>
        <Text style={styles.muted}>{status}</Text>
      </View>
      {state !== "locked" && (
        <View style={local.chevron}>
          <Icon name="chevron-right" size={20} color={palette.inkMuted} />
        </View>
      )}
    </Pressable>
  );
}

export function CourseScreen({ navigation, route }: ScreenProps<"Course">) {
  const { courseId, title, color, icon } = route.params;
  const {
    uid,
    student,
    busy,
    run,
    queue,
    setMessage,
    setOffline,
    refreshQueue,
    refreshOverview,
    synchronize,
  } = useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(trailStyles);
  const [data, setData] = useState<{
    uid: string;
    courseId: string;
    revision: number;
    lessons: Lesson[];
    assessments: AssessmentSummary[];
    enrollment: Enrollment | undefined;
  } | null>(null);
  const [loadError, setLoadError] = useState("");
  const [mutation, setMutation] = useState<"restart" | "cancel" | "enroll" | null>(null);
  const changing = mutation !== null;
  const request = useRef(0);
  const mutationLock = useRef(false);
  const confirming = useRef(false);
  const view = useRef({ uid, courseId, focused: false });
  view.current.uid = uid;
  view.current.courseId = courseId;
  const isCurrent = useCallback(
    () =>
      view.current.focused &&
      view.current.uid === uid &&
      view.current.courseId === courseId &&
      getSession()?.user.id === uid,
    [uid, courseId],
  );
  const currentData =
    data?.uid === uid &&
    data.courseId === courseId &&
    data.revision === courseCacheRevision(uid, courseId)
      ? data
      : null;
  const lessons = currentData?.lessons ?? null;
  const assessments = currentData?.assessments ?? [];
  const enrollment = currentData?.enrollment;

  const load = useCallback(async () => {
    const id = ++request.current;
    const revision = courseCacheRevision(uid, courseId);
    if (isCurrent()) {
      setLoadError("");
      setData(null);
    }
    try {
      const es = await cached(uid, "enrollments", () =>
        api<Enrollment[]>("/me/enrollments"),
      );
      if (!isCurrent() || request.current !== id) return false;
      const activeEnrollment = es.data.find(
        (item) => item.courseId === courseId && !item.cancelledAt,
      );
      if (student && !activeEnrollment) {
        setData({ uid, courseId, revision, lessons: [], assessments: [], enrollment: undefined });
        setOffline(es.offline);
        return true;
      }
      const [ls, qs] = await Promise.all([
        cachedCourse(uid, courseId, "lessons", () =>
          api<Lesson[]>(`/courses/${courseId}/lessons`),
        ),
        cachedCourse(uid, courseId, "assessments", () =>
          api<AssessmentSummary[]>(`/courses/${courseId}/assessments`),
        ),
        refreshQueue(),
      ]);
      if (!isCurrent() || request.current !== id) return false;
      setData({
        uid,
        courseId,
        revision,
        lessons: ls.data,
        assessments: qs.data,
        enrollment: activeEnrollment,
      });
      setOffline(ls.offline || qs.offline || es.offline);
      return true;
    } catch (error) {
      if (isCurrent() && request.current === id) {
        setData(null);
        setLoadError(errorMessage(error));
      }
      return false;
    }
  }, [uid, courseId, student, isCurrent, refreshQueue, setOffline]);

  // Recarrega ao voltar; uma tela da pilha nunca reaproveita dados de um ciclo invalidado.
  useFocusEffect(
    useCallback(() => {
      view.current.focused = true;
      if (!mutationLock.current) setMutation(null);
      void load();
      return () => {
        view.current.focused = false;
        request.current++;
        confirming.current = false;
      };
    }, [load]),
  );

  async function confirmedCourseOperations(
    action: string,
  ): Promise<Operation[] | null> {
    await synchronize();
    if (!isCurrent()) return null;
    // Confirma acesso e conexão sem fallback antes de alterar a matrícula/ciclo.
    const fresh = await api<Lesson[]>(`/courses/${courseId}/lessons`);
    if (!isCurrent()) return null;
    const latest = await pending(uid);
    if (!isCurrent()) return null;
    const ids = new Set([...(lessons ?? []), ...fresh].map((item) => item.id));
    for (const operation of latest) {
      let belongs = ids.has(operation.lessonId);
      if (!belongs) {
        const saved = await readCached<Pick<LessonDetail, "courseId">>(
          uid, `lesson-${operation.lessonId}`,
        );
        if (!isCurrent()) return null;
        let detail = saved;
        if (!detail) {
          try {
            detail = await api<LessonDetail>(`/lessons/${operation.lessonId}`);
          } catch {
            if (!isCurrent()) return null;
            throw new Error(
              `Há uma pendência cuja disciplina não pôde ser confirmada. Sincronize as operações pendentes antes de ${action}.`,
            );
          }
          if (!isCurrent()) return null;
        }
        belongs = detail.courseId === courseId;
      }
      if (belongs)
        throw new Error(
          `Esta disciplina ainda tem operações pendentes ou não confirmadas. Sincronize-as com conexão antes de ${action}; a fila foi preservada.`,
        );
    }
    return isCurrent() ? latest : null;
  }

  async function restart() {
    if (mutationLock.current || !student || !enrollment || !isCurrent()) return;
    mutationLock.current = true;
    setMutation("restart");
    setLoadError("");
    setMessage("");
    let restarted = false;
    try {
      const latest = await confirmedCourseOperations("reiniciar");
      if (!latest) return;
      const result = await restartCourse(
        uid,
        courseId,
        latest.map((operation) => operation.operationId),
      );
      restarted = true;
      request.current++;
      if (isCurrent()) setData(null);
      if (result.cacheError) throw result.cacheError;
      if (getSession()?.user.id !== uid) return;
      await refreshOverview();
      if (!isCurrent()) return;
      const loaded = await load();
      if (isCurrent())
        setMessage(
          loaded
            ? "Novo ciclo de estudo iniciado. O histórico foi preservado."
            : "Novo ciclo iniciado e histórico preservado. Não foi possível recarregar os dados; conecte-se e tente novamente.",
        );
    } catch (error) {
      if (isCurrent()) {
        const message = errorMessage(error);
        setLoadError(
          restarted
            ? `O novo ciclo foi iniciado, mas não foi possível atualizar os dados. ${message}`
            : message,
        );
      }
    } finally {
      mutationLock.current = false;
      if (isCurrent()) setMutation(null);
    }
  }

  function confirmRestart() {
    if (confirming.current || mutationLock.current || busy || !isCurrent()) return;
    confirming.current = true;
    Alert.alert(
      "Reiniciar disciplina?",
      "Um novo ciclo de estudo será iniciado e o progresso do ciclo atual será zerado. O histórico de conclusões, notas, tentativas e certificados será preservado. O limite total de tentativas das avaliações não será renovado. É necessário estar conectado e sincronizar as pendências desta disciplina.",
      [
        { text: "Cancelar", style: "cancel", onPress: () => { confirming.current = false; } },
        { text: "Reiniciar", onPress: () => { confirming.current = false; void run(restart); } },
      ],
      { cancelable: true, onDismiss: () => { confirming.current = false; } },
    );
  }

  async function changeEnrollment(action: "cancel" | "enroll") {
    if (mutationLock.current || !student || !isCurrent()) return;
    if (action === "cancel" && !enrollment) return;
    mutationLock.current = true;
    setMutation(action);
    setLoadError("");
    setMessage("");
    let confirmed = false;
    try {
      let result: { cacheError: unknown };
      if (action === "cancel") {
        const latest = await confirmedCourseOperations("cancelar a matrícula");
        if (!latest) return;
        result = await cancelCourseEnrollment(
          uid, courseId, latest.map((operation) => operation.operationId),
        );
      } else {
        result = await enrollCourse(uid, courseId);
      }
      confirmed = true;
      request.current++;
      if (isCurrent()) setData(null);
      if (getSession()?.user.id !== uid) return;
      await refreshOverview();
      if (!isCurrent()) return;
      if (action === "cancel") {
        setMessage(`Matrícula cancelada. Seu progresso, notas, tentativas e certificados foram preservados. Ao se matricular novamente, você retoma o mesmo ciclo e limite de tentativas.${result.cacheError ? " Não foi possível limpar todos os dados locais; mantenha a conexão para atualizar as telas." : ""}`);
        navigation.replace("Courses");
      } else {
        if (result.cacheError) throw result.cacheError;
        const loaded = await load();
        if (isCurrent()) setMessage(
          loaded
            ? "Matrícula reativada. Você retoma o mesmo ciclo, progresso e limite de tentativas, sem retorno automático às turmas."
            : "Matrícula reativada no servidor. Não foi possível recarregar a disciplina; conecte-se e tente novamente. Seu ciclo, progresso e limite de tentativas foram mantidos.",
        );
      }
    } catch (error) {
      if (isCurrent()) setLoadError(
        `${confirmed ? "A matrícula foi atualizada no servidor, mas não foi possível recarregar os dados. " : ""}${errorMessage(error)}`,
      );
    } finally {
      mutationLock.current = false;
      if (isCurrent()) setMutation(null);
    }
  }

  function confirmCancellation() {
    if (confirming.current || mutationLock.current || busy || !enrollment || !isCurrent()) return;
    confirming.current = true;
    Alert.alert(
      "Cancelar matrícula?",
      "Você perderá o acesso ao conteúdo, fórum e turmas desta disciplina. Seu progresso, notas, tentativas e certificados serão preservados. Ao se matricular novamente, você retoma o mesmo ciclo e limite de tentativas, sem voltar automaticamente às turmas. É necessário estar conectado e sincronizar as pendências.",
      [
        { text: "Voltar", style: "cancel", onPress: () => { confirming.current = false; } },
        { text: "Cancelar matrícula", style: "destructive", onPress: () => { confirming.current = false; void run(() => changeEnrollment("cancel")); } },
      ],
      { cancelable: true, onDismiss: () => { confirming.current = false; } },
    );
  }

  const canAccess = !student || Boolean(enrollment);
  const openLesson = (lessonId: string) => {
    if (canAccess && !changing)
      navigation.navigate("Lesson", { lessonId, courseId, courseTitle: title });
  };

  // Situação = servidor ajustado pela última operação pendente na fila.
  const steps = (lessons ?? []).map((lesson) => {
    const kind = pendingKind(queue, lesson.id, lesson.learningCycle);
    return {
      lesson,
      kind,
      completed: kind ? kind === "complete" : lesson.completed,
    };
  });
  const next = student
    ? steps.find((step) => !step.completed && step.lesson.available)
    : undefined;
  const units = new Map<string, typeof steps>();
  for (const step of steps)
    units.set(step.lesson.moduleId, [
      ...(units.get(step.lesson.moduleId) ?? []),
      step,
    ]);

  return (
    <ScreenLayout eyebrow="Disciplina">
      <View style={local.header}>
        <CourseBadge color={color} icon={icon} size={56} />
        <View style={styles.grow}>
          <Title>{title}</Title>
        </View>
      </View>
      <Text style={styles.muted}>
        Siga a trilha: cada atividade concluída libera a próxima.
      </Text>
      {student && enrollment && (
        <View style={styles.stack}>
          <ProgressBar
            value={enrollment.progress}
            label={`Progresso em ${title}`}
          />
          <Text style={styles.muted}>
            {enrollment.progress}% · {enrollment.completedLessons} de{" "}
            {enrollment.totalLessons} atividades
          </Text>
        </View>
      )}
      {next && canAccess && (
        <Button
          icon="play"
          title={`Continuar: ${next.lesson.title}`}
          onPress={() => openLesson(next.lesson.id)}
          disabled={busy || changing}
        />
      )}
      {student && enrollment && (
        <Button
          secondary
          icon="rotate-ccw"
          title={mutation === "restart" ? "Reiniciando disciplina..." : "Reiniciar disciplina"}
          disabled={busy || changing}
          onPress={confirmRestart}
        />
      )}
      {student && enrollment && (
        <Button
          secondary
          title={mutation === "cancel" ? "Cancelando matrícula..." : "Cancelar matrícula"}
          disabled={busy || changing}
          onPress={confirmCancellation}
        />
      )}
      {student && currentData && !enrollment && (
        <>
          <Text style={styles.notice}>Sua matrícula não está ativa. Seu histórico e certificados continuam disponíveis em Meu aprendizado e Desempenho.</Text>
          <Button
            title={mutation === "enroll" ? "Reativando matrícula..." : "Matricular novamente"}
            disabled={busy || changing}
            onPress={() => { void run(() => changeEnrollment("enroll")); }}
          />
        </>
      )}
      {canAccess && (
        <>
      <Button
        secondary
        icon="messages-square"
        title="Fórum da disciplina"
        accessibilityLabel={`Fórum da disciplina ${title}`}
        disabled={busy || changing}
        onPress={() => navigation.navigate("Forum", { courseId, title })}
      />
      <Button
        secondary
        icon="users"
        title="Turmas da disciplina"
        accessibilityLabel={`Turmas da disciplina ${title}`}
        disabled={busy || changing}
        onPress={() => navigation.navigate("Cohorts", { courseId, title })}
      />
        </>
      )}
      {loadError && (
        <>
          <Text
            accessibilityRole="alert"
            accessibilityLiveRegion="polite"
            style={styles.notice}
          >
            {loadError}
          </Text>
          <Button
            secondary
            title="Tentar novamente"
            disabled={changing}
            onPress={() => { void load(); }}
          />
        </>
      )}

      {student && !currentData && !loadError && (
        <Skeleton label="Carregando matrícula e atividades" />
      )}
      {canAccess && (
        <>
      <Heading>Atividades</Heading>
      {lessons === null ? (
        !loadError && <Skeleton label="Carregando atividades" />
      ) : lessons.length === 0 ? (
        <EmptyState icon="list-checks" message="Nenhuma atividade publicada." />
      ) : (
        [...units.values()].map((unit) => {
          const done = unit.filter((step) => step.completed).length;
          const first = unit[0].lesson;
          return (
            <Card key={first.moduleId}>
              <View style={local.unitHead}>
                <View style={styles.grow}>
                  <Text accessibilityRole="header" style={local.unitTitle}>
                    Unidade {first.modulePosition}
                  </Text>
                  <Text style={styles.muted}>{first.moduleTitle}</Text>
                </View>
                <Text style={styles.pill}>
                  {done} de {unit.length}
                </Text>
              </View>
              <View style={local.trail}>
                {unit.map((step, index) => {
                  const state: StepState = step.completed
                    ? "done"
                    : step === next
                      ? "current"
                      : step.lesson.available
                        ? "available"
                        : "locked";
                  const pendingNote =
                    step.kind === "complete"
                      ? " · conclusão aguardando sincronização"
                      : step.kind === "undo"
                        ? " · desfazimento aguardando sincronização"
                        : "";
                  const previous = unit[index - 1];
                  return (
                    <TrailStep
                      key={step.lesson.id}
                      lesson={step.lesson}
                      state={state}
                      status={`${statusText(step.lesson, state)}${pendingNote}`}
                      railBefore={
                        !previous
                          ? "none"
                          : previous.completed
                            ? "done"
                            : "todo"
                      }
                      railAfter={
                        index === unit.length - 1
                          ? "none"
                          : step.completed
                            ? "done"
                            : "todo"
                      }
                      onPress={() => openLesson(step.lesson.id)}
                    />
                  );
                })}
              </View>
            </Card>
          );
        })
      )}

      <Heading>Avaliações</Heading>
      {lessons !== null && assessments.length === 0 && (
        <EmptyState
          icon="clipboard-list"
          message="Nenhuma avaliação publicada."
        />
      )}
      {assessments.map((item) => (
        <Card key={item.id}>
          <View style={styles.row}>
            <Icon name="clipboard-list" size={22} />
            <View style={styles.grow}>
              <Heading>{item.title}</Heading>
            </View>
          </View>
          <Text style={styles.muted}>
            {item.questions} questões · conexão necessária
          </Text>
          <Button
            secondary
            disabled={busy || changing || !item.available}
            title={
              item.available
                ? "Abrir avaliação"
                : "Conclua as atividades anteriores"
            }
            accessibilityLabel={
              item.available ? `Abrir avaliação ${item.title}` : undefined
            }
            onPress={() =>
              navigation.navigate("Assessment", {
                assessmentId: item.id,
                title: item.title,
              })
            }
          />
        </Card>
      ))}
        </>
      )}
    </ScreenLayout>
  );
}
