import React, { useEffect, useRef, useState } from "react";
import { Alert, Image, Pressable, StyleSheet, Text, View } from "react-native";
import * as Crypto from "expo-crypto";
import { api, assetUrl } from "../api";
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
import type { Assessment, Attempt, QuizSession } from "../types";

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
  const { student, busy, run, setMessage, refreshOverview } = useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(optionStyles);
  const { palette } = useTheme();
  const [assessment, setAssessment] = useState<Assessment | null>(null);
  const [quizSession, setQuizSession] = useState<QuizSession | null>(null);
  const [answers, setAnswers] = useState<Record<string, string>>({});
  const [operationId, setOperationId] = useState("");
  const [seconds, setSeconds] = useState<number | null>(null);
  const [result, setResult] = useState<Attempt | null>(null);
  const draftSaving = useRef<Promise<unknown>>(Promise.resolve());

  useEffect(() => {
    let active = true;
    void run(async () => {
      // Aluno: abre (ou retoma) a sessão ANTES de buscar a prova, porque só as questões
      // sorteadas na sessão aberta são devolvidas. Provas exigem conexão; o gabarito nunca vem.
      const activeSession = student
        ? await api<QuizSession>(
            `/assessments/${assessmentId}/sessions`,
            "POST",
          )
        : null;
      const data = await api<Assessment>(`/assessments/${assessmentId}`);
      if (!active) return;
      setAssessment(data);
      setQuizSession(activeSession);
      setAnswers(
        Object.fromEntries(
          activeSession?.answers.map((a) => [a.questionId, a.optionId]) ?? [],
        ),
      );
      setOperationId(activeSession?.id ?? Crypto.randomUUID());
    });
    return () => {
      active = false;
    };
  }, [assessmentId, student, run]);

  useEffect(() => {
    if (!quizSession || result) return;
    // Cronômetro pelo relógio do servidor, corrigindo a diferença do aparelho.
    const offset = new Date(quizSession.serverTime).getTime() - Date.now();
    const update = () =>
      setSeconds(
        Math.max(
          0,
          Math.ceil(
            (new Date(quizSession.deadline).getTime() - Date.now() - offset) /
              1000,
          ),
        ),
      );
    update();
    const timer = setInterval(update, 1000);
    return () => clearInterval(timer);
  }, [quizSession, result]);

  function choose(questionId: string, optionId: string) {
    setAnswers((current) => ({ ...current, [questionId]: optionId }));
    if (!quizSession) return;
    // Rascunho salvo no servidor a cada escolha, em ordem.
    draftSaving.current = draftSaving.current
      .then(() =>
        api(`/assessment-sessions/${quizSession.id}/answers`, "PUT", {
          answers: [{ questionId, optionId }],
        }),
      )
      .catch((error: unknown) =>
        setMessage(`Resposta não confirmada: ${errorMessage(error)}`),
      );
  }

  async function submit() {
    if (!assessment) return;
    await draftSaving.current;
    const attempt = await api<Attempt>(
      `/assessments/${assessment.id}/attempts`,
      "POST",
      {
        operationId,
        sessionId: quizSession?.id,
        answers: Object.entries(answers).map(([questionId, optionId]) => ({
          questionId,
          optionId,
        })),
      },
    );
    setResult(attempt);
    setMessage(`Avaliação enviada. Nota: ${attempt.score}/100.`);
    void refreshOverview();
  }

  if (!assessment)
    return (
      <ScreenLayout>
        {busy && <Skeleton count={2} label="Carregando avaliação" />}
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
              ? " · Prazo encerrado. Envie para registrar as respostas salvas."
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
                disabled={!student || seconds === 0}
                onPress={() => choose(question.id, option.id)}
              />
            ))}
          </View>
        </Card>
      ))}
      {student && (
        <Button
          disabled={busy || assessment.questions.length === 0}
          title="Enviar avaliação"
          onPress={() =>
            Alert.alert(
              "Enviar avaliação?",
              "Sua nota será calculada e registrada.",
              [
                { text: "Revisar", style: "cancel" },
                { text: "Enviar", onPress: () => void run(submit) },
              ],
            )
          }
        />
      )}
    </ScreenLayout>
  );
}
