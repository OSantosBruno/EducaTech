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
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import { cached } from "../storage";
import type { CalendarEvent } from "../types";
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");
const monthLabel = (month: Date) =>
  month.toLocaleString("pt-BR", { month: "long", year: "numeric" });
const dayLabel = (iso: string) =>
  new Date(iso).toLocaleDateString("pt-BR", {
    weekday: "long",
    day: "numeric",
    month: "long",
  });
// Agrupa por dia local de início, mantendo a ordem cronológica.
function groupByDay(events: CalendarEvent[]) {
  const groups = new Map<string, CalendarEvent[]>();
  for (const event of [...events].sort((a, b) =>
    a.startsAt.localeCompare(b.startsAt),
  )) {
    const day = dayLabel(event.startsAt);
    groups.set(day, [...(groups.get(day) ?? []), event]);
  }
  return [...groups.entries()];
}

// Calendário do mês: do primeiro dia do mês ao primeiro dia do seguinte (limite de 62 dias da API).
export function CalendarScreen() {
  const { uid, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [items, setItems] = useState<CalendarEvent[] | null>(null);
  const [month, setMonth] = useState(() => {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), 1);
  });
  const next = new Date(month.getFullYear(), month.getMonth() + 1, 1);
  const monthKey = `${month.getFullYear()}-${String(month.getMonth() + 1).padStart(2, "0")}`;
  const shift = (delta: number) =>
    setMonth(new Date(month.getFullYear(), month.getMonth() + delta, 1));

  // Sem rede, `cached` devolve a última cópia salva deste aluno e a faixa indica leitura offline.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      cached(uid, `calendar.${monthKey}`, () =>
        api<CalendarEvent[]>(
          `/calendar?from=${encodeURIComponent(month.toISOString())}&until=${encodeURIComponent(next.toISOString())}`,
        ),
      )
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
    }, [uid, setMessage, setOffline, monthKey]),
  );
  return (
    <ScreenLayout>
      <Title>Calendário</Title>
      <View style={styles.between}>
        <Button
          secondary
          icon="chevron-left"
          title="Anterior"
          accessibilityLabel={`Mês anterior a ${monthLabel(month)}`}
          onPress={() => shift(-1)}
        />
        <View style={styles.grow}>
          <Text
            accessibilityRole="header"
            style={[styles.heading, { textAlign: "center" }]}
          >
            {monthLabel(month)}
          </Text>
        </View>
        <Button
          secondary
          title="Próximo"
          accessibilityLabel={`Mês seguinte a ${monthLabel(month)}`}
          onPress={() => shift(1)}
        />
      </View>
      {items === null ? (
        <Skeleton count={2} label="Carregando eventos" />
      ) : items.length === 0 ? (
        <EmptyState icon="calendar-days" message="Nenhum evento neste mês." />
      ) : (
        groupByDay(items).map(([day, events]) => (
          <Card key={day}>
            <Heading>{day}</Heading>
            {events.map((event) => (
              <View key={event.id} style={styles.stack}>
                <Text style={[styles.body, styles.strong]}>{event.title}</Text>
                <View style={styles.row}>
                  <Icon name="clock" size={16} color={palette.inkMuted} />
                  <Text style={[styles.muted, styles.grow]}>
                    {formatDate(event.startsAt)} até {formatDate(event.endsAt)}
                  </Text>
                </View>
                {event.description ? (
                  <Text style={styles.body}>{event.description}</Text>
                ) : null}
              </View>
            ))}
          </Card>
        ))
      )}
    </ScreenLayout>
  );
}
