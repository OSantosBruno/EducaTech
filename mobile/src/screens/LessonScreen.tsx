import React, { useCallback, useRef, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, ApiError, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  cachedCourse,
  courseCacheRevision,
  queueLesson,
  readCourseCached,
} from "../storage";
import { CacheInvalidatedError } from "../course-cache.mjs";
import { pendingKind } from "../sync-core.mjs";
import { Icon } from "../components/icon";
import { LessonAttachments } from "../components/LessonAttachments";
import { RichText } from "../components/RichText";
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

interface LessonLoad {
  result: { readonly data: LessonDetail; offline: boolean };
  revision: number;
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
  const [loaded, setLoaded] = useState<{
    uid: string;
    courseId: string;
    revision: number;
    data: LessonDetail;
  } | null>(null);
  const lesson =
    loaded?.uid === uid &&
    loaded.courseId === courseId &&
    loaded.data.id === lessonId &&
    loaded.revision === courseCacheRevision(uid, courseId)
      ? loaded.data
      : null;
  // true quando os dados vieram do servidor agora (canUndo/undoBlockedReason confiáveis).
  const [online, setOnline] = useState(false);
  const [loading, setLoading] = useState(true);
  const [loadError, setLoadError] = useState("");
  const [reload, setReload] = useState(0);
  const request = useRef(0);
  const view = useRef({ uid, courseId, lessonId, focused: false });
  view.current.uid = uid;
  view.current.courseId = courseId;
  view.current.lessonId = lessonId;
  const isCurrent = useCallback(
    () =>
      view.current.focused &&
      view.current.uid === uid &&
      view.current.courseId === courseId &&
      view.current.lessonId === lessonId &&
      getSession()?.user.id === uid,
    [uid, courseId, lessonId],
  );

  const load = useCallback(async () => {
    const revision = courseCacheRevision(uid, courseId);
    try {
      const result = await cachedCourse(uid, courseId, `lesson-${lessonId}`, () =>
        api<LessonDetail>(`/lessons/${lessonId}`),
      );
      return { result, revision };
    } catch (error) {
      if (error instanceof ApiError || error instanceof CacheInvalidatedError)
        throw error;
      const list = await readCourseCached<Lesson[]>(uid, courseId, "lessons");
      const fallback =
        list && fromCourseList(list, lessonId, courseId, courseTitle);
      if (!fallback) throw error;
      return { result: { data: fallback, offline: true }, revision };
    }
  }, [uid, lessonId, courseId, courseTitle]);

  const apply = useCallback(
    ({ result, revision }: LessonLoad) => {
      if (!isCurrent() || revision !== courseCacheRevision(uid, courseId))
        return;
      setLoaded({ uid, courseId, revision, data: result.data });
      setOnline(!result.offline);
      setOffline(result.offline);
    },
    [uid, courseId, isCurrent, setOffline],
  );

  // Voltar pela pilha não exibe dados nem ações de um ciclo invalidado.
  useFocusEffect(
    useCallback(() => {
      view.current.focused = true;
      const id = ++request.current;
      setLoading(true);
      setLoadError("");
      Promise.all([load(), refreshQueue()])
        .then(([result]) => {
          if (isCurrent() && request.current === id) apply(result);
        })
        .catch((error: unknown) => {
          if (isCurrent() && request.current === id)
            setLoadError(errorMessage(error));
        })
        .finally(() => {
          if (isCurrent() && request.current === id) setLoading(false);
        });
      return () => {
        view.current.focused = false;
        request.current++;
      };
    }, [load, apply, refreshQueue, isCurrent, reload]),
  );

  // Concluir e desfazer passam pela fila offline; o envio é tentado logo em seguida.
  async function change(kind: OperationKind) {
    if (
      !lesson ||
      !isCurrent() ||
      loaded?.revision !== courseCacheRevision(uid, courseId)
    ) return false;
    const revision = courseCacheRevision(uid, courseId);
    request.current++;
    const unchanged = () =>
      isCurrent() && revision === courseCacheRevision(uid, courseId);
    await queueLesson(uid, courseId, lesson.id, lesson.learningCycle, kind);
    if (!unchanged()) return false;
    await refreshQueue();
    if (!unchanged()) return false;
    try {
      await synchronize();
      if (!unchanged()) return false;
      apply(await load());
    } catch (error) {
      if (!unchanged() || error instanceof CacheInvalidatedError) return false;
      if (error instanceof ApiError) throw error;
      setOffline(true);
      setOnline(false);
      setMessage(
        kind === "complete"
          ? "Conclusão salva neste dispositivo. Será sincronizada quando a conexão voltar."
          : "Pedido para desfazer salvo neste dispositivo. Será enviado quando a conexão voltar.",
      );
    }
    return unchanged();
  }

  if (!lesson)
    return (
      <ScreenLayout focus>
        {loading ? (
          <Skeleton count={1} label="Carregando atividade" />
        ) : (
          <>
            <Text
              accessibilityRole="alert"
              accessibilityLiveRegion="polite"
              style={styles.notice}
            >
              {loadError || "Atividade indisponível."}
            </Text>
            <Button
              secondary
              title="Tentar novamente"
              onPress={() => setReload((value) => value + 1)}
            />
          </>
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
    (item) =>
      item.courseId === lesson.courseId &&
      item.learningCycle === lesson.learningCycle,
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
          <RichText
            raw={lesson.content || "Esta atividade não tem texto."}
            contentFormat={lesson.contentFormat}
            html={lesson.contentHtml}
          />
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
      {lesson.available && lesson.id === lessonId && (
        <LessonAttachments key={`${uid}.${lessonId}`} lessonId={lessonId} />
      )}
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
              const changed = await change("complete");
              // Sem conexão, a conclusão fica na fila e a próxima abre do mesmo jeito.
              if (changed && nextId) openLesson(nextId);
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
          onPress={() => run(async () => { await change("undo"); })}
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
