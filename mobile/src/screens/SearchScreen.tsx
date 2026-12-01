import React, { useEffect, useRef, useState } from "react";
import { Text } from "react-native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import {
  Card,
  CourseBadge,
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
import type { SearchResults } from "../types";
import { enrollCourse } from "../storage";

const MIN_LENGTH = 2;
const MAX_LENGTH = 80;
const DEBOUNCE_MS = 300;

// Busca global nos títulos de disciplinas, atividades e tópicos que a pessoa pode ver.
// Exige conexão: o servidor aplica as regras de visibilidade.
export function SearchScreen({ navigation }: ScreenProps<"Search">) {
  const { uid, student, enrollments, busy, run, refreshOverview, setMessage } =
    useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [query, setQuery] = useState("");
  const [results, setResults] = useState<SearchResults | null>(null);
  const [loading, setLoading] = useState(false);
  const latest = useRef(0);
  const term = query.trim();

  // Espera 300 ms sem digitação antes de buscar; respostas fora de ordem são descartadas.
  useEffect(() => {
    const request = ++latest.current;
    if (term.length < MIN_LENGTH) {
      setResults(null);
      setLoading(false);
      return;
    }
    setLoading(true);
    const timer = setTimeout(() => {
      api<SearchResults>(`/search?q=${encodeURIComponent(term)}`)
        .then((data) => {
          if (request === latest.current) setResults(data);
        })
        .catch((error: unknown) => {
          if (request !== latest.current) return;
          setResults(null);
          setMessage(errorMessage(error));
        })
        .finally(() => {
          if (request === latest.current) setLoading(false);
        });
    }, DEBOUNCE_MS);
    return () => clearTimeout(timer);
  }, [term, setMessage]);

  const total = results
    ? results.courses.length + results.lessons.length + results.topics.length
    : 0;

  return (
    <ScreenLayout eyebrow="Buscar">
      <Title>Buscar</Title>
      <Field
        label="O que você procura?"
        value={query}
        onChangeText={setQuery}
        placeholder="Disciplinas, atividades ou tópicos"
        maxLength={MAX_LENGTH}
        autoFocus
        autoCapitalize="none"
        autoCorrect={false}
        returnKeyType="search"
      />
      {term.length < MIN_LENGTH ? (
        <Text style={styles.muted}>
          Digite ao menos {MIN_LENGTH} letras. A busca procura nos títulos e
          precisa de conexão.
        </Text>
      ) : loading ? (
        <Skeleton count={2} label="Buscando" />
      ) : results ? (
        <>
          <Text accessibilityLiveRegion="polite" style={styles.muted}>
            {total === 1 ? "1 resultado" : `${total} resultados`}
          </Text>
          {total === 0 && (
            <EmptyState
              icon="search"
              message={`Nenhum resultado para “${term}”.`}
            />
          )}
          {results.courses.length > 0 && (
            <Card>
              <Heading>Disciplinas</Heading>
              {results.courses.map((course) => (
                <RowLink
                  key={course.id}
                  title={course.title}
                  leading={
                    <CourseBadge color={course.color} icon={course.icon} />
                  }
                  accessibilityLabel={`Abrir disciplina ${course.title}`}
                  onPress={() => {
                    if (busy) return;
                    void run(async () => {
                      // Mesma regra da lista de disciplinas: o aluno é matriculado ao abrir (exige conexão).
                      if (
                        student &&
                        !enrollments.some((item) => item.courseId === course.id)
                      ) {
                        const result = await enrollCourse(uid, course.id);
                        if (getSession()?.user.id !== uid) return;
                        if (result.cacheError)
                          throw new Error(
                            "A matrícula foi confirmada no servidor, mas não foi possível atualizar os dados deste aparelho. Recarregue a disciplina.",
                          );
                        await refreshOverview();
                      }
                      if (getSession()?.user.id !== uid) return;
                      navigation.navigate("Course", {
                        courseId: course.id,
                        title: course.title,
                        color: course.color,
                        icon: course.icon,
                      });
                    });
                  }}
                />
              ))}
            </Card>
          )}
          {results.lessons.length > 0 && (
            <Card>
              <Heading>Atividades</Heading>
              {results.lessons.map((lesson) => (
                <RowLink
                  key={lesson.id}
                  title={lesson.title}
                  subtitle={lesson.courseTitle}
                  leading={
                    <Icon name="file-text" size={22} color={palette.violet} />
                  }
                  accessibilityLabel={`Abrir atividade ${lesson.title}, de ${lesson.courseTitle}`}
                  onPress={() =>
                    navigation.navigate("Lesson", {
                      lessonId: lesson.id,
                      courseId: lesson.courseId,
                      courseTitle: lesson.courseTitle,
                    })
                  }
                />
              ))}
            </Card>
          )}
          {results.topics.length > 0 && (
            <Card>
              <Heading>Tópicos</Heading>
              {results.topics.map((topic) => (
                <RowLink
                  key={topic.id}
                  title={topic.title}
                  subtitle={topic.courseTitle}
                  leading={
                    <Icon
                      name="messages-square"
                      size={22}
                      color={palette.violet}
                    />
                  }
                  accessibilityLabel={`Abrir tópico ${topic.title}, de ${topic.courseTitle}`}
                  onPress={() =>
                    navigation.navigate("ForumTopic", { topicId: topic.id })
                  }
                />
              ))}
            </Card>
          )}
        </>
      ) : null}
    </ScreenLayout>
  );
}
