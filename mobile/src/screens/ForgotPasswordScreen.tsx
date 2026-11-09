import React, { useState } from "react";
import { Text } from "react-native";
import { requestPasswordReset } from "../api";
import { useApp } from "../app-context";
import { Button, Field, ScreenLayout, Title } from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";

// O link de nova senha chega por e-mail e abre na Web; o app só faz o pedido.
export function ForgotPasswordScreen({
  navigation,
  route,
}: ScreenProps<"ForgotPassword">) {
  const { busy, run, setMessage } = useApp();
  const styles = useStyles();
  const [email, setEmail] = useState(route.params?.email ?? "");
  return (
    <ScreenLayout eyebrow="Recuperar acesso">
      <Title>Esqueceu sua senha?</Title>
      <Text style={styles.body}>
        Informe o e-mail da sua conta. Enviaremos um link para criar uma nova
        senha no navegador. Ao trocar a senha, você precisará entrar de novo em
        todos os aparelhos.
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
      <Button
        disabled={busy || !email.trim()}
        title="Enviar link de nova senha"
        onPress={() =>
          run(async () => {
            await requestPasswordReset(email.trim());
            // Mensagem genérica: não revela se o e-mail tem conta.
            setMessage(
              "Se houver uma conta com esse e-mail, enviaremos um link para criar uma nova senha. O link abre no navegador e vale por 30 minutos.",
            );
            navigation.popTo("Login", { email: email.trim() });
          })
        }
      />
    </ScreenLayout>
  );
}
