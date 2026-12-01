import { api, apiBlob, getSession } from "./api.js?v=1.5";
import { escape, button, field } from "./academic.js?v=1.5";

const MAX_BYTES = 10 * 1024 * 1024;
/** @type {{ uid: string, lessonId: string, page: number, request: number,
 * element: HTMLElement | null, data: import("./api.js?v=1.5").AttachmentListDto | null,
 * loading: boolean, error: string, busy: boolean } | null} */
let scope = null;

export function resetAttachments() {
  scope = null;
}

export function attachmentsSection(lessonId) {
  scope = {
    uid: getSession().user.id,
    lessonId,
    page: 1,
    request: 0,
    element: null,
    data: null,
    loading: true,
    error: "",
    busy: false,
  };
  return `<section id="lesson-attachments" class="card" data-lesson="${escape(lessonId)}" aria-labelledby="attachments-title"><h2 id="attachments-title">Materiais da atividade</h2><p role="status">Carregando materiais…</p></section>`;
}

function current(snapshot) {
  return scope === snapshot && getSession()?.user.id === snapshot.uid &&
    location.hash.toLowerCase() === `#atividade/${snapshot.lessonId.toLowerCase()}` && snapshot.element?.isConnected;
}
const manages = (snapshot) => snapshot.data?.canManage && getSession()?.user.role !== "Student";
const itemButton = (label, action, item) => button(
  `${label}<span class="sr-only">: ${escape(item.fileName)}</span>`, action, item.id, true,
);
const size = (bytes) => `${escape((bytes / 1024).toLocaleString("pt-BR", { maximumFractionDigits: 1 }))} KiB`;

function draw(snapshot) {
  if (!current(snapshot)) return;
  let content;
  if (snapshot.loading) {
    content = '<p role="status">Carregando materiais…</p>';
  } else if (snapshot.error) {
    content = `<p class="notice error" role="alert">${escape(snapshot.error)}</p>${button("Tentar novamente", "attachment-retry", "", true)}`;
  } else {
    const items = snapshot.data.items;
    content = `<p class="muted">Baixe os PDFs para consultar no seu dispositivo. Os arquivos não são abertos nesta página.</p><div class="table-wrap"><table><caption>Materiais PDF</caption><thead><tr><th>Arquivo</th><th>Tamanho</th><th>Enviado em</th><th>Situação</th><th>Ações</th></tr></thead><tbody>${items.map((item) => `<tr><th scope="row">${escape(item.fileName)}</th><td>${size(item.byteLength)}</td><td>${escape(new Date(item.createdAt).toLocaleString("pt-BR"))}</td><td>${item.archived ? "Arquivado" : "Ativo"}</td><td><div class="actions">${itemButton("Baixar PDF", "attachment-download", item)}${manages(snapshot) && !item.archived ? itemButton("Arquivar anexo", "attachment-archive", item) : ""}</div></td></tr>`).join("") || '<tr><td colspan="5">Nenhum material nesta página.</td></tr>'}</tbody></table></div><nav class="pager" aria-label="Paginação de materiais da atividade">${snapshot.page > 1 ? button("Anterior", "attachment-prev", "", true) : ""}<span>Página ${snapshot.page}</span>${items.length === 50 && snapshot.page < 10000 ? button("Próxima", "attachment-next", "", true) : ""}</nav>${manages(snapshot) ? `<form id="attachment-form" class="form content-block" data-lesson="${escape(snapshot.lessonId)}"><h3>Anexar material</h3>${field("Arquivo PDF", "file", "file", "", 'required accept="application/pdf,.pdf" aria-describedby="attachment-help"')}<p id="attachment-help" class="muted">PDF até 10 MiB. Arquivar um anexo mantém o arquivo e seu histórico para a equipe autorizada.</p><p class="notice error" role="alert" data-form-error tabindex="-1" hidden></p><button class="btn" type="submit">Anexar PDF</button></form>` : ""}`;
  }
  snapshot.element.innerHTML = `<h2 id="attachments-title">Materiais da atividade</h2>${content}`;
  snapshot.element.setAttribute("aria-busy", String(snapshot.loading || snapshot.busy));
}

async function load(snapshot) {
  if (!current(snapshot)) return;
  const request = ++snapshot.request;
  snapshot.loading = true;
  snapshot.error = "";
  snapshot.data = null;
  draw(snapshot);
  try {
    const data = await api(`/lessons/${snapshot.lessonId}/attachments?page=${snapshot.page}`);
    if (!current(snapshot) || request !== snapshot.request) return;
    snapshot.data = data;
  } catch (error) {
    if (!current(snapshot) || request !== snapshot.request) return;
    snapshot.error = error.message;
  } finally {
    if (current(snapshot) && request === snapshot.request) {
      snapshot.loading = false;
      draw(snapshot);
    }
  }
}

export function mountAttachments() {
  const snapshot = scope;
  const element = document.querySelector("#lesson-attachments");
  if (!snapshot || !element || element.dataset.lesson !== snapshot.lessonId) return;
  snapshot.element = element;
  void load(snapshot);
}

function busy(snapshot, value) {
  snapshot.busy = value;
  if (!current(snapshot)) return;
  snapshot.element.setAttribute("aria-busy", String(value || snapshot.loading));
  for (const control of snapshot.element.querySelectorAll("button, input")) control.disabled = value;
}

export async function attachmentAction(target, { confirmAction, toast, saveFile }) {
  const snapshot = scope;
  if (!snapshot || !current(snapshot) || !snapshot.element.contains(target) || snapshot.busy || snapshot.loading) return;
  const { action, id } = target.dataset;
  if (action === "attachment-retry" || action === "attachment-prev" || action === "attachment-next") {
    if (action === "attachment-prev" && snapshot.page > 1) snapshot.page--;
    if (action === "attachment-next" && snapshot.data?.items.length === 50 && snapshot.page < 10000) snapshot.page++;
    await load(snapshot);
    return;
  }
  const item = snapshot.data?.items.find((row) => row.id === id);
  if (!item) return;
  busy(snapshot, true);
  try {
    if (action === "attachment-download") {
      const blob = await apiBlob(`/attachments/${item.id}/content`);
      if (current(snapshot)) saveFile(blob, "application/octet-stream", item.fileName);
    } else if (action === "attachment-archive") {
      if (!manages(snapshot) || item.archived) return;
      if (!await confirmAction("Confirmação", `Arquivar o anexo “${item.fileName}”? Ele deixará de aparecer para os alunos. O arquivo e seu histórico serão preservados para a equipe autorizada.`, "Arquivar anexo")) return;
      if (!current(snapshot)) return;
      await api(`/attachments/${item.id}`, { method: "DELETE" });
      if (!current(snapshot)) return;
      toast("Anexo arquivado. Arquivo e histórico preservados.");
      await load(snapshot);
    }
  } catch (error) {
    if (current(snapshot)) throw error;
  } finally {
    busy(snapshot, false);
  }
}

export async function submitAttachment(form, data, { toast }) {
  const snapshot = scope;
  if (!snapshot || !current(snapshot) || !snapshot.element.contains(form) || form.dataset.lesson !== snapshot.lessonId || snapshot.busy || snapshot.loading) return;
  if (!manages(snapshot)) throw new Error("Seu perfil não pode anexar materiais nesta atividade.");
  busy(snapshot, true);
  try {
    const file = data.get("file");
    if (!(file instanceof File) || !file.size) throw new Error("Selecione um arquivo PDF.");
    if (file.size > MAX_BYTES) throw new Error("O PDF deve ter até 10 MiB.");
    const signature = new Uint8Array(await file.slice(0, 5).arrayBuffer());
    if (!current(snapshot)) return;
    if (signature.length !== 5 || signature.some((byte, index) => byte !== [37, 80, 68, 70, 45][index]))
      throw new Error("Selecione um PDF válido. O arquivo deve começar com a assinatura de PDF.");
    await api(`/lessons/${snapshot.lessonId}/attachments`, { method: "POST", body: data });
    if (!current(snapshot)) return;
    snapshot.page = 1;
    toast("PDF anexado à atividade.");
    await load(snapshot);
  } catch (error) {
    if (current(snapshot)) throw error;
  } finally {
    busy(snapshot, false);
  }
}
