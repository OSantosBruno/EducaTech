import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Button, Card, EmptyState, RowLink, ScreenLayout, Skeleton, Title } from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { MeetingDto } from "../types";

const PAGE_SIZE = 50;
const MAX_PAGE = 10000;

export function DiaryScreen({ route, navigation }: ScreenProps<"Diary">) {
  const { cohortId, title } = route.params;
  const { uid, student, setOffline } = useSignedIn();
  const styles = useStyles();
  const [page, setPage] = useState(1);
  const [items, setItems] = useState<MeetingDto[] | null>(null);
  const [error, setError] = useState("");
  const [reload, setReload] = useState(0);

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      setError("");
      cached(uid, `diary.${cohortId}.${page}`, () =>
        api<MeetingDto[]>(`/cohorts/${cohortId}/meetings?page=${page}`),
      )
        .then((result) => {
          if (!active) return;
          setItems(result.data);
          setOffline(result.offline);
        })
        .catch((cause: unknown) => {
          if (active) setError(errorMessage(cause));
        });
      return () => { active = false; };
    }, [uid, cohortId, page, reload, setOffline]),
  );

  const loading = items === null && !error;
  return (
    <ScreenLayout eyebrow={title}>
      <Title>Diário da turma</Title>
      <Text style={styles.muted}>
        {student
          ? "Consulte o conteúdo das aulas e seus próprios registros de presença, inclusive no histórico arquivado."
          : "Consulta das aulas. O registro de aulas e a gestão da chamada ficam na versão Web."}
      </Text>
      {error ? (
        <>
          <Text accessibilityRole="alert" accessibilityLiveRegion="polite" style={styles.notice}>{error}</Text>
          <Button secondary title="Tentar novamente" accessibilityLabel="Tentar carregar o diário novamente" onPress={() => setReload((value) => value + 1)} />
        </>
      ) : items === null ? (
        <Skeleton label="Carregando diário" />
      ) : items.length === 0 ? (
        <EmptyState icon="book-open" message={page > 1 ? "Nenhuma aula nesta página." : "Nenhuma aula registrada nesta turma."} />
      ) : (
        <Card>
          {items.map((meeting) => {
            const status = [
              new Date(meeting.startsAt).toLocaleString("pt-BR"),
              meeting.archived ? "Aula arquivada · Somente leitura" : "Aula ativa · Somente leitura no aplicativo",
              ...(meeting.cohortArchived ? ["Turma arquivada"] : []),
              ...(student ? [meeting.present === null ? "Presença não registrada" : meeting.present ? "Presente" : "Ausente"] : []),
              ...(student && meeting.recordedAt ? [`Registro: ${new Date(meeting.recordedAt).toLocaleString("pt-BR")}`] : []),
            ].join(" · ");
            return <RowLink key={meeting.id} title={meeting.title} subtitle={status} accessibilityLabel={`Abrir aula ${meeting.title}. ${status}`} onPress={() => navigation.navigate("Meeting", { meetingId: meeting.id })} />;
          })}
        </Card>
      )}
      <Text style={styles.muted} accessibilityLiveRegion="polite">Página {page}</Text>
      <View style={styles.between}>
        {page > 1 ? <Button secondary icon="chevron-left" title="Página anterior" disabled={loading} accessibilityLabel={`Página anterior, ${page - 1}`} onPress={() => setPage(page - 1)} /> : <View />}
        {items?.length === PAGE_SIZE && page < MAX_PAGE ? <Button secondary icon="chevron-right" title="Próxima página" accessibilityLabel={`Próxima página, ${page + 1}`} onPress={() => setPage(page + 1)} /> : <View />}
      </View>
    </ScreenLayout>
  );
}
