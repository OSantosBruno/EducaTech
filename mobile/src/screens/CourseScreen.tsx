import React, { useCallback, useState } from "react";
import { Pressable, StyleSheet, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { cached } from "../storage";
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
import type { AssessmentSummary, Lesson } from "../types";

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
    queue,
    enrollments,
    setMessage,
    setOffline,
    refreshQueue,
  } = useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(trailStyles);
  const [lessons, setLessons] = useState<Lesson[] | null>(null);
  const [assessments, setAssessments] = useState<AssessmentSummary[]>([]);

  // Recarrega ao voltar da atividade ou da avaliação; sem rede, usa o cache desta conta.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      Promise.all([
        cached(uid, `lessons-${courseId}`, () =>
          api<Lesson[]>(`/courses/${courseId}/lessons`),
        ),
        cached(uid, `assessments-${courseId}`, () =>
          api<AssessmentSummary[]>(`/courses/${courseId}/assessments`),
        ),
        refreshQueue(),
      ])
        .then(([ls, qs]) => {
          if (!active) return;
          setLessons(ls.data);
          setAssessments(qs.data);
          setOffline(ls.offline || qs.offline);
        })
        .catch((error: unknown) => {
          if (!active) return;
          setLessons((current) => current ?? []);
          setMessage(errorMessage(error));
        });
      return () => {
        active = false;
      };
    }, [uid, courseId, refreshQueue, setMessage, setOffline]),
  );

  const openLesson = (lessonId: string) =>
    navigation.navigate("Lesson", { lessonId, courseId, courseTitle: title });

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
  const enrollment = enrollments.find((item) => item.courseId === courseId);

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
      {next && (
        <Button
          icon="play"
          title={`Continuar: ${next.lesson.title}`}
          onPress={() => openLesson(next.lesson.id)}
        />
      )}
      <Button
        secondary
        icon="messages-square"
        title="Fórum da disciplina"
        accessibilityLabel={`Fórum da disciplina ${title}`}
        onPress={() => navigation.navigate("Forum", { courseId, title })}
      />

      <Heading>Atividades</Heading>
      {lessons === null ? (
        <Skeleton label="Carregando atividades" />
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
            disabled={busy || !item.available}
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
    </ScreenLayout>
  );
}
