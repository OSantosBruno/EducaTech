import React, { useMemo } from "react";
import {
  ActivityIndicator,
  StatusBar,
  View,
  useColorScheme,
} from "react-native";
import {
  DarkTheme,
  DefaultTheme,
  NavigationContainer,
  type Theme as NavigationTheme,
} from "@react-navigation/native";
import { createNativeStackNavigator } from "@react-navigation/native-stack";
import { SafeAreaProvider, SafeAreaView } from "react-native-safe-area-context";
import { useFonts } from "expo-font";
import { AppProvider, useApp } from "./src/app-context";
import { HeaderActions } from "./src/components/ui";
import { ThemeProvider, useStyles, useTheme } from "./src/components/theme";
import { colors, darkColors, fonts } from "./src/components/tokens";
import type { RootStackParamList } from "./src/navigation";
import { AssessmentScreen } from "./src/screens/AssessmentScreen";
import { CalendarScreen } from "./src/screens/CalendarScreen";
import { CertificatesScreen } from "./src/screens/CertificatesScreen";
import { CohortScreen } from "./src/screens/CohortScreen";
import { CohortsScreen } from "./src/screens/CohortsScreen";
import { DiaryScreen } from "./src/screens/DiaryScreen";
import { DependentsScreen } from "./src/screens/DependentsScreen";
import { MeetingScreen } from "./src/screens/MeetingScreen";
import { CourseScreen } from "./src/screens/CourseScreen";
import { CoursesScreen } from "./src/screens/CoursesScreen";
import { ForgotPasswordScreen } from "./src/screens/ForgotPasswordScreen";
import { ForumScreen } from "./src/screens/ForumScreen";
import { ForumTopicScreen } from "./src/screens/ForumTopicScreen";
import { HomeScreen } from "./src/screens/HomeScreen";
import { LessonScreen } from "./src/screens/LessonScreen";
import { LoginScreen } from "./src/screens/LoginScreen";
import { NoticesScreen } from "./src/screens/NoticesScreen";
import { NotificationsScreen } from "./src/screens/NotificationsScreen";
import { PerformanceScreen } from "./src/screens/PerformanceScreen";
import { ProfileScreen } from "./src/screens/ProfileScreen";
import { RegisterScreen } from "./src/screens/RegisterScreen";
import { SearchScreen } from "./src/screens/SearchScreen";
import { SyncScreen } from "./src/screens/SyncScreen";

const Stack = createNativeStackNavigator<RootStackParamList>();

// Pilha única: sem sessão, só as telas de conta; com sessão, as telas de estudo.
// O botão voltar do Android e o gesto de voltar retornam à tela anterior da pilha.
function Navigator() {
  const { loading, session, refreshUnread } = useApp();
  const { palette, reduceMotion, ready, size } = useTheme();
  const styles = useStyles();
  if (loading || !ready)
    return (
      <SafeAreaView style={[styles.root, styles.center]}>
        <ActivityIndicator
          size="large"
          color={palette.violet}
          accessibilityLabel="Carregando sessão"
        />
      </SafeAreaView>
    );
  return (
    <Stack.Navigator
      screenOptions={{
        headerStyle: { backgroundColor: palette.surface },
        headerTintColor: palette.violet,
        headerTitleStyle: {
          color: palette.ink,
          fontFamily: fonts.displaySemiBold,
          fontSize: size(17),
        },
        headerShadowVisible: false,
        headerBackButtonDisplayMode: "minimal",
        contentStyle: { backgroundColor: palette.paper },
        animation: reduceMotion ? "none" : "default",
        // Canto direito: busca, notificações e atalho do perfil (a saída da conta fica no perfil).
        headerRight: session ? () => <HeaderActions /> : undefined,
      }}
      // O total de não lidas do sino é atualizado sempre que uma tela ganha o foco.
      screenListeners={
        session
          ? {
              focus: () => {
                void refreshUnread();
              },
            }
          : undefined
      }
    >
      {session ? (
        <>
          <Stack.Screen
            name="Home"
            component={HomeScreen}
            options={{ title: "EducaTech" }}
          />
          <Stack.Screen
            name="Courses"
            component={CoursesScreen}
            options={{ title: "Disciplinas" }}
          />
          <Stack.Screen
            name="Course"
            component={CourseScreen}
            options={({ route }) => ({ title: route.params.title })}
          />
          {/* Modo foco: só o título e o voltar no cabeçalho, sem busca, sino ou perfil. */}
          <Stack.Screen
            name="Lesson"
            component={LessonScreen}
            options={{ title: "Atividade", headerRight: undefined }}
          />
          <Stack.Screen
            name="Assessment"
            component={AssessmentScreen}
            options={({ route }) => ({ title: route.params.title })}
          />
          <Stack.Screen
            name="Profile"
            component={ProfileScreen}
            options={{ title: "Meu aprendizado" }}
          />
          <Stack.Screen
            name="Dependents"
            component={DependentsScreen}
            options={{ title: "Meus dependentes" }}
          />
          <Stack.Screen
            name="Sync"
            component={SyncScreen}
            options={{ title: "Sincronização" }}
          />
          <Stack.Screen
            name="Calendar"
            component={CalendarScreen}
            options={{ title: "Calendário" }}
          />
          <Stack.Screen
            name="Notices"
            component={NoticesScreen}
            options={{ title: "Avisos" }}
          />
          <Stack.Screen
            name="Certificates"
            component={CertificatesScreen}
            options={{ title: "Certificados" }}
          />
          <Stack.Screen
            name="Performance"
            component={PerformanceScreen}
            options={{ title: "Desempenho" }}
          />
          <Stack.Screen
            name="Forum"
            component={ForumScreen}
            options={{ title: "Fórum" }}
          />
          <Stack.Screen
            name="ForumTopic"
            component={ForumTopicScreen}
            options={{ title: "Tópico" }}
          />
          <Stack.Screen
            name="Cohorts"
            component={CohortsScreen}
            options={{ title: "Turmas" }}
          />
          <Stack.Screen
            name="Cohort"
            component={CohortScreen}
            options={{ title: "Turma" }}
          />
          <Stack.Screen
            name="Diary"
            component={DiaryScreen}
            options={{ title: "Diário da turma" }}
          />
          <Stack.Screen
            name="Meeting"
            component={MeetingScreen}
            options={{ title: "Aula" }}
          />
          <Stack.Screen
            name="Search"
            component={SearchScreen}
            options={{ title: "Buscar" }}
          />
          <Stack.Screen
            name="Notifications"
            component={NotificationsScreen}
            options={{ title: "Notificações" }}
          />
        </>
      ) : (
        <>
          <Stack.Screen
            name="Login"
            component={LoginScreen}
            options={{ title: "Entrar" }}
          />
          <Stack.Screen
            name="Register"
            component={RegisterScreen}
            options={{ title: "Criar conta" }}
          />
          <Stack.Screen
            name="ForgotPassword"
            component={ForgotPasswordScreen}
            options={{ title: "Recuperar acesso" }}
          />
        </>
      )}
    </Stack.Navigator>
  );
}

// Cores da navegação (fundo entre telas, cabeçalho) seguindo o tema ativo.
function ThemedNavigation() {
  const { palette, dark } = useTheme();
  const theme = useMemo<NavigationTheme>(() => {
    const base = dark ? DarkTheme : DefaultTheme;
    return {
      ...base,
      dark,
      colors: {
        ...base.colors,
        primary: palette.violet,
        background: palette.paper,
        card: palette.surface,
        text: palette.ink,
        border: palette.line,
        notification: palette.danger,
      },
    };
  }, [palette, dark]);
  return (
    <>
      <StatusBar barStyle={dark ? "light-content" : "dark-content"} />
      <NavigationContainer theme={theme}>
        <Navigator />
      </NavigationContainer>
    </>
  );
}

export default function App() {
  // Fontes da marca (Sora nos títulos, DM Sans no corpo) carregadas do pacote, sem internet.
  const [fontsLoaded, fontError] = useFonts({
    [fonts.displaySemiBold]: require("./assets/fonts/Sora-SemiBold.ttf"),
    [fonts.displayBold]: require("./assets/fonts/Sora-Bold.ttf"),
    [fonts.body]: require("./assets/fonts/DMSans-Regular.ttf"),
    [fonts.bodyMedium]: require("./assets/fonts/DMSans-Medium.ttf"),
    [fonts.bodyBold]: require("./assets/fonts/DMSans-Bold.ttf"),
  });
  // Antes das preferências serem lidas, a tela de carregamento segue o tema do sistema.
  const splash = useColorScheme() === "dark" ? darkColors : colors;
  // Se uma fonte falhar, o app segue com a fonte do sistema em vez de ficar preso no carregamento.
  if (!fontsLoaded && !fontError)
    return (
      <View
        style={{
          flex: 1,
          alignItems: "center",
          justifyContent: "center",
          backgroundColor: splash.paper,
        }}
      >
        <ActivityIndicator
          size="large"
          color={splash.violet}
          accessibilityLabel="Carregando"
        />
      </View>
    );
  return (
    <SafeAreaProvider>
      <ThemeProvider>
        <AppProvider>
          <ThemedNavigation />
        </AppProvider>
      </ThemeProvider>
    </SafeAreaProvider>
  );
}
