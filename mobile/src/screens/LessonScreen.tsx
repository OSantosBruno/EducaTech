import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, ApiError } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { cached, queueLesson, readCached } from "../storage";
import { pendingKind } from "../sync-core.mjs";
import { Icon } from "../components/icon";
import {
  Button,
  Card,
  Heading,
  ProgressBar,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { ScreenProps } from "../navigation";
import type { Lesson, LessonDetail, OperationKind } from "../types";

// Sem rede e sem cache da atividade: monta a tela a partir da lista da disciplina já salva,
// mantendo a leitura offline que existia antes da tela própria.
function fromCourseList(
  list: Lesson[],
  lessonId: string,
  courseId: string,
  courseTitle: string,
): LessonDetail | null {
  const index = list.findIndex((item) => item.id === lessonId);
  if (index < 0) return null;
  const item = list[index];
  return {
    ...item,
    courseId,
    courseTitle,
    sequential: false,
    previousId: list[index - 1]?.id ?? null,
    nextId: list[index + 1]?.id ?? null,
    canUndo: false,
    undoBlockedReason: null,
  };
}

// Modo foco: cabeçalho só com voltar (App.tsx), progresso da disciplina, o conteúdo e uma ação principal.
export function LessonScreen({ navigation, route }: ScreenProps<"Lesson">) {
  const { lessonId, courseId, courseTitle } = route.params;
  const {
    uid,
    student,
    busy,
    run,
    queue,
    enrollments,
    setMessage,
    setOffline,
    refreshQueue,
    synchronize,
  } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [lesson, setLesson] = useState<LessonDetail | null>(null);
  // true quando os dados vieram do servidor agora (canUndo/undoBlockedReason confiáveis).
  const [online, setOnline] = useState(false);
  const [loading, setLoading] = useState(true);

  const load = useCallback(async () => {
    try {
      return await cached(uid, `lesson-${lessonId}`, () =>
        api<LessonDetail>(`/lessons/${lessonId}`),
      );
    } catch (error) {
      if (error instanceof ApiError) throw error;
      const list = await readCached<Lesson[]>(uid, `lessons-${courseId}`);
      const fallback =
        list && fromCourseList(list, lessonId, courseId, courseTitle);
      if (!fallback) throw error;
      return { data: fallback, offline: true };
    }
  }, [uid, lessonId, courseId, courseTitle]);

  const apply = useCallback(
    (result: { data: LessonDetail; offline: boolean }) => {
      setLesson(result.data);
      setOnline(!result.offline);
      setOffline(result.offline);
    },
    [setOffline],
  );

  // Recarrega ao voltar para a tela: concluir outra atividade muda a regra de desfazer.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      Promise.all([load(), refreshQueue()])
        .then(([result]) => {
          if (active) apply(result);
        })
        .catch((error: unknown) => {
          if (active) setMessage(errorMessage(error));
        })
        .finally(() => {
          if (active) setLoading(false);
        });
      return () => {
        active = false;
      };
    }, [load, apply, refreshQueue, setMessage]),
  );

  // Concluir e desfazer passam pela fila offline; o envio é tentado logo em seguida.
  async function change(kind: OperationKind) {
    if (!lesson) return;
    await queueLesson(uid, lesson.id, lesson.learningCycle, kind);
    await refreshQueue();
    try {
      await synchronize();
      apply(await load());
    } catch (error) {
      if (error instanceof ApiError) throw error;
      setOffline(true);
      setOnline(false);
      setMessage(
        kind === "complete"
          ? "Conclusão salva neste dispositivo. Será sincronizada quando a conexão voltar."
          : "Pedido para desfazer salvo neste dispositivo. Será enviado quando a conexão voltar.",
      );
    }
  }

  if (!lesson)
    return (
      <ScreenLayout focus>
        {loading ? (
          <Skeleton count={1} label="Carregando atividade" />
        ) : (
          <Text style={styles.body}>Atividade indisponível.</Text>
        )}
      </ScreenLayout>
    );

  const kind = pendingKind(queue, lesson.id, lesson.learningCycle);
  const completed = kind ? kind === "complete" : lesson.completed;
  const status = !lesson.available
    ? "Bloqueada"
    : completed
      ? "Concluída"
      : "Não concluída";
  // Com dados do servidor, a regra de desfazer vale como está; offline, o servidor decide ao sincronizar.
  const undoBlocked =
    completed && online && !lesson.canUndo ? lesson.undoBlockedReason : null;
  const { previousId, nextId } = lesson;
  const enrollment = enrollments.find(
    (item) => item.courseId === lesson.courseId,
  );
  const openLesson = (id: string) =>
    navigation.push("Lesson", {
      lessonId: id,
      courseId: lesson.courseId,
      courseTitle: lesson.courseTitle,
    });
  const canComplete = student && lesson.available && !completed;
  return (
    <ScreenLayout focus>
      {enrollment && (
        <View style={styles.stack}>
          <ProgressBar
            value={enrollment.progress}
            label={`Progresso em ${lesson.courseTitle}`}
          />
          <Text style={styles.muted}>
            {lesson.courseTitle} · {enrollment.progress}% concluído
          </Text>
        </View>
      )}
      <Text style={styles.eyebrow}>
        Unidade {lesson.modulePosition} · {lesson.moduleTitle}
      </Text>
      <Title>{lesson.title}</Title>
      {student && (
        <Text style={styles.muted} accessibilityLiveRegion="polite">
          Situação: <Text style={styles.strong}>{status}</Text>
          {kind === "complete"
            ? " · conclusão aguardando sincronização"
            : kind === "undo"
              ? " · desfazimento aguardando sincronização"
              : ""}
        </Text>
      )}
      <Card>
        {lesson.available ? (
          <Text selectable style={styles.body}>
            {lesson.content || "Esta atividade não tem texto."}
          </Text>
        ) : (
          <View style={styles.row}>
            <Icon name="lock" size={20} color={palette.inkMuted} />
            <Text style={[styles.body, styles.grow]}>
              Esta atividade ainda está bloqueada.
              {lesson.availableFrom &&
              new Date(lesson.availableFrom).getTime() > Date.now()
                ? ` Ela será liberada em ${new Date(lesson.availableFrom).toLocaleString("pt-BR")}.`
                : " Conclua as atividades anteriores para liberá-la."}
            </Text>
          </View>
        )}
      </Card>
      {/* Ação principal única: concluir (e seguir para a próxima, quando houver). */}
      {canComplete && (
        <Button
          disabled={busy}
          icon="check"
          title={nextId ? "Concluir e ir para a próxima" : "Concluir atividade"}
          accessibilityHint={
            nextId
              ? "Marca esta atividade como feita e abre a próxima."
              : "Marca esta atividade como feita."
          }
          onPress={() =>
            run(async () => {
              await change("complete");
              // Sem conexão, a conclusão fica na fila e a próxima abre do mesmo jeito.
              if (nextId) openLesson(nextId);
            })
          }
        />
      )}
      {student && lesson.available && completed && nextId && (
        <Button
          icon="arrow-right"
          title="Ir para a próxima atividade"
          onPress={() => openLesson(nextId)}
        />
      )}
      {student && lesson.available && completed && undoBlocked && (
        <Card>
          <Heading>Não é possível desfazer</Heading>
          <Text style={styles.body}>{undoBlocked}</Text>
        </Card>
      )}
      {student && lesson.available && completed && !undoBlocked && (
        <Button
          secondary
          disabled={busy}
          icon="rotate-ccw"
          title="Desfazer conclusão"
          accessibilityHint="A atividade volta a ficar como não concluída."
          onPress={() => run(() => change("undo"))}
        />
      )}
      <View style={styles.row}>
        {previousId && (
          <View style={styles.grow}>
            <Button
              secondary
              icon="arrow-left"
              title="Anterior"
              accessibilityLabel="Atividade anterior"
              onPress={() => openLesson(previousId)}
            />
          </View>
        )}
        {/* Avançar sem concluir; quando a ação principal já leva à próxima, este atalho sai. */}
        {nextId && !(student && lesson.available) && (
          <View style={styles.grow}>
            <Button
              secondary
              title="Próxima"
              accessibilityLabel="Próxima atividade"
              onPress={() => openLesson(nextId)}
            />
          </View>
        )}
        {nextId && canComplete && (
          <View style={styles.grow}>
            <Button
              secondary
              title="Pular"
              accessibilityLabel="Próxima atividade, sem concluir esta"
              onPress={() => openLesson(nextId)}
            />
          </View>
        )}
      </View>
    </ScreenLayout>
  );
}
