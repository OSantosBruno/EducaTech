import React, { useCallback, useState } from "react";
import { Alert, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import { RichText } from "../components/RichText";
import {
  Button,
  Card,
  ChoiceGroup,
  EmptyState,
  Field,
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { ContentFormat, ForumPost, ForumRole, ForumTopic } from "../types";

const roleLabel: Record<ForumRole, string> = {
  Student: "Aluno",
  Teacher: "Professor",
  Coordinator: "Coordenador",
  Admin: "Administrador",
};
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");
const hiddenNotice = (post: ForumPost) =>
  post.hiddenByAuthor
    ? "Mensagem ocultada pelo autor."
    : `Mensagem ocultada pela equipe. Motivo: ${post.hiddenReason ?? "não informado"}.`;

// Tópico do fórum. A moderação de mensagens de outras pessoas fica no Web;
// aqui o aluno só edita (até 15 minutos) ou oculta o que é seu.
export function ForumTopicScreen({
  navigation,
  route,
}: ScreenProps<"ForumTopic">) {
  const { topicId } = route.params;
  const { uid, busy, run, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [topic, setTopic] = useState<ForumTopic | null>(null);
  const [loading, setLoading] = useState(true);
  const [reply, setReply] = useState("");
  const [replyFormat, setReplyFormat] = useState<ContentFormat>("plain");
  const [editing, setEditing] = useState<{
    id: string;
    body: string;
    contentFormat: ContentFormat;
  } | null>(null);

  const load = useCallback(async () => {
    const result = await cached(uid, `forum.topic.${topicId}`, () =>
      api<ForumTopic>(`/forum/topics/${topicId}`),
    );
    setTopic(result.data);
    setOffline(result.offline);
  }, [uid, topicId, setOffline]);

  useFocusEffect(
    useCallback(() => {
      setLoading(true);
      load()
        .catch((error: unknown) => setMessage(errorMessage(error)))
        .finally(() => setLoading(false));
    }, [load, setMessage]),
  );

  const sendReply = () =>
    run(async () => {
      await api<{ id: string }>(`/forum/topics/${topicId}/posts`, "POST", {
        body: replyFormat === "markdown" ? reply : reply.trim(),
        contentFormat: replyFormat,
      });
      setReply("");
      setReplyFormat("plain");
      await load();
    });

  const saveEdit = () =>
    run(async () => {
      if (!editing) return;
      await api<void>(`/forum/posts/${editing.id}`, "PUT", {
        body: editing.contentFormat === "markdown"
          ? editing.body
          : editing.body.trim(),
        contentFormat: editing.contentFormat,
      });
      setEditing(null);
      await load();
    });

  const confirmHidePost = (post: ForumPost) =>
    Alert.alert(
      "Ocultar sua mensagem?",
      "Ela deixa de aparecer para as outras pessoas do fórum.",
      [
        { text: "Cancelar", style: "cancel" },
        {
          text: "Ocultar",
          style: "destructive",
          onPress: () =>
            void run(async () => {
              await api<void>(`/forum/posts/${post.id}/hide`, "POST", {});
              await load();
            }),
        },
      ],
    );

  const confirmHideTopic = () =>
    Alert.alert(
      "Ocultar seu tópico?",
      "O tópico e as respostas deixam de aparecer no fórum.",
      [
        { text: "Cancelar", style: "cancel" },
        {
          text: "Ocultar tópico",
          style: "destructive",
          onPress: () =>
            void run(async () => {
              await api<void>(`/forum/topics/${topicId}/hide`, "POST", {});
              navigation.goBack();
            }),
        },
      ],
    );

  if (!topic)
    return (
      <ScreenLayout>
        {loading ? (
          <Skeleton count={2} label="Carregando tópico" />
        ) : (
          <EmptyState icon="messages-square" message="Tópico indisponível." />
        )}
      </ScreenLayout>
    );

  const ownTopic = topic.canHide && topic.posts[0]?.mine === true;
  return (
    <ScreenLayout eyebrow={topic.courseTitle}>
      <Title>{topic.title}</Title>
      {topic.hidden && (
        <View style={[styles.notice, styles.row]}>
          <Icon name="eye-off" size={20} color={palette.ink} />
          <Text style={[styles.body, styles.strong, styles.grow]}>
            Tópico ocultado
            {topic.hiddenReason ? `. Motivo: ${topic.hiddenReason}` : ""}. Novas
            respostas não são aceitas.
          </Text>
        </View>
      )}
      {topic.posts.map((post) => {
        const isEditing = editing?.id === post.id;
        return (
          <Card key={post.id}>
            <Heading>
              {post.authorName} · {roleLabel[post.authorRole]}
              {post.mine ? " (você)" : ""}
            </Heading>
            <Text style={styles.muted}>
              {formatDate(post.createdAt)}
              {post.editedAt ? " (editada)" : ""}
            </Text>
            {post.hidden && (
              <Text style={[styles.body, styles.strong]}>
                {hiddenNotice(post)}
              </Text>
            )}
            {isEditing ? (
              <>
                <ChoiceGroup<ContentFormat>
                  label="Formato da mensagem"
                  value={editing.contentFormat}
                  onChange={(contentFormat) => {
                    if (!busy) setEditing({ ...editing, contentFormat });
                  }}
                  options={[
                    { value: "plain", label: "Texto puro" },
                    { value: "markdown", label: "Markdown" },
                  ]}
                />
                <Field
                  label="Editar mensagem"
                  value={editing.body}
                  onChangeText={(value) =>
                    setEditing({ ...editing, body: value })
                  }
                  maxLength={4000}
                  multiline
                  textAlignVertical="top"
                />
                <Button
                  title="Salvar mensagem"
                  disabled={busy || !editing.body.trim()}
                  onPress={() => void saveEdit()}
                />
                <Button
                  secondary
                  title="Cancelar edição"
                  onPress={() => setEditing(null)}
                />
              </>
            ) : post.body !== null ? (
              <RichText
                raw={post.body}
                contentFormat={post.contentFormat}
                html={post.bodyHtml}
              />
            ) : null}
            {post.mine && post.canEdit && !isEditing && post.body !== null && (
              <Button
                secondary
                icon="pencil"
                title="Editar"
                accessibilityLabel="Editar sua mensagem"
                accessibilityHint="Disponível até 15 minutos após publicar"
                disabled={busy}
                onPress={() => {
                  const body = post.body;
                  if (body !== null) setEditing({
                    id: post.id,
                    body,
                    contentFormat: post.contentFormat ?? "plain",
                  });
                }}
              />
            )}
            {post.mine && post.canHide && !post.hidden && (
              <Button
                secondary
                icon="eye-off"
                title="Ocultar"
                accessibilityLabel="Ocultar sua mensagem"
                disabled={busy}
                onPress={() => confirmHidePost(post)}
              />
            )}
          </Card>
        );
      })}
      {ownTopic && !topic.hidden && (
        <Button
          secondary
          icon="eye-off"
          title="Ocultar tópico"
          accessibilityLabel={`Ocultar seu tópico ${topic.title}`}
          disabled={busy}
          onPress={confirmHideTopic}
        />
      )}
      {!topic.hidden && (
        <Card>
          <Heading>Responder</Heading>
          <ChoiceGroup<ContentFormat>
            label="Formato da mensagem"
            value={replyFormat}
            onChange={(value) => { if (!busy) setReplyFormat(value); }}
            options={[
              { value: "plain", label: "Texto puro" },
              { value: "markdown", label: "Markdown" },
            ]}
          />
          <Field
            label="Sua resposta"
            value={reply}
            onChangeText={setReply}
            maxLength={4000}
            multiline
            textAlignVertical="top"
          />
          <Text style={styles.muted}>
            Responder exige conexão com a internet.
          </Text>
          <Button
            title="Enviar resposta"
            disabled={busy || !reply.trim()}
            onPress={() => void sendReply()}
          />
        </Card>
      )}
    </ScreenLayout>
  );
}
