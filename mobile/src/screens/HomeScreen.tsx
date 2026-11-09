import React, { useCallback, useState } from "react";
import { StyleSheet, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api } from "../api";
import { useSignedIn } from "../app-context";
import { cached } from "../storage";
import { Icon, type IconName } from "../components/icon";
import {
  Button,
  Card,
  CourseBadge,
  Heading,
  ProgressBar,
  RowLink,
  ScreenLayout,
  Title,
} from "../components/ui";
import {
  useStyles,
  useTheme,
  useThemedStyles,
  type Theme,
} from "../components/theme";
import { fonts, radius, space, text } from "../components/tokens";
import type { ScreenProps } from "../navigation";
import type { Course } from "../types";

const homeStyles = ({ palette: p, size }: Theme) =>
  StyleSheet.create({
    focusCard: {
      padding: space[6],
      gap: space[3],
      borderRadius: radius.card,
      backgroundColor: p.violet,
    },
    kicker: { flexDirection: "row", alignItems: "center", gap: space[2] },
    kickerText: {
      fontFamily: fonts.bodyMedium,
      fontSize: size(text.sm),
      color: p.onViolet,
    },
    focusTitle: {
      fontFamily: fonts.displayBold,
      fontSize: size(text.xl),
      lineHeight: size(32),
      color: p.onViolet,
    },
    focusMeta: {
      fontFamily: fonts.body,
      fontSize: size(text.sm),
      color: p.onViolet,
    },
    stats: { flexDirection: "row", gap: space[3] },
  });

const shortcuts: {
  icon: IconName;
  title: string;
  route: "Calendar" | "Notices" | "Certificates" | "Performance" | "Profile";
}[] = [
  { icon: "calendar-days", title: "Calendário", route: "Calendar" },
  { icon: "megaphone", title: "Avisos", route: "Notices" },
  { icon: "award", title: "Certificados", route: "Certificates" },
  { icon: "chart-column", title: "Desempenho", route: "Performance" },
  { icon: "user", title: "Meu aprendizado", route: "Profile" },
];

export function HomeScreen({ navigation }: ScreenProps<"Home">) {
  const { uid, session, enrollments, attempts, queue, refreshOverview } =
    useSignedIn();
  const styles = useStyles();
  const local = useThemedStyles(homeStyles);
  const { palette } = useTheme();
  const [courses, setCourses] = useState<Course[]>([]);

  // Volta para o início com números atualizados (matrículas, avaliações e fila).
  // A lista de disciplinas (mesma cópia da tela Disciplinas) só fornece a cor e o ícone das capas.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      void refreshOverview();
      cached(uid, "courses-1", () => api<Course[]>("/courses?page=1"))
        .then((result) => {
          if (active) setCourses(result.data);
        })
        // Sem capas, as linhas usam a cor e o ícone padrão; o resto da tela não depende disso.
        .catch(() => {
          if (active) setCourses([]);
        });
      return () => {
        active = false;
      };
    }, [uid, refreshOverview]),
  );

  const hour = new Date().getHours();
  const greeting =
    hour < 12 ? "Bom dia" : hour < 18 ? "Boa tarde" : "Boa noite";
  // Mesmo critério da Web: a primeira disciplina ainda não concluída.
  const active = enrollments.find((e) => e.progress < 100) ?? enrollments[0];
  const courseOf = (id: string) => courses.find((c) => c.id === id);
  const openCourse = (courseId: string, title: string) => {
    const course = courseOf(courseId);
    navigation.navigate("Course", {
      courseId,
      title,
      color: course?.color,
      icon: course?.icon,
    });
  };
  return (
    <ScreenLayout>
      <Title>
        {greeting}, {session.user.name.split(" ")[0]}!
      </Title>
      <Text style={styles.muted}>
        Um novo conhecimento pode transformar seu dia.
      </Text>

      {/* Lei do gradiente de meta: quem já começou vê primeiro o que falta. */}
      <View style={local.focusCard}>
        <View style={local.kicker}>
          <Icon
            name={active ? "play" : "graduation-cap"}
            size={18}
            color={palette.onViolet}
          />
          <Text style={local.kickerText}>
            {active ? "Continue de onde parou" : "Sugestão para você"}
          </Text>
        </View>
        {active ? (
          <>
            <Text accessibilityRole="header" style={local.focusTitle}>
              {active.courseTitle}
            </Text>
            <ProgressBar
              inverse
              value={active.progress}
              label={`Progresso em ${active.courseTitle}`}
            />
            <Text style={local.focusMeta}>
              {active.progress}% · {active.completedLessons} de{" "}
              {active.totalLessons} atividades
            </Text>
            <Button
              inverse
              title="Continuar estudando"
              accessibilityLabel={`Continuar estudando ${active.courseTitle}`}
              onPress={() => openCourse(active.courseId, active.courseTitle)}
            />
          </>
        ) : (
          <>
            <Text accessibilityRole="header" style={local.focusTitle}>
              Que tal começar uma nova disciplina?
            </Text>
            <Text style={local.focusMeta}>
              Matricule-se e acompanhe cada atividade concluída.
            </Text>
            <Button
              inverse
              title="Explorar disciplinas"
              onPress={() => navigation.navigate("Courses")}
            />
          </>
        )}
      </View>

      {enrollments.length > 0 && (
        <Card>
          <Heading>Suas disciplinas</Heading>
          {enrollments.map((item) => {
            const course = courseOf(item.courseId);
            return (
              <RowLink
                key={item.id}
                title={item.courseTitle}
                subtitle={`${item.progress}% · ${item.completedLessons} de ${item.totalLessons} atividades`}
                leading={
                  <CourseBadge color={course?.color} icon={course?.icon} />
                }
                accessibilityLabel={`Abrir disciplina ${item.courseTitle}, ${item.progress}% concluído`}
                onPress={() => openCourse(item.courseId, item.courseTitle)}
              />
            );
          })}
        </Card>
      )}
      <Button
        secondary
        icon="book-open"
        title="Explorar disciplinas"
        onPress={() => navigation.navigate("Courses")}
      />

      <Card>
        <Heading>Seu aprendizado</Heading>
        <View style={local.stats}>
          <View style={styles.grow}>
            <Text style={styles.stat}>{enrollments.length}</Text>
            <Text style={styles.muted}>
              {enrollments.length === 1 ? "disciplina" : "disciplinas"}
            </Text>
          </View>
          <View style={styles.grow}>
            <Text style={styles.stat}>{attempts.length}</Text>
            <Text style={styles.muted}>avaliações realizadas</Text>
          </View>
        </View>
      </Card>

      <Card>
        <Heading>Atalhos</Heading>
        {shortcuts.map((item) => (
          <RowLink
            key={item.route}
            title={item.title}
            leading={<Icon name={item.icon} size={22} color={palette.violet} />}
            onPress={() => navigation.navigate(item.route)}
          />
        ))}
        <RowLink
          title="Sincronizar dados"
          subtitle={`${queue.length} ${queue.length === 1 ? "pendente" : "pendentes"}`}
          accessibilityLabel={`Sincronizar dados · ${queue.length} pendentes`}
          leading={<Icon name="rotate-ccw" size={22} color={palette.violet} />}
          onPress={() => navigation.navigate("Sync")}
        />
      </Card>

      <Card>
        <Heading>Educação que inclui</Heading>
        <Text style={styles.body}>
          Valorizamos pessoas negras, indígenas e de todas as origens. Conteúdo
          discriminatório não é aceito. Relate barreiras de acesso à coordenação
          da sua turma.
        </Text>
      </Card>
    </ScreenLayout>
  );
}
