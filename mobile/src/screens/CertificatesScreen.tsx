import React, { useCallback, useState } from "react";
import { Share, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, assetUrl } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { Icon } from "../components/icon";
import { EmailConfirmationCard } from "../components/EmailConfirmation";
import {
  Button,
  Card,
  EmptyState,
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import { cached } from "../storage";
import type { Certificate } from "../types";
const formatDate = (iso: string) => new Date(iso).toLocaleString("pt-BR");
// A página pública de verificação é servida pelo mesmo host da API.
const verificationUrl = (id: string) =>
  `${assetUrl("/").replace(/\/$/, "")}/#certificado/${id}`;

// Certificados emitidos, com link público de verificação para compartilhar.
export function CertificatesScreen() {
  const { uid, setMessage, setOffline } = useSignedIn();
  const styles = useStyles();
  const { palette } = useTheme();
  const [items, setItems] = useState<Certificate[] | null>(null);

  // Sem rede, `cached` devolve a última cópia salva deste aluno e a faixa indica leitura offline.
  useFocusEffect(
    useCallback(() => {
      let active = true;
      setItems(null);
      cached(uid, "certificates", () => api<Certificate[]>("/me/certificates"))
        .then((result) => {
          if (!active) return;
          setItems(result.data);
          setOffline(result.offline);
        })
        .catch((error: unknown) => {
          if (!active) return;
          setItems([]);
          setMessage(errorMessage(error));
        });
      return () => {
        active = false;
      };
    }, [uid, setMessage, setOffline]),
  );
  return (
    <ScreenLayout>
      <Title>Certificados</Title>
      <EmailConfirmationCard message="Confirme seu e-mail para emitir certificados. Os cursos já concluídos geram o certificado assim que você confirmar." />
      {items === null ? (
        <Skeleton count={2} label="Carregando certificados" />
      ) : items.length === 0 ? (
        <EmptyState icon="award" message="Nenhum certificado emitido ainda." />
      ) : (
        items.map((item) => (
          <Card key={item.id}>
            <View style={styles.row}>
              <Icon name="award" size={28} color={palette.violet} />
              <View style={styles.grow}>
                <Heading>{item.courseTitle}</Heading>
              </View>
            </View>
            <Text style={styles.body}>
              Carga horária: {item.workloadHours} h
            </Text>
            <Text style={styles.muted}>
              Emitido em {formatDate(item.issuedAt)}
            </Text>
            <Button
              secondary
              title="Compartilhar comprovante"
              accessibilityLabel={`Compartilhar comprovante de ${item.courseTitle}`}
              onPress={() => {
                const url = verificationUrl(item.id);
                Share.share({
                  message: `Certificado EducaTech · ${item.courseTitle}: ${url}`,
                  url,
                }).catch((error: unknown) => setMessage(errorMessage(error)));
              }}
            />
          </Card>
        ))
      )}
    </ScreenLayout>
  );
}
