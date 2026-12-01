import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  Card,
  EmptyState,
  Heading,
  ProgressBar,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles } from "../components/theme";
import { cached } from "../storage";
import type { Performance } from "../types";

// Desempenho por disciplina: progresso, nota e frequência do ciclo atual.
export function PerformanceScreen() {
  const { uid, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const [items, setItems] = useState<Performance[] | null>(null);

  // Sem rede, `cached` devolve a última cópia salva deste aluno e a faixa indica leitura offline.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      cached(uid, "performance", () => api<Performance[]>("/me/performance"))
        .then((result) => {
          if (!active || getSession()?.user.id !== uid) return;
          setItems(result.data);
          setOffline(result.offline);
        })
        .catch((error: unknown) => {
          if (!active || getSession()?.user.id !== uid) return;
          setItems([]);
          setMessage(errorMessage(error));
        });
      return () => {
        active = false;
      };
    }, [uid, setMessage, setOffline]),
  );
  return (
    <ScreenLayout>
      <Title>Desempenho</Title>
      {items === null ? (
        <Skeleton label="Carregando desempenho" />
      ) : items.length === 0 ? (
        <EmptyState
          icon="chart-column"
          message="Nenhuma disciplina com desempenho registrado."
        />
      ) : (
        items.map((item) => (
          <Card key={`${item.courseId}-${item.learningCycle}`}>
            <Heading>{item.courseTitle}</Heading>
            {item.cancelledAt ? (
              <Text style={styles.pill}>Cancelada</Text>
            ) : null}
            <Text style={styles.stat}>Progresso: {item.progress}%</Text>
            <ProgressBar
              value={item.progress}
              label={`Progresso em ${item.courseTitle}`}
            />
            <Text style={styles.muted}>
              {item.completedLessons} de {item.totalLessons} atividades
              concluídas
            </Text>
            <View style={styles.row}>
              <View style={styles.grow}>
                <Text style={styles.muted}>Nota</Text>
                <Text style={[styles.body, styles.strong]}>
                  {item.grade === null
                    ? "Sem nota"
                    : `${item.grade.toLocaleString("pt-BR")} de 10`}
                </Text>
              </View>
              <View style={styles.grow}>
                <Text style={styles.muted}>Frequência</Text>
                <Text style={[styles.body, styles.strong]}>
                  {item.attendance === null
                    ? "Sem frequência lançada"
                    : `${item.attendance.toLocaleString("pt-BR")}%`}
                </Text>
              </View>
            </View>
          </Card>
        ))
      )}
    </ScreenLayout>
  );
}
