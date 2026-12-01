import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import {
  Button,
  Card,
  EmptyState,
  RowLink,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { CohortDto } from "../types";

const PAGE_SIZE = 50;
const MAX_PAGE = 10000;

// Apenas consulta: criação e gestão de participantes permanecem na Web.
export function CohortsScreen({ route, navigation }: ScreenProps<"Cohorts">) {
  const { courseId, title } = route.params;
  const { uid, student, setOffline } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [page, setPage] = useState(1);
  const [items, setItems] = useState<CohortDto[] | null>(null);
  const [error, setError] = useState("");
  const [reload, setReload] = useState(0);

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      setError("");
      cached(uid, `cohorts.${courseId}.${page}`, () =>
        api<CohortDto[]>(`/courses/${courseId}/cohorts?page=${page}`),
      )
        .then((result) => {
          if (!active) return;
          setItems(result.data);
          setOffline(result.offline);
        })
        .catch((cause: unknown) => {
          if (!active) return;
          setError(errorMessage(cause));
        });
      return () => {
        active = false;
      };
    }, [uid, courseId, page, reload, setOffline]),
  );

  const loading = items === null && !error;

  return (
    <ScreenLayout eyebrow={title}>
      <Title>Turmas · {title}</Title>
      <Text style={styles.muted}>
        {student
          ? "Consulte suas turmas atuais e anteriores nesta disciplina, inclusive as arquivadas."
          : "Consulte as turmas desta disciplina. A criação e a gestão de participantes ficam na versão Web."}
      </Text>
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
            accessibilityLabel="Tentar carregar as turmas novamente"
            onPress={() => setReload((value) => value + 1)}
          />
        </>
      ) : items === null ? (
        <Skeleton label="Carregando turmas" />
      ) : items.length === 0 ? (
        <EmptyState
          icon="users"
          message={
            page > 1
              ? "Nenhuma turma nesta página."
              : student
                ? "Você ainda não tem vínculos com turmas nesta disciplina."
                : "Nenhuma turma cadastrada nesta disciplina."
          }
        />
      ) : (
        <Card>
          {items.map((cohort) => {
            const status = [
              cohort.archived ? "Arquivada" : "Ativa",
              ...(student
                ? [cohort.activeMember ? "Vínculo atual" : "Vínculo anterior"]
                : []),
              `${cohort.activeMembers} ${cohort.activeMembers === 1 ? "participante ativo" : "participantes ativos"}`,
            ].join(" · ");
            return (
              <RowLink
                key={cohort.id}
                title={cohort.title}
                subtitle={status}
                leading={
                  <Icon name="users" size={22} color={palette.violet} />
                }
                accessibilityLabel={`Abrir turma ${cohort.title}. ${status}`}
                onPress={() =>
                  navigation.navigate("Cohort", { cohortId: cohort.id })
                }
              />
            );
          })}
        </Card>
      )}
      <Text style={styles.muted} accessibilityLiveRegion="polite">
        Página {page}
      </Text>
      <View style={styles.between}>
        {page > 1 ? (
          <Button
            secondary
            icon="chevron-left"
            title="Página anterior"
            disabled={loading}
            accessibilityLabel={`Página anterior, ${page - 1}`}
            onPress={() => setPage(page - 1)}
          />
        ) : (
          <View />
        )}
        {items?.length === PAGE_SIZE && page < MAX_PAGE ? (
          <Button
            secondary
            icon="chevron-right"
            title="Próxima página"
            accessibilityLabel={`Próxima página, ${page + 1}`}
            onPress={() => setPage(page + 1)}
          />
        ) : (
          <View />
        )}
      </View>
    </ScreenLayout>
  );
}
