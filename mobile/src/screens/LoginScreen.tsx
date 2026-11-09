import React, { useEffect, useState } from "react";
import { Image, Text, View } from "react-native";
import { ApiError, login, resendConfirmation } from "../api";
import { useApp } from "../app-context";
import { Button, Field, ScreenLayout, Title } from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { ScreenProps } from "../navigation";

export function LoginScreen({ navigation, route }: ScreenProps<"Login">) {
  const { busy, run, setMessage, setSession } = useApp();
  const styles = useStyles();
  const { dark } = useTheme();
  const [email, setEmail] = useState(route.params?.email ?? "");
  const [password, setPassword] = useState("");
  const [needsConfirmation, setNeedsConfirmation] = useState(false);
  const returnedEmail = route.params?.email;
  useEffect(() => {
    // Volta do cadastro ou da recuperação com o e-mail já preenchido.
    if (returnedEmail) setEmail(returnedEmail);
  }, [returnedEmail]);

  return (
    <ScreenLayout eyebrow="Aprender transforma">
      {/* Versão do tema escuro com o texto do nome claro; as duas são PNG transparentes. */}
      <Image
        source={
          dark
            ? require("../../assets/logo-vertical-dark.png")
            : require("../../assets/logo-vertical.png")
        }
        accessibilityLabel="EducaTech"
        accessibilityRole="image"
        resizeMode="contain"
        style={{ width: "100%", height: 150 }}
      />
      <Title>Bom ter você aqui.</Title>
      <Text style={styles.muted}>
        Sua jornada de aprendizagem em qualquer lugar.
      </Text>
      <Field
        label="E-mail"
        value={email}
        onChangeText={setEmail}
        keyboardType="email-address"
        autoCapitalize="none"
        autoComplete="email"
        maxLength={254}
      />
      <Field
        label="Senha"
        value={password}
        onChangeText={setPassword}
        secureTextEntry
        maxLength={128}
        autoComplete="current-password"
      />
      <Button
        disabled={busy}
        title="Entrar"
        onPress={() =>
          run(async () => {
            setNeedsConfirmation(false);
            try {
              const session = await login(email.trim(), password);
              setPassword("");
              setSession(session);
            } catch (error) {
              // O servidor só avisa que falta confirmar o e-mail depois de conferir a senha.
              if (
                error instanceof ApiError &&
                error.code === "email_not_confirmed"
              )
                setNeedsConfirmation(true);
              throw error;
            }
          })
        }
      />
      {needsConfirmation && (
        <Button
          secondary
          disabled={busy || !email.trim()}
          title="Reenviar link de confirmação"
          onPress={() =>
            run(async () => {
              await resendConfirmation(email.trim());
              setMessage(
                "Se houver uma conta aguardando confirmação com esse e-mail, enviaremos um novo link. Confira também a caixa de spam; um novo envio só é possível a cada minuto.",
              );
            })
          }
        />
      )}
      <Button
        secondary
        title="Esqueci minha senha"
        onPress={() => {
          setMessage("");
          navigation.navigate("ForgotPassword", { email: email.trim() });
        }}
      />
      <Button
        secondary
        title="Ainda não tenho conta"
        onPress={() => {
          setMessage("");
          navigation.navigate("Register");
        }}
      />
    </ScreenLayout>
  );
}
