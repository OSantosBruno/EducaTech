import React, { useCallback, useState } from "react";
import { Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { shareLessonAttachment } from "../attachment-files";
import { cached } from "../storage";
import type { AttachmentListDto } from "../types";
import { Button, Card, EmptyState, Heading, Skeleton } from "./ui";
import { useStyles } from "./theme";

const PAGE_SIZE = 50;
const MAX_PAGE = 10000;

interface AttachmentPage {
  scope: string;
  data?: AttachmentListDto;
  offline: boolean;
  error: string;
}

function formatSize(bytes: number) {
  return bytes >= 1048576
    ? `${(bytes / 1048576).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} MiB`
    : `${(bytes / 1024).toLocaleString("pt-BR", { maximumFractionDigits: 1 })} KiB`;
}

export function LessonAttachments({ lessonId }: { lessonId: string }) {
  const { uid, student, setOffline } = useSignedIn();
  const styles = useStyles();
  const [page, setPage] = useState(1);
  const [reload, setReload] = useState(0);
  const [result, setResult] = useState<AttachmentPage | null>(null);
  const [downloading, setDownloading] = useState<string | null>(null);
  const [downloadError, setDownloadError] = useState("");
  const scope = `${uid}.${lessonId}.${page}`;
  const current = result?.scope === scope ? result : null;
  const loading = !current;

  useFocusEffect(
    useCallback(() => {
      let active = true;
      setResult(null);
      setDownloadError("");
      cached(uid, `attachments.${lessonId}.${page}`, () =>
        api<AttachmentListDto>(`/lessons/${lessonId}/attachments?page=${page}`),
      )
        .then((response) => {
          if (!active || getSession()?.user.id !== uid) return;
          setResult({ scope, ...response, error: "" });
          setOffline(response.offline);
        })
        .catch((cause: unknown) => {
          if (!active || getSession()?.user.id !== uid) return;
          setResult({ scope, offline: false, error: errorMessage(cause) });
        });
      return () => {
        active = false;
      };
    }, [uid, lessonId, page, scope, reload, setOffline]),
  );

  async function download(id: string) {
    if (downloading) return;
    setDownloading(id);
    setDownloadError("");
    try {
      await shareLessonAttachment(uid, id);
    } catch (cause) {
      if (getSession()?.user.id === uid)
        setDownloadError(errorMessage(cause));
    } finally {
      if (getSession()?.user.id === uid) setDownloading(null);
    }
  }

  return (
    <Card>
      <Heading>Materiais da atividade</Heading>
      <Text style={styles.muted}>
        Baixar PDF exige conexão. Os arquivos não ficam salvos no aplicativo.
        {!student && " O envio e o arquivamento de materiais ficam na versão Web."}
      </Text>
      {current?.offline && (
        <Text style={styles.notice} accessibilityLiveRegion="polite">
          Sem conexão: exibindo a lista de materiais salva neste dispositivo.
          Somente os metadados estão disponíveis offline; os PDFs exigem conexão.
        </Text>
      )}
      {current?.error ? (
        <Text style={styles.notice} accessibilityRole="alert" accessibilityLiveRegion="polite">
          {current.error}
        </Text>
      ) : loading ? (
        <Skeleton count={1} label="Carregando materiais da atividade" />
      ) : current?.data?.items.length === 0 ? (
        <EmptyState
          icon="file-text"
          message={page > 1 ? "Nenhum material nesta página." : "Nenhum material anexado a esta atividade."}
        />
      ) : (
        current?.data?.items.map((item) => (
          <View key={item.id} style={styles.stack}>
            <Text selectable style={styles.strong}>{item.fileName}</Text>
            <Text style={styles.muted}>
              {formatSize(item.byteLength)} · {new Date(item.createdAt).toLocaleString("pt-BR")}
              {item.archived ? " · Arquivado" : " · Ativo"}
            </Text>
            <Button
              secondary
              icon="download"
              title={downloading === item.id ? "Baixando PDF…" : "Baixar PDF"}
              accessibilityLabel={`Baixar PDF ${item.fileName}`}
              accessibilityHint="Exige conexão e abre as opções para salvar ou compartilhar o arquivo."
              disabled={downloading !== null}
              onPress={() => void download(item.id)}
            />
          </View>
        ))
      )}
      {!!downloadError && (
        <Text style={styles.notice} accessibilityRole="alert" accessibilityLiveRegion="polite">
          {downloadError}
        </Text>
      )}
      {(current?.error || current?.offline) && (
        <Button
          secondary
          title="Tentar novamente"
          accessibilityLabel="Tentar carregar os materiais da atividade novamente"
          disabled={downloading !== null}
          onPress={() => setReload((value) => value + 1)}
        />
      )}
      <Text style={styles.muted} accessibilityLiveRegion="polite">Página {page}</Text>
      <View style={styles.between}>
        {page > 1 ? (
          <Button
            secondary
            icon="chevron-left"
            title="Página anterior"
            accessibilityLabel={`Página anterior de materiais, ${page - 1}`}
            disabled={loading || downloading !== null}
            onPress={() => setPage(page - 1)}
          />
        ) : <View />}
        {current?.data?.items.length === PAGE_SIZE && page < MAX_PAGE ? (
          <Button
            secondary
            icon="chevron-right"
            title="Próxima página"
            accessibilityLabel={`Próxima página de materiais, ${page + 1}`}
            disabled={downloading !== null}
            onPress={() => setPage(page + 1)}
          />
        ) : <View />}
      </View>
    </Card>
  );
}
