import React, { useCallback, useState } from "react";
import { Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  Button,
  Card,
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { CohortDto } from "../types";

// O detalhe não busca roster nem candidatos, preservando a privacidade dos alunos.
export function CohortScreen({ route, navigation }: ScreenProps<"Cohort">) {
  const { cohortId } = route.params;
  const { uid, student, setOffline } = useSignedIn();
  const styles = useStyles();
  const [cohort, setCohort] = useState<CohortDto | null>(null);
  const [error, setError] = useState("");
  const [reload, setReload] = useState(0);

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setCohort(null);
      setError("");
      cached(uid, `cohort.${cohortId}`, () =>
        api<CohortDto>(`/cohorts/${cohortId}`),
      )
        .then((result) => {
          if (!active) return;
          setCohort(result.data);
          setOffline(result.offline);
        })
        .catch((cause: unknown) => {
          if (!active) return;
          setError(errorMessage(cause));
        });
      return () => {
        active = false;
      };
    }, [uid, cohortId, reload, setOffline]),
  );

  if (!cohort)
    return (
      <ScreenLayout eyebrow="Turma">
        <Title>Turma</Title>
        {error ? (
          <>
            <Text
              accessibilityRole="alert"
              accessibilityLiveRegion="polite"
              style={styles.notice}
            >
              {error}
            </Text>
            <Button
              secondary
              title="Tentar novamente"
              accessibilityLabel="Tentar carregar a turma novamente"
              onPress={() => setReload((value) => value + 1)}
            />
          </>
        ) : (
          <Skeleton count={2} label="Carregando turma" />
        )}
      </ScreenLayout>
    );

  return (
    <ScreenLayout eyebrow={cohort.courseTitle}>
      <Title>{cohort.title}</Title>
      <Text style={styles.pill}>
        {cohort.archived ? "Turma arquivada" : "Turma ativa"}
      </Text>
      {cohort.archived && (
        <Text style={styles.notice}>
          Esta turma está arquivada e permanece disponível apenas para consulta.
        </Text>
      )}
      {student && (
        <Text style={styles.body}>
          {cohort.activeMember
            ? "Você tem vínculo atual com esta turma."
            : "Seu vínculo com esta turma foi encerrado. Você pode continuar consultando este histórico."}
        </Text>
      )}
      {cohort.description ? (
        <Card>
          <Heading>Descrição</Heading>
          <Text selectable style={styles.body}>
            {cohort.description}
          </Text>
        </Card>
      ) : null}
      <Card>
        <Heading>Disciplina</Heading>
        <Text style={styles.body}>{cohort.courseTitle}</Text>
        <Text style={styles.muted}>
          {cohort.activeMembers}{" "}
          {cohort.activeMembers === 1
            ? "participante ativo"
            : "participantes ativos"}
        </Text>
        <Button
          secondary
          icon="book-open"
          title="Abrir disciplina"
          accessibilityLabel={`Abrir disciplina ${cohort.courseTitle}`}
          onPress={() =>
            navigation.navigate("Course", {
              courseId: cohort.courseId,
              title: cohort.courseTitle,
            })
          }
        />
      </Card>
      <Button
        secondary
        icon="book-open"
        title="Diário da turma"
        accessibilityLabel={`Abrir diário da turma ${cohort.title}`}
        onPress={() =>
          navigation.navigate("Diary", {
            cohortId: cohort.id,
            title: cohort.title,
          })
        }
      />
      {cohort.canManage && (
        <Text style={styles.muted}>
          {cohort.archived
            ? "A consulta ao histórico de participantes fica na versão Web."
            : "A edição da turma e a gestão de participantes ficam na versão Web."}
        </Text>
      )}
    </ScreenLayout>
  );
}
