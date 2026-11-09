import React, { useCallback, useState } from "react";
import { Alert, Share, Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, deleteAccount } from "../api";
import { useSignedIn } from "../app-context";
import { clearUserData } from "../storage";
import {
  Button,
  Card,
  ChoiceGroup,
  Field,
  Heading,
  ProgressBar,
  ScreenLayout,
  Title,
  Toggle,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { Prefs } from "../prefs";

// Meu aprendizado (perfil): progresso, histórico, aparência, dados (LGPD) e saída da conta.
export function ProfileScreen() {
  const {
    session,
    uid,
    enrollments,
    attempts,
    refreshOverview,
    busy,
    run,
    setSession,
    setMessage,
    signOut,
  } = useSignedIn();
  const styles = useStyles();
  const { prefs, setPrefs } = useTheme();
  const [password, setPassword] = useState("");
  useFocusEffect(
    useCallback(() => {
      void refreshOverview();
    }, [refreshOverview]),
  );
  // A mudança aparece na hora; se o aparelho não gravar, ela vale só até fechar o app.
  const change = (value: Partial<Prefs>) => {
    setPrefs(value).catch(() =>
      setMessage(
        "Não foi possível salvar a preferência neste aparelho. Ela vale até você fechar o aplicativo.",
      ),
    );
  };
  return (
    <ScreenLayout>
      <Title>Meu aprendizado</Title>
      <Text style={styles.body}>{session.user.name}</Text>
      <Button
        secondary
        icon="log-out"
        title="Sair da conta"
        onPress={signOut}
      />
      {enrollments.map((item) => (
        <Card key={item.id}>
          <Heading>{item.courseTitle}</Heading>
          <Text style={styles.stat}>{item.progress}%</Text>
          <ProgressBar
            value={item.progress}
            label={`Progresso em ${item.courseTitle}`}
          />
          <Text style={styles.muted}>
            {item.completedLessons}/{item.totalLessons} aulas concluídas
          </Text>
        </Card>
      ))}
      <Heading>Histórico de avaliações</Heading>
      {attempts.length ? (
        attempts.map((item) => (
          <Card key={item.id}>
            <Heading>Nota: {item.score}/100</Heading>
            <Text style={styles.muted}>
              {new Date(item.submittedAt).toLocaleString("pt-BR")}
            </Text>
          </Card>
        ))
      ) : (
        <Text style={styles.body}>Nenhuma avaliação enviada.</Text>
      )}
      <Card>
        <Heading>Aparência e acessibilidade</Heading>
        <Text style={styles.muted}>
          As preferências ficam salvas só neste aparelho e valem para qualquer
          conta que entrar nele.
        </Text>
        <ChoiceGroup
          label="Tema"
          value={prefs.theme}
          onChange={(theme) => change({ theme })}
          options={[
            { value: "system", label: "Sistema", icon: "monitor" },
            { value: "light", label: "Claro", icon: "sun" },
            { value: "dark", label: "Escuro", icon: "moon" },
          ]}
        />
        <ChoiceGroup
          label="Tamanho do texto"
          value={prefs.textScale}
          onChange={(textScale) => change({ textScale })}
          options={[
            { value: 100, label: "100%" },
            { value: 112, label: "112%" },
            { value: 125, label: "125%" },
          ]}
        />
        <Toggle
          label="Alto contraste"
          description="Textos secundários e bordas mais fortes."
          value={prefs.highContrast}
          onChange={(highContrast) => change({ highContrast })}
        />
        <Toggle
          label="Reduzir movimento"
          description="Sem animações nas trocas de tela e no carregamento."
          value={prefs.reduceMotion}
          onChange={(reduceMotion) => change({ reduceMotion })}
        />
      </Card>
      <Card>
        <Heading>Cópia dos meus dados</Heading>
        <Text style={styles.body}>
          Pela LGPD, você pode receber uma cópia de tudo o que a EducaTech
          guarda sobre você: cadastro, matrículas, desempenho, tentativas,
          certificados e notificações. O arquivo é gerado na hora, em formato
          JSON, e você escolhe onde salvar ou com quem compartilhar.
        </Text>
        <Button
          secondary
          icon="download"
          title="Exportar meus dados"
          disabled={busy}
          onPress={() =>
            run(async () => {
              // Exige conexão; nada é guardado no aparelho além do que você escolher salvar.
              const data = await api<unknown>("/me/export");
              await Share.share({
                title: "Meus dados na EducaTech",
                message: JSON.stringify(data, null, 2),
              });
            })
          }
        />
      </Card>
      <Card>
        <Heading>Excluir minha conta</Heading>
        <Text style={styles.body}>
          A exclusão é imediata e não pode ser desfeita. Seu nome e e-mail são
          substituídos e CPF, telefone e endereço são apagados; você perde o
          acesso e o e-mail fica livre para um novo cadastro. Notas, tentativas
          e progresso continuam guardados sem identificação. Certificados já
          emitidos mantêm seu nome, porque comprovam a conclusão.
        </Text>
        <Field
          label="Confirme com sua senha"
          value={password}
          onChangeText={setPassword}
          secureTextEntry
          maxLength={128}
          autoComplete="current-password"
        />
        <Button
          secondary
          icon="user-x"
          title="Excluir minha conta"
          disabled={busy || !password}
          onPress={() =>
            Alert.alert(
              "Excluir sua conta definitivamente?",
              "Você perde o acesso agora. Esta ação não pode ser desfeita.",
              [
                { text: "Cancelar", style: "cancel" },
                {
                  text: "Excluir minha conta",
                  style: "destructive",
                  onPress: () => {
                    void run(async () => {
                      await deleteAccount(password);
                      setPassword("");
                      // Remove também a fila e o cache desta conta no aparelho.
                      await clearUserData(uid);
                      setSession(null);
                      setMessage(
                        "Sua conta foi excluída. Os dados pessoais foram removidos da EducaTech.",
                      );
                    });
                  },
                },
              ],
            )
          }
        />
      </Card>
    </ScreenLayout>
  );
}
