import React, { useCallback, useState } from "react";
import { Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  Card,
  EmptyState,
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles } from "../components/theme";
import { cached } from "../storage";
import type { Notice } from "../types";
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");

// Avisos da instituição. O conteúdo é exibido como texto puro, nunca como HTML.
export function NoticesScreen() {
  const { uid, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const [items, setItems] = useState<Notice[] | null>(null);

  // Sem rede, `cached` devolve a última cópia salva deste aluno e a faixa indica leitura offline.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      cached(uid, "notices", () => api<Notice[]>("/announcements"))
        .then((result) => {
          if (!active) return;
          setItems(result.data);
          setOffline(result.offline);
        })
        .catch((error: unknown) => {
          if (!active) return;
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
      <Title>Avisos</Title>
      {items === null ? (
        <Skeleton label="Carregando avisos" />
      ) : items.length === 0 ? (
        <EmptyState icon="megaphone" message="Nenhum aviso publicado." />
      ) : (
        items.map((item) => (
          <Card key={item.id}>
            <Heading>{item.title}</Heading>
            <Text style={styles.muted}>
              {formatDate(item.createdAt)} · {item.authorName}
            </Text>
            <Text style={styles.body}>{item.content}</Text>
          </Card>
        ))
      )}
    </ScreenLayout>
  );
}
