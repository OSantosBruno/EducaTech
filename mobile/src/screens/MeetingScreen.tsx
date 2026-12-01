import React, { useCallback, useState } from "react";
import { Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Button, Card, Heading, ScreenLayout, Skeleton, Title } from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { MeetingDto } from "../types";

// O detalhe usa apenas o DTO autorizado pelo servidor, nunca a chamada da equipe.
export function MeetingScreen({ route }: ScreenProps<"Meeting">) {
  const { meetingId } = route.params;
  const { uid, student, setOffline } = useSignedIn();
  const styles = useStyles();
  const [meeting, setMeeting] = useState<MeetingDto | null>(null);
  const [error, setError] = useState("");
  const [reload, setReload] = useState(0);

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setMeeting(null);
      setError("");
      cached(uid, `meeting.${meetingId}`, () => api<MeetingDto>(`/meetings/${meetingId}`))
        .then((result) => {
          if (!active) return;
          setMeeting(result.data);
          setOffline(result.offline);
        })
        .catch((cause: unknown) => {
          if (active) setError(errorMessage(cause));
        });
      return () => { active = false; };
    }, [uid, meetingId, reload, setOffline]),
  );

  if (!meeting) return (
    <ScreenLayout eyebrow="Diário da turma">
      <Title>Aula</Title>
      {error ? (
        <>
          <Text accessibilityRole="alert" accessibilityLiveRegion="polite" style={styles.notice}>{error}</Text>
          <Button secondary title="Tentar novamente" accessibilityLabel="Tentar carregar a aula novamente" onPress={() => setReload((value) => value + 1)} />
        </>
      ) : <Skeleton count={2} label="Carregando aula" />}
    </ScreenLayout>
  );

  return (
    <ScreenLayout eyebrow={meeting.courseTitle}>
      <Title>{meeting.title}</Title>
      <Text style={styles.pill}>{meeting.archived ? "Aula arquivada" : "Aula ativa"}</Text>
      {meeting.cohortArchived && <Text style={styles.pill}>Turma arquivada</Text>}
      <Text style={styles.notice}>
        {meeting.archived || meeting.cohortArchived
          ? "Este histórico está arquivado e permanece disponível somente para consulta."
          : "Somente leitura no aplicativo."}
      </Text>
      <Text style={styles.body}>{meeting.cohortTitle}</Text>
      <Text style={styles.muted}>Data e horário: {new Date(meeting.startsAt).toLocaleString("pt-BR")}</Text>
      <Card>
        <Heading>Conteúdo ministrado</Heading>
        <Text selectable style={styles.body}>{meeting.content}</Text>
      </Card>
      {student ? (
        <Card>
          <Heading>Sua presença</Heading>
          <Text style={styles.body}>{meeting.present === null ? "Não registrado" : meeting.present ? "Presente" : "Ausente"}</Text>
          <Text style={styles.muted}>
            {meeting.recordedAt
              ? `Registrado em ${new Date(meeting.recordedAt).toLocaleString("pt-BR")}`
              : "Nenhum lançamento de presença para você nesta aula."}
          </Text>
        </Card>
      ) : (
        <Text style={styles.muted}>O registro de aulas e a gestão da chamada ficam na versão Web.</Text>
      )}
    </ScreenLayout>
  );
}
