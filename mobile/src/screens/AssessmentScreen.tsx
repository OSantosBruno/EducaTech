import React, { useCallback, useEffect, useRef, useState } from "react";
import { Alert, AppState, Image, Pressable, StyleSheet, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, ApiError, assetUrl, getSession } from "../api";
import {
  assessmentSecondsRemaining,
  createAssessmentSubmission,
  type AssessmentSubmission,
} from "../assessment-timer.mjs";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import {
  Button,
  Card,
  EmptyState,
  Heading,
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
import { radius } from "../components/tokens";
import type { ScreenProps } from "../navigation";
import { courseCacheRevision } from "../storage";
import type { Assessment, Attempt, PersonalDataAssessmentSession, QuizSession } from "../types";

type SessionState = "checking" | "open" | "error" | "closed";

interface AssessmentScope {
  uid: string;
  assessmentId: string;
  student: boolean;
  active: boolean;
  assessment: Assessment | null;
  quizSession: QuizSession | null;
  clock: { deadline: number; offset: number } | null;
  answers: Record<string, string>;
  draftSaving: Promise<unknown>;
  submission: AssessmentSubmission;
  confirming: boolean;
  status: SessionState;
  revision: number | null;
  initialLoad: Promise<void> | null;
  checking: Promise<boolean> | null;
  checkGeneration: number;
  stateRequest: number;
  initialError: string;
}

const optionStyles = ({ palette: p }: Theme) =>
  StyleSheet.create({
    radio: {
      width: 20,
      height: 20,
      borderRadius: radius.pill,
      borderWidth: 2,
      borderColor: p.inkMuted,
      alignItems: "center",
      justifyContent: "center",
    },
    radioChecked: { borderColor: p.violet },
    dot: {
      width: 10,
      height: 10,
      borderRadius: radius.pill,
      backgroundColor: p.violet,
    },
    timer: { flexDirection: "row", alignItems: "center", gap: 8 },
  });

// Alternativa como botão de opção, com contorno de foco e estado lido pelo leitor de tela.
function OptionButton({
  text,
  checked,
  disabled,
  onPress,
}: {
  text: string;
  checked: boolean;
  disabled: boolean;
  onPress: () => void;
}) {
  const styles = useStyles();
  const local = useThemedStyles(optionStyles);
  const [focused, setFocused] = useState(false);
  return (
    <Pressable
      accessibilityRole="radio"
      accessibilityState={{ checked, disabled }}
      disabled={disabled}
      onPress={onPress}
      onFocus={() => setFocused(true)}
      onBlur={() => setFocused(false)}
      style={[
        styles.option,
        checked && styles.selected,
        focused && styles.focused,
      ]}
    >
      <View style={[local.radio, checked && local.radioChecked]}>
        {checked && <View style={local.dot} />}
      </View>
      <Text style={[styles.body, styles.grow]}>{text}</Text>
    </Pressable>
  );
}

export function AssessmentScreen({
  navigation,
  route,
}: ScreenProps<"Assessment">) {
  const { assessmentId } = route.params;
  const { uid, student, setMessage, refreshOverview } = useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(optionStyles);
  const { palette } = useTheme();
  const [assessment, setAssessment] = useState<Assessment | null>(null);
  const [quizSession, setQuizSession] = useState<QuizSession | null>(null);
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [submissionError, setSubmissionError] = useState("");
  const [seconds, setSeconds] = useState<number | null>(null);
  const [result, setResult] = useState<Attempt | null>(null);
  const [sessionState, setSessionState] = useState<SessionState>("checking");
  const currentRevision = assessment ? courseCacheRevision(uid, assessment.courseId) : null;
  const [sessionError, setSessionError] = useState("");
  const visibility = useRef({
    focused: navigation.isFocused(),
    active: AppState.currentState === "active",
    generation: 0,
  });
  const activeScope = useRef<AssessmentScope | null>(null);
  const identity = useRef({ uid, assessmentId, student });
  identity.current = { uid, assessmentId, student };
  const submitRef = useRef(submit);
  const resumeRef = useRef(resume);

  function isCurrent(scope: AssessmentScope | null): scope is AssessmentScope {
    return (
      scope !== null &&
      scope.active &&
      activeScope.current === scope &&
      identity.current.uid === scope.uid &&
      identity.current.assessmentId === scope.assessmentId &&
      identity.current.student === scope.student &&
      getSession()?.user.id === scope.uid
    );
  }

  function isVisible(scope: AssessmentScope | null, generation = visibility.current.generation): scope is AssessmentScope {
    return isCurrent(scope) && visibility.current.focused &&
      visibility.current.active && visibility.current.generation === generation;
  }

  function revisionMatches(scope: AssessmentScope) {
    return !scope.assessment || scope.revision === courseCacheRevision(scope.uid, scope.assessment.courseId);
  }

  function canAct(scope: AssessmentScope | null): scope is AssessmentScope {
    return isVisible(scope) && scope.status === "open" && revisionMatches(scope);
  }

  function publish(scope: AssessmentScope) {
    setAssessment(scope.assessment);
    setQuizSession(scope.quizSession);
    setAnswers(scope.answers);
    setSeconds(scope.clock
      ? assessmentSecondsRemaining(scope.clock.deadline, scope.clock.offset, Date.now())
      : null);
  }

  async function checkSession(scope: AssessmentScope): Promise<boolean> {
    if (!isVisible(scope) || !scope.quizSession || scope.status === "closed") return false;
    const generation = visibility.current.generation;
    if (scope.checking && scope.checkGeneration === generation) return scope.checking;
    const sessionId = scope.quizSession.id;
    const request = ++scope.stateRequest;
    const courseId = scope.assessment?.courseId;
    const revision = courseId ? courseCacheRevision(scope.uid, courseId) : null;
    const current = () => isVisible(scope, generation) &&
      scope.stateRequest === request && scope.quizSession?.id === sessionId;
    scope.status = "checking";
    scope.checkGeneration = generation;
    setSessionState("checking");
    setSessionError("");
    scope.checking = (async () => {
      try {
        if (!current()) return false;
        const state = await api<PersonalDataAssessmentSession>(`/assessment-sessions/${sessionId}`);
        if (!current()) return false;
        if (state.closedAt !== null) {
          scope.status = "closed";
          scope.confirming = false;
          scope.clock = null;
          scope.quizSession = null;
          scope.assessment = null;
          scope.answers = {};
          setAssessment(null);
          setQuizSession(null);
          setAnswers({});
          setSeconds(null);
          setSubmitting(false);
          setResult(null);
          setSessionState("closed");
          return false;
        }
        if (courseId && revision !== courseCacheRevision(scope.uid, courseId))
          throw new Error("A disciplina foi alterada. Verifique novamente a sessão.");
        if (!scope.assessment) {
          const data = await api<Assessment>(`/assessments/${scope.assessmentId}`);
          if (!current()) return false;
          scope.assessment = data;
          scope.revision = courseCacheRevision(scope.uid, data.courseId);
        } else {
          scope.revision = revision;
        }
        if (!current()) return false;
        if (scope.clock) scope.clock.deadline = new Date(state.deadline).getTime();
        scope.status = "open";
        publish(scope);
        setSubmitting(scope.submission.inFlight);
        setSessionState("open");
        return true;
      } catch (error) {
        if (current()) {
          scope.status = "error";
          setSessionState("error");
          setSessionError(`Não foi possível verificar a sessão: ${errorMessage(error)}`);
        }
        return false;
      } finally {
        if (scope.stateRequest === request) scope.checking = null;
      }
    })();
    return scope.checking;
  }

  async function resume() {
    const scope = activeScope.current;
    const generation = visibility.current.generation;
    if (!isVisible(scope, generation) || scope.status === "closed") return;
    await scope.initialLoad;
    if (!isVisible(scope, generation)) return;
    setLoading(false);
    if (scope.student) {
      if (scope.quizSession) await checkSession(scope);
      else {
        scope.status = "error";
        setSessionState("error");
        setSessionError(scope.initialError || "Não foi possível abrir a avaliação. Volte às disciplinas para tentar novamente.");
      }
    } else {
      try {
        const data = await api<Assessment>(`/assessments/${scope.assessmentId}`);
        if (!isVisible(scope, generation)) return;
        scope.assessment = data;
        scope.revision = courseCacheRevision(scope.uid, data.courseId);
        scope.status = "open";
        publish(scope);
        setSessionState("open");
      } catch (error) {
        if (!isVisible(scope, generation)) return;
        scope.status = "error";
        setSessionState("error");
        setSessionError(errorMessage(error));
      }
    }
  }
  resumeRef.current = resume;

  useEffect(() => {
    const scope: AssessmentScope = {
      uid,
      assessmentId,
      student,
      active: true,
      assessment: null,
      quizSession: null,
      clock: null,
      answers: {},
      draftSaving: Promise.resolve(),
      submission: createAssessmentSubmission(),
      confirming: false,
      status: "checking",
      revision: null,
      initialLoad: null,
      checking: null,
      checkGeneration: -1,
      stateRequest: 0,
      initialError: "",
    };
    activeScope.current = scope;
    setAssessment(null);
    setQuizSession(null);
    setAnswers({});
    setSeconds(null);
    setResult(null);
    setSubmitting(false);
    setSubmissionError("");
    setLoading(true);
    setSessionState("checking");
    setSessionError("");

    async function load() {
      try {
        if (!isCurrent(scope)) return;
        // Abre ou retoma a sessão antes de buscar apenas as questões sorteadas.
        const activeSession = student
          ? await api<QuizSession>(
              `/assessments/${assessmentId}/sessions`,
              "POST",
            )
          : null;
        if (!isCurrent(scope)) return;
        // Guardar a identidade permite consultar a mesma sessão ao voltar, sem novo POST.
        scope.quizSession = activeSession;
        // Fixar a diferença de relógio na resposta da sessão, não após buscar a prova.
        scope.clock = activeSession
          ? {
              deadline: new Date(activeSession.deadline).getTime(),
              offset: new Date(activeSession.serverTime).getTime() - Date.now(),
            }
          : null;
        scope.answers = Object.fromEntries(
          activeSession?.answers.map((a) => [a.questionId, a.optionId]) ?? [],
        );
      } catch (error) {
        if (isCurrent(scope)) scope.initialError = errorMessage(error);
      }
    }

    scope.initialLoad = load();
    void resumeRef.current();
    return () => {
      scope.active = false;
      scope.confirming = false;
      if (activeScope.current === scope) activeScope.current = null;
    };
  }, [assessmentId, uid, student, setMessage]);

  useFocusEffect(useCallback(() => {
    visibility.current.focused = true;
    visibility.current.active = AppState.currentState === "active";
    visibility.current.generation++;
    void resumeRef.current();
    return () => {
      visibility.current.focused = false;
      visibility.current.generation++;
      const scope = activeScope.current;
      if (isCurrent(scope)) {
        scope.confirming = false;
        if (scope.status !== "closed") scope.status = "checking";
        setSessionState(scope.status);
      }
    };
  }, [uid, assessmentId, student]));

  useEffect(() => {
    const listener = AppState.addEventListener("change", (state) => {
      visibility.current.active = state === "active";
      visibility.current.generation++;
      const scope = activeScope.current;
      if (!isCurrent(scope)) return;
      if (scope.status !== "closed") scope.status = "checking";
      scope.confirming = false;
      if (visibility.current.focused) {
        setSessionState(scope.status);
        if (state === "active") void resumeRef.current();
      }
    });
    return () => listener.remove();
  }, [uid, assessmentId, student]);
  useEffect(() => {
    const scope = activeScope.current;
    if (isVisible(scope) && scope.student && scope.assessment && !revisionMatches(scope))
      void resumeRef.current();
  }, [uid, assessmentId, student, currentRevision]);


  useEffect(() => {
    const scope = activeScope.current;
    if (!quizSession || result || !canAct(scope) || !scope.student) return;
    const clock = scope.clock;
    if (!clock || scope.quizSession?.id !== quizSession.id) return;
    const update = () => {
      if (!canAct(scope) || scope.submission.completed) return;
      const remaining = assessmentSecondsRemaining(
        clock.deadline,
        clock.offset,
        Date.now(),
      );
      setSeconds(remaining);
      if (remaining === 0) void submitRef.current(true);
    };
    update();
    const timer = setInterval(update, 1000);
    return () => {
      clearInterval(timer);
    };
  }, [quizSession, result, assessmentId, uid, student, sessionState]);

  function choose(questionId: string, optionId: string) {
    const scope = activeScope.current;
    if (
      !canAct(scope) ||
      !scope.student ||
      !scope.quizSession ||
      !scope.clock ||
      scope.submission.inFlight ||
      scope.submission.completed
    )
      return;
    if (
      assessmentSecondsRemaining(
        scope.clock.deadline,
        scope.clock.offset,
        Date.now(),
      ) === 0
    ) {
      setSeconds(0);
      void submitRef.current(true);
      return;
    }
    const sessionId = scope.quizSession.id;
    const generation = visibility.current.generation;
    scope.answers = { ...scope.answers, [questionId]: optionId };
    setAnswers(scope.answers);
    // Rascunhos confirmados em ordem; o envio aguarda a mesma fila.
    scope.draftSaving = scope.draftSaving
      .then(async () => {
        if (!canAct(scope) || !isVisible(scope, generation) || scope.quizSession?.id !== sessionId) return;
        await api(`/assessment-sessions/${sessionId}/answers`, "PUT", {
          answers: [{ questionId, optionId }],
        });
      })
      .catch(async (error: unknown) => {
        if (!isVisible(scope, generation)) return;
        setMessage(`Resposta não confirmada: ${errorMessage(error)}`);
        if (error instanceof ApiError && [403, 404, 409].includes(error.status))
          await checkSession(scope);
      });
  }

  async function submit(automatic: boolean) {
    const scope = activeScope.current;
    if (
      !canAct(scope) ||
      !scope.student ||
      !scope.assessment ||
      !scope.quizSession ||
      !scope.submission.begin(automatic)
    )
      return;
    const sessionId = scope.quizSession.id;
    const generation = visibility.current.generation;
    setSubmitting(true);
    setSubmissionError("");
    let succeeded = false;
    try {
      await scope.draftSaving;
      if (!canAct(scope) || !isVisible(scope, generation)) return;
      const attempt = await api<Attempt>(
        `/assessments/${scope.assessment.id}/attempts`,
        "POST",
        {
          operationId: sessionId,
          sessionId,
          answers: Object.entries(scope.answers).map(([questionId, optionId]) => ({
            questionId,
            optionId,
          })),
        },
      );
      succeeded = true;
      if (!isVisible(scope, generation) || scope.quizSession?.id !== sessionId) return;
      setResult(attempt);
      setMessage(`Avaliação enviada. Nota: ${attempt.score}/100.`);
      void refreshOverview();
    } catch (error) {
      if (isVisible(scope, generation)) {
        const message = `${automatic ? "Falha no envio automático" : "Falha ao enviar a avaliação"}: ${errorMessage(error)}`;
        setSubmissionError(message);
        setMessage(message);
        if (error instanceof ApiError && [403, 404, 409].includes(error.status))
          await checkSession(scope);
      }
    } finally {
      scope.submission.finish(succeeded);
      if (isVisible(scope, generation)) setSubmitting(false);
      else if (isVisible(scope)) void resumeRef.current();
    }
  }
  submitRef.current = submit;

  function requestSubmit() {
    const scope = activeScope.current;
    if (
      !canAct(scope) ||
      !scope.student ||
      !scope.quizSession ||
      !scope.clock ||
      scope.submission.inFlight ||
      scope.submission.completed ||
      scope.confirming
    )
      return;
    const generation = visibility.current.generation;
    if (
      assessmentSecondsRemaining(
        scope.clock.deadline,
        scope.clock.offset,
        Date.now(),
      ) === 0
    ) {
      setSeconds(0);
      void submitRef.current(false);
      return;
    }
    scope.confirming = true;
    const close = () => {
      scope.confirming = false;
    };
    Alert.alert(
      "Enviar avaliação?",
      "Sua nota será calculada e registrada.",
      [
        { text: "Revisar", style: "cancel", onPress: close },
        {
          text: "Enviar",
          onPress: () => {
            close();
            if (isVisible(scope, generation)) void submitRef.current(false);
          },
        },
      ],
      { cancelable: true, onDismiss: close },
    );
  }

  const scope = activeScope.current;
  if (isCurrent(scope) && (!isVisible(scope) || sessionState !== "open" || !revisionMatches(scope)))
    return (
      <ScreenLayout>
        <Title>{route.params.title}</Title>
        {sessionState === "closed" ? (
          <>
            <Text style={styles.notice}>Esta sessão de avaliação foi encerrada. Consulte o histórico para ver as tentativas já registradas.</Text>
            <Button title="Ver histórico" onPress={() => navigation.navigate("Performance")} />
          </>
        ) : sessionState === "error" ? (
          <>
            <Text style={styles.notice} accessibilityRole="alert">{sessionError}</Text>
            {scope.quizSession || !scope.student ? <Button title="Verificar novamente" onPress={() => { void resumeRef.current(); }} /> : null}
            <Button secondary title="Voltar às disciplinas" onPress={() => navigation.navigate("Courses")} />
          </>
        ) : <Skeleton count={2} label="Verificando sessão da avaliação" />}
      </ScreenLayout>
    );

  if (
    !assessment ||
    assessment.id !== assessmentId ||
    !isCurrent(activeScope.current)
  )
    return (
      <ScreenLayout>
        {loading && <Skeleton count={2} label="Carregando avaliação" />}
      </ScreenLayout>
    );

  if (result)
    return (
      <ScreenLayout>
        <Title>{assessment.title}</Title>
        <Card>
          <Heading>Resultado</Heading>
          <Text style={styles.stat}>{result.score}/100</Text>
          <Text style={styles.body}>
            {result.passed
              ? "Parabéns! Você atingiu a nota para aprovação."
              : "Você ainda não atingiu a nota para aprovação. Revise a correção e continue estudando."}
          </Text>
        </Card>
        <Heading>Correção</Heading>
        {(result.review ?? []).map((item, index) => {
          const question = assessment.questions.find(
            (q) => q.id === item.questionId,
          );
          const selected = question?.options.find(
            (o) => o.id === item.selectedOptionId,
          );
          const correctOption = question?.options.find(
            (o) => o.id === item.correctOptionId,
          );
          return (
            <Card key={item.questionId}>
              <Heading>
                {index + 1}. {question?.prompt ?? "Questão"}
              </Heading>
              <Text style={styles.body}>
                Sua resposta:{" "}
                <Text style={styles.strong}>
                  {selected?.text ?? "Sem resposta"}
                </Text>
              </Text>
              {/* Resultado sempre em texto, não só pela cor. */}
              <View style={styles.row}>
                <Icon
                  name={item.correct ? "circle-check" : "x"}
                  size={20}
                  color={item.correct ? palette.success : palette.danger}
                />
                <Text style={item.correct ? styles.correct : styles.incorrect}>
                  Resultado: {item.correct ? "Correta" : "Incorreta"}
                </Text>
              </View>
              <Text style={styles.body}>
                Alternativa correta:{" "}
                <Text style={styles.strong}>{correctOption?.text ?? "—"}</Text>
              </Text>
              {item.explanation ? (
                <Text style={styles.body}>Explicação: {item.explanation}</Text>
              ) : null}
            </Card>
          );
        })}
        <Button
          title="Voltar à disciplina"
          onPress={() => navigation.goBack()}
        />
        <Button
          secondary
          title="Ver meu aprendizado"
          onPress={() => navigation.navigate("Profile")}
        />
      </ScreenLayout>
    );

  return (
    <ScreenLayout>
      <Title>{assessment.title}</Title>
      <Text style={styles.muted}>
        {student
          ? `Tentativa ${assessment.attemptsUsed + 1} de ${assessment.maxAttempts} · `
          : ""}
        {assessment.questions.length} questões · {assessment.timeLimitMinutes}{" "}
        minutos
        {student ? " · vale a maior nota" : ""}
        {!student && assessment.drawCount !== null
          ? ` · cada aluno recebe ${assessment.drawCount} questões sorteadas`
          : ""}
        {!student && assessment.shuffleOptions
          ? " · alternativas embaralhadas"
          : ""}
        {!student
          ? ` · ${assessment.maxAttempts} ${assessment.maxAttempts === 1 ? "tentativa" : "tentativas"} por aluno`
          : ""}
      </Text>
      {!student && (
        <Text style={styles.notice}>
          Prévia da equipe: todas as questões ativas, sem gabarito.
        </Text>
      )}
      {seconds !== null && (
        <View style={[styles.notice, local.timer]}>
          <Icon name="clock" size={20} color={palette.ink} />
          <Text accessibilityRole="timer" style={[styles.body, styles.grow]}>
            Tempo restante: {String(Math.floor(seconds / 60)).padStart(2, "0")}:
            {String(seconds % 60).padStart(2, "0")}
            {seconds === 0
              ? submissionError
                ? " · Prazo encerrado. O envio falhou; tente enviar novamente."
                : " · Prazo encerrado. Envio das respostas salvas em andamento."
              : ""}
          </Text>
        </View>
      )}
      {assessment.questions.length === 0 && (
        <EmptyState icon="circle-help" message="Nenhuma questão disponível." />
      )}
      {assessment.questions.map((question, index) => (
        <Card key={question.id}>
          <Heading>
            {index + 1}. {question.prompt}
          </Heading>
          {question.imagePath && (
            <Image
              source={{ uri: assetUrl(question.imagePath) }}
              accessibilityLabel={question.imageAlt || "Diagrama da questão"}
              resizeMode="contain"
              style={styles.image}
            />
          )}
          <View
            accessibilityRole="radiogroup"
            accessibilityLabel={`Alternativas da questão ${index + 1}`}
            style={styles.stack}
          >
            {question.options.map((option) => (
              <OptionButton
                key={option.id}
                text={option.text}
                checked={answers[question.id] === option.id}
                disabled={!student || submitting || seconds === 0}
                onPress={() => choose(question.id, option.id)}
              />
            ))}
          </View>
        </Card>
      ))}
      {!!submissionError && (
        <Text
          style={styles.notice}
          accessibilityRole="alert"
          accessibilityLiveRegion="polite"
        >
          {submissionError}
        </Text>
      )}
      {student && (
        <Button
          disabled={submitting || assessment.questions.length === 0}
          title={
            submitting
              ? "Enviando avaliação..."
              : submissionError
                ? "Tentar enviar novamente"
                : "Enviar avaliação"
          }
          onPress={requestSubmit}
        />
      )}
    </ScreenLayout>
  );
}
