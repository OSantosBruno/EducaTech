import * as Crypto from "expo-crypto";
import { Directory, File, Paths } from "expo-file-system";
import * as Sharing from "expo-sharing";
import { apiBytes, ApiError, getSession } from "./api";

function requireUser(uid: string) {
  if (getSession()?.user.id !== uid)
    throw new ApiError("A conta foi alterada. Abra a atividade novamente.", 409);
}

// Somente o compartilhamento usa o PDF temporário; não há cache ou fila de arquivos.
export async function shareLessonAttachment(uid: string, attachmentId: string) {
  requireUser(uid);
  const available = await Sharing.isAvailableAsync();
  requireUser(uid);
  if (!available)
    throw new Error(
      "O compartilhamento de arquivos não está disponível neste dispositivo. Baixe o PDF pela versão Web.",
    );

  const bytes = await apiBytes(`/attachments/${attachmentId}/content`);
  requireUser(uid);
  const directory = new Directory(
    Paths.cache,
    "educatech-attachments",
    uid,
    Crypto.randomUUID(),
  );
  const file = new File(directory, `${attachmentId}.pdf`);
  try {
    directory.create({ intermediates: true });
    file.create();
    await file.write(bytes);
    requireUser(uid);
    await Sharing.shareAsync(file.uri, {
      mimeType: "application/pdf",
      UTI: "com.adobe.pdf",
      dialogTitle: "Salvar ou compartilhar PDF",
    });
  } finally {
    // A remoção recursiva inclui arquivos parcialmente gravados, erros e cancelamento.
    if (directory.exists) directory.delete();
  }
}
