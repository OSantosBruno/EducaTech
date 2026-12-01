import React, { useState } from "react";
import { Text } from "react-native";
import { register } from "../api";
import { useApp } from "../app-context";
import { Button, Field, ScreenLayout, Title } from "../components/ui";
import { useStyles } from "../components/theme";
import type { ScreenProps } from "../navigation";

export function RegisterScreen({ navigation }: ScreenProps<"Register">) {
  const { busy, run, setMessage, setSession } = useApp();
  const styles = useStyles();
  const [name, setName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  return (
    <ScreenLayout eyebrow="Aprender transforma">
      <Title>Vamos começar?</Title>
      <Text style={styles.muted}>
        Sua jornada de aprendizagem em qualquer lugar.
      </Text>
      <Field
        label="Nome completo"
        value={name}
        onChangeText={setName}
        maxLength={120}
        autoComplete="name"
      />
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
        autoComplete="new-password"
      />
      <Text style={styles.muted}>
        Use de 15 a 128 caracteres. Uma frase fácil de lembrar funciona bem; não
        é preciso misturar símbolos. Você entra assim que criar a conta;
        confirme o e-mail pelo link que enviaremos para poder emitir
        certificados. Com e-mail institucional (@educatech.edu.br), a conta é
        criada com perfil de professor, precisa da confirmação e da aprovação
        da coordenação, que também atribui as disciplinas.
      </Text>
      <Button
        disabled={busy}
        title="Criar conta"
        onPress={() =>
          run(async () => {
            const result = await register(name.trim(), email.trim(), password);
            setPassword("");
            if ("accessToken" in result) {
              // Aluno novo entra direto, pelo mesmo caminho do login; o e-mail é exigido só no certificado.
              setMessage(
                "Conta criada. Confirme seu e-mail para poder emitir certificados.",
              );
              setSession(result);
              return;
            }
            // Pendente (e-mail já cadastrado ou conta institucional): resposta genérica, sem sessão.
            setMessage(result.message);
            navigation.popTo("Login", { email: email.trim() });
          })
        }
      />
      <Button
        secondary
        title="Já tenho conta"
        onPress={() => {
          setMessage("");
          navigation.popTo("Login");
        }}
      />
    </ScreenLayout>
  );
}
