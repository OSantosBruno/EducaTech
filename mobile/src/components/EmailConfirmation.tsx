import React, { useCallback } from "react";
import { Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { refreshCurrentUser, resendConfirmation } from "../api";
import { useSignedIn } from "../app-context";
import { Button, Card, Heading } from "./ui";
import { useStyles } from "./theme";

// Aluno sem e-mail confirmado usa a plataforma normalmente; a confirmação só é exigida
// para emitir certificados. No foco, relê `GET /auth/me` para o aviso sumir após confirmar.
export function EmailConfirmationCard({ message }: { message: string }) {
  const { session, uid, student, busy, run, setSession, setMessage } =
    useSignedIn();
  const styles = useStyles();
  const pending = student && session.user.emailConfirmed === false;
  // Sessões guardadas antes desta versão não têm o campo: também consulta o servidor.
  const unknown = student && session.user.emailConfirmed === undefined;
  const check = pending || unknown;

  useFocusEffect(
    useCallback(() => {
      if (!check) return;
      let active = true;
      refreshCurrentUser()
        .then((updated) => {
          if (active && updated.user.id === uid) setSession(updated);
        })
        // Sem conexão, mantém o estado guardado na sessão; o aviso continua visível.
        .catch(() => undefined);
      return () => {
        active = false;
      };
    }, [check, uid, setSession]),
  );

  if (!pending) return null;
  return (
    <Card>
      <Heading>Confirmação de e-mail</Heading>
      <Text style={styles.body}>{message}</Text>
      <Text style={styles.muted}>
        Enviamos o link para {session.user.email}.
      </Text>
      <Button
        secondary
        icon="rotate-ccw"
        title="Reenviar link de confirmação"
        accessibilityHint={`Envia um novo link para ${session.user.email}`}
        disabled={busy}
        onPress={() =>
          run(async () => {
            await resendConfirmation(session.user.email);
            setMessage(
              "Se for preciso, enviaremos um novo link de confirmação para o seu e-mail.",
            );
          })
        }
      />
    </Card>
  );
}
