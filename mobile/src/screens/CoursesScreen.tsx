import React, { useEffect, useState } from "react";
import { Text, View } from "react-native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { cached, enrollCourse } from "../storage";
import {
  Button,
  Card,
  CourseBadge,
  EmptyState,
  Heading,
  ProgressBar,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";
import type { Course } from "../types";

const PAGE_SIZE = 50;

export function CoursesScreen({ navigation }: ScreenProps<"Courses">) {
  const {
    uid,
    student,
    busy,
    run,
    enrollments,
    refreshOverview,
    setMessage,
    setOffline,
  } = useSignedIn();
  const styles = useStyles();
  const [page, setPage] = useState(1);
  const [courses, setCourses] = useState<Course[] | null>(null);

  useEffect(() => {
    let active = true;
    setCourses(null);
    cached(uid, `courses-${page}`, () => api<Course[]>(`/courses?page=${page}`))
      .then((result) => {
        if (!active) return;
        setCourses(result.data);
        setOffline(result.offline);
      })
      .catch((error: unknown) => {
        if (!active) return;
        setCourses([]);
        setMessage(errorMessage(error));
      });
    return () => {
      active = false;
    };
  }, [uid, page, setMessage, setOffline]);

  return (
    <ScreenLayout>
      <Title>Disciplinas</Title>
      <Text style={styles.muted}>
        Explore as disciplinas e acompanhe seu progresso em cada uma.
      </Text>
      {courses === null ? (
        <Skeleton label="Carregando disciplinas" />
      ) : courses.length === 0 ? (
        <EmptyState icon="book-open" message="Nenhuma disciplina disponível." />
      ) : (
        courses.map((course) => {
          const enrollment = enrollments.find(
            (item) => item.courseId === course.id,
          );
          return (
            <Card key={course.id}>
              <View style={styles.row}>
                <CourseBadge
                  color={course.color}
                  icon={course.icon}
                  size={48}
                />
                <View style={styles.grow}>
                  <Heading>{course.title}</Heading>
                  <Text style={styles.muted}>
                    {course.lessonCount}{" "}
                    {course.lessonCount === 1 ? "aula" : "aulas"}
                    {course.published ? "" : " · Rascunho"}
                  </Text>
                </View>
              </View>
              {course.description ? (
                <Text style={styles.body}>{course.description}</Text>
              ) : null}
              {enrollment && (
                <View style={styles.stack}>
                  <ProgressBar
                    value={enrollment.progress}
                    label={`Progresso em ${course.title}`}
                  />
                  <Text style={styles.muted}>
                    {enrollment.progress}% · {enrollment.completedLessons} de{" "}
                    {enrollment.totalLessons} atividades
                  </Text>
                </View>
              )}
              <Button
                secondary
                disabled={busy}
                title="Acessar disciplina"
                accessibilityLabel={`Acessar disciplina ${course.title}`}
                onPress={() =>
                  run(async () => {
                    // Matrícula automática do aluno ao abrir a disciplina (exige conexão).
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
                  })
                }
              />
            </Card>
          );
        })
      )}
      <View style={styles.between}>
        {page > 1 ? (
          <Button
            secondary
            icon="chevron-left"
            title="Anterior"
            accessibilityLabel="Página anterior"
            onPress={() => setPage(page - 1)}
          />
        ) : (
          <View />
        )}
        <Text style={styles.muted}>Página {page}</Text>
        {courses?.length === PAGE_SIZE ? (
          <Button
            secondary
            title="Próxima"
            accessibilityLabel="Próxima página"
            onPress={() => setPage(page + 1)}
          />
        ) : (
          <View />
        )}
      </View>
    </ScreenLayout>
  );
}
