import React, { useCallback, useState } from "react";
import { StyleSheet, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { cached } from "../storage";
import { Icon, type IconName } from "../components/icon";
import {
  Button,
  Card,
  EmptyState,
  RowLink,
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
import type {
  AppNotification,
  NotificationKind,
  NotificationPage,
} from "../types";

const PAGE_SIZE = 30;
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");

const kindIcon: Record<NotificationKind, IconName> = {
  notice: "megaphone",
  forum_reply: "messages-square",
  grade: "chart-column",
  certificate: "award",
  calendar: "calendar-days",
  account: "shield-check",
};

const dotStyles = ({ palette: p }: Theme) =>
  StyleSheet.create({
    dot: {
      width: 10,
      height: 10,
      borderRadius: radius.pill,
      backgroundColor: p.violet,
    },
  });

// Notificações internas (sem push): avisos, respostas no fórum, notas, certificados e eventos.
export function NotificationsScreen({
  navigation,
}: ScreenProps<"Notifications">) {
  const { uid, busy, run, unread, setUnread, setMessage, setOffline } =
    useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(dotStyles);
  const { palette } = useTheme();
  const [items, setItems] = useState<AppNotification[] | null>(null);
  const [page, setPage] = useState(1);
  const [hasMore, setHasMore] = useState(false);

  // A primeira página fica salva para leitura sem conexão; as seguintes exigem rede.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      cached(uid, "notifications-1", () =>
        api<NotificationPage>("/me/notifications?page=1"),
      )
        .then((result) => {
          if (!active) return;
          setItems(result.data.items);
          setPage(1);
          setHasMore(result.data.items.length === PAGE_SIZE);
          setUnread(result.data.unread);
          setOffline(result.offline);
        })
        .catch((error: unknown) => {
          if (!active) return;
          setItems((current) => current ?? []);
          setMessage(errorMessage(error));
        });
      return () => {
        active = false;
      };
    }, [uid, setUnread, setMessage, setOffline]),
  );

  const loadMore = () =>
    run(async () => {
      const next = page + 1;
      const data = await api<NotificationPage>(
        `/me/notifications?page=${next}`,
      );
      setItems((current) => [...(current ?? []), ...data.items]);
      setPage(next);
      setHasMore(data.items.length === PAGE_SIZE);
      setUnread(data.unread);
    });

  const markAll = () =>
    run(async () => {
      await api<void>("/me/notifications/read", "POST", { ids: null });
      setItems((current) =>
        (current ?? []).map((item) => ({ ...item, read: true })),
      );
      setUnread(0);
    });

  // Abre o destino pelo tipo; a marcação como lida segue em paralelo (exige conexão).
  const open = (item: AppNotification) => {
    if (!item.read)
      api<void>("/me/notifications/read", "POST", { ids: [item.id] })
        .then(() => {
          setItems((current) =>
            (current ?? []).map((entry) =>
              entry.id === item.id ? { ...entry, read: true } : entry,
            ),
          );
          setUnread(unread === null ? null : Math.max(0, unread - 1));
        })
        .catch((error: unknown) => setMessage(errorMessage(error)));
    switch (item.kind) {
      case "forum_reply":
        if (item.targetId)
          navigation.navigate("ForumTopic", { topicId: item.targetId });
        return;
      case "certificate":
        navigation.navigate("Certificates");
        return;
      case "grade":
        navigation.navigate("Performance");
        return;
      case "notice":
        navigation.navigate("Notices");
        return;
      case "calendar":
        navigation.navigate("Calendar");
        return;
      case "account":
        // Lembrete de confirmação de e-mail: o reenvio fica no perfil.
        navigation.navigate("Profile");
        return;
    }
  };

  const hasUnread = (items ?? []).some((item) => !item.read) || !!unread;
  return (
    <ScreenLayout>
      <Title>Notificações</Title>
      {unread !== null && (
        <Text accessibilityLiveRegion="polite" style={styles.muted}>
          {unread === 1 ? "1 não lida" : `${unread} não lidas`}
        </Text>
      )}
      {hasUnread && (
        <Button
          secondary
          icon="check"
          title="Marcar todas como lidas"
          disabled={busy}
          onPress={() => void markAll()}
        />
      )}
      {items === null ? (
        <Skeleton label="Carregando notificações" />
      ) : items.length === 0 ? (
        <EmptyState icon="bell" message="Nenhuma notificação por enquanto." />
      ) : (
        <Card>
          {items.map((item) => (
            <RowLink
              key={item.id}
              strong={!item.read}
              title={item.title}
              subtitle={`${item.body} · ${formatDate(item.createdAt)}`}
              leading={
                <Icon
                  name={kindIcon[item.kind] ?? "bell"}
                  size={22}
                  color={item.read ? palette.inkMuted : palette.violet}
                />
              }
              trailing={
                item.read ? null : (
                  <View style={local.dot} accessibilityElementsHidden />
                )
              }
              accessibilityLabel={`${item.read ? "" : "Não lida. "}${item.title}. ${item.body}. ${formatDate(item.createdAt)}`}
              onPress={() => open(item)}
            />
          ))}
        </Card>
      )}
      {hasMore && (
        <Button
          secondary
          title="Carregar mais"
          disabled={busy}
          onPress={() => void loadMore()}
        />
      )}
    </ScreenLayout>
  );
}
