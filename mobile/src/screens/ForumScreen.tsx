import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import {
  Button,
  Card,
  ChoiceGroup,
  EmptyState,
  Field,
  Heading,
  RowLink,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { ScreenProps } from "../navigation";
import { cached } from "../storage";
import type { ContentFormat, ForumTopicSummary } from "../types";

const PAGE_SIZE = 50;
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");

// Fórum da disciplina: leitura com cache por página; publicar exige conexão.
export function ForumScreen({ navigation, route }: ScreenProps<"Forum">) {
  const { courseId, title } = route.params;
  const { uid, busy, run, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [page, setPage] = useState(1);
  const [topics, setTopics] = useState<ForumTopicSummary[] | null>(null);
  const [topicTitle, setTopicTitle] = useState("");
  const [body, setBody] = useState("");
  const [contentFormat, setContentFormat] = useState<ContentFormat>("plain");

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setTopics(null);
      cached(uid, `forum.${courseId}.${page}`, () =>
        api<ForumTopicSummary[]>(`/courses/${courseId}/forum?page=${page}`),
      )
        .then((result) => {
          if (!active) return;
          setTopics(result.data);
          setOffline(result.offline);
        })
        .catch((error: unknown) => {
          if (!active) return;
          setTopics([]);
          setMessage(errorMessage(error));
        });
      return () => {
        active = false;
      };
    }, [uid, courseId, page, setMessage, setOffline]),
  );

  const create = () =>
    run(async () => {
      const created = await api<{ id: string }>(
        `/courses/${courseId}/forum`,
        "POST",
        {
          title: topicTitle.trim(),
          body: contentFormat === "markdown" ? body : body.trim(),
          contentFormat,
        },
      );
      setTopicTitle("");
      setBody("");
      setContentFormat("plain");
      navigation.navigate("ForumTopic", { topicId: created.id });
    });

  return (
    <ScreenLayout eyebrow={title}>
      <Title>Fórum · {title}</Title>
      {topics === null ? (
        <Skeleton label="Carregando tópicos" />
      ) : topics.length === 0 ? (
        <EmptyState
          icon="messages-square"
          message={
            page === 1
              ? "Nenhum tópico ainda. Abra o primeiro com a sua dúvida ou ideia."
              : "Nenhum tópico nesta página."
          }
        />
      ) : (
        <Card>
          {topics.map((topic) => (
            <RowLink
              key={topic.id}
              title={topic.title}
              subtitle={`${topic.hidden ? "Tópico ocultado · " : ""}Por ${topic.authorName} em ${formatDate(topic.createdAt)} · ${topic.replies === 1 ? "1 resposta" : `${topic.replies} respostas`} · última mensagem em ${formatDate(topic.lastPostAt)}`}
              leading={
                <Icon
                  name={topic.hidden ? "eye-off" : "messages-square"}
                  size={22}
                  color={palette.violet}
                />
              }
              accessibilityLabel={`Abrir tópico ${topic.title}`}
              onPress={() =>
                navigation.navigate("ForumTopic", { topicId: topic.id })
              }
            />
          ))}
        </Card>
      )}
      <View style={styles.between}>
        {page > 1 ? (
          <Button
            secondary
            icon="chevron-left"
            title="Página anterior"
            accessibilityLabel={`Página anterior, ${page - 1}`}
            onPress={() => setPage(page - 1)}
          />
        ) : (
          <View />
        )}
        {topics?.length === PAGE_SIZE ? (
          <Button
            secondary
            title="Próxima página"
            accessibilityLabel={`Próxima página, ${page + 1}`}
            onPress={() => setPage(page + 1)}
          />
        ) : (
          <View />
        )}
      </View>
      <Card>
        <Heading>Novo tópico</Heading>
        <Field
          label="Título"
          value={topicTitle}
          onChangeText={setTopicTitle}
          maxLength={160}
        />
        <ChoiceGroup<ContentFormat>
          label="Formato da mensagem"
          value={contentFormat}
          onChange={(value) => { if (!busy) setContentFormat(value); }}
          options={[
            { value: "plain", label: "Texto puro" },
            { value: "markdown", label: "Markdown" },
          ]}
        />
        <Field
          label="Mensagem"
          value={body}
          onChangeText={setBody}
          maxLength={4000}
          multiline
          textAlignVertical="top"
        />
        <Text style={styles.muted}>Publicar exige conexão com a internet.</Text>
        <Button
          icon="plus"
          title="Publicar tópico"
          disabled={busy || !topicTitle.trim() || !body.trim()}
          onPress={() => void create()}
        />
      </Card>
    </ScreenLayout>
  );
}
