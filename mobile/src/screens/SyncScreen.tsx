import React, { useCallback } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import { Button, Card, Heading, ScreenLayout, Title } from "../components/ui";
import { useStyles, useTheme } from "../components/theme";

export function SyncScreen() {
  const { busy, run, queue, refusals, refreshQueue, synchronize } =
    useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  useFocusEffect(
    useCallback(() => {
      void refreshQueue();
    }, [refreshQueue]),
  );
  // Operações sem kind são conclusões gravadas por versões anteriores do app.
  const undos = queue.filter((item) => item.kind === "undo").length;
  const completions = queue.length - undos;
  return (
    <ScreenLayout>
      <Title>Sincronização</Title>
      <Card>
        <Text style={styles.stat}>{queue.length}</Text>
        <Text style={styles.body}>
          operações aguardando confirmação do servidor: {completions}{" "}
          {completions === 1 ? "conclusão" : "conclusões"} e {undos}{" "}
          {undos === 1 ? "pedido" : "pedidos"} para desfazer conclusão.
        </Text>
        <Text style={styles.muted}>
          As operações são enviadas na ordem em que foram feitas. Reenvios são
          seguros: a API reconhece cada operação. Se o servidor recusar um
          pedido para desfazer (por exemplo, certificado emitido), ele sai da
          fila e o motivo aparece aqui. Mantenha o aplicativo aberto para
          sincronizar. Avaliações e matrículas exigem conexão.
        </Text>
        <Button
          disabled={busy}
          icon="rotate-ccw"
          title="Sincronizar agora"
          onPress={() => run(synchronize)}
        />
      </Card>
      {refusals.length > 0 && (
        <Card>
          <Heading>Pedidos para desfazer recusados</Heading>
          {refusals.map((reason, index) => (
            <View key={index} style={styles.row}>
              <Icon name="triangle-alert" size={18} color={palette.warning} />
              <Text style={[styles.body, styles.grow]}>{reason}</Text>
            </View>
          ))}
        </Card>
      )}
    </ScreenLayout>
  );
}
