import { readdir, readFile, stat } from "node:fs/promises";
import { join } from "node:path";

// Lê na pasta de e-mails de teste (.eml gravados pela API) o token do link mais recente enviado para `email`.
// `kind` é o caminho do link: "confirmar" ou "nova-senha".
export async function waitForToken(directory, email, kind, options) {
  const match = await waitForMessage(
    directory,
    email,
    new RegExp(`#${kind}/([A-Za-z0-9_-]{20,})`),
    options,
  );
  if (!match) throw new Error(`O e-mail "${kind}" não chegou para o destinatário de teste.`);
  return match[1];
}

// Espera a mensagem mais recente para `email` cujo corpo casa com `pattern`; devolve o match (ou null no prazo).
export async function waitForMessage(
  directory,
  email,
  pattern,
  { after = 0, timeout = 20000 } = {},
) {
  const deadline = Date.now() + timeout;
  const recipient = recipientPattern(email);
  while (Date.now() < deadline) {
    const found = [];
    for (const name of await files(directory)) {
      const path = join(directory, name);
      const info = await stat(path);
      if (info.mtimeMs < after) continue;
      const text = await readFile(path, "utf8");
      if (!recipient.test(unfold(text))) continue;
      const match = decode(text).match(pattern);
      if (match) found.push({ time: info.mtimeMs, match });
    }
    if (found.length) return found.sort((a, b) => b.time - a.time)[0].match;
    await new Promise((done) => setTimeout(done, 200));
  }
  return null;
}

export async function countMessages(directory, email) {
  const recipient = recipientPattern(email);
  let count = 0;
  for (const name of await files(directory))
    if (recipient.test(unfold(await readFile(join(directory, name), "utf8")))) count++;
  return count;
}

async function files(directory) {
  try {
    return (await readdir(directory)).filter((name) => name.endsWith(".eml"));
  } catch (error) {
    if (error.code === "ENOENT") return [];
    throw error;
  }
}

// A API grava o corpo em base64 (UTF-8).
function decode(text) {
  const separator = text.search(/\r?\n\r?\n/);
  const headers = text.slice(0, separator);
  const body = text.slice(separator).trim();
  return /Content-Transfer-Encoding:\s*base64/i.test(headers)
    ? Buffer.from(body.replace(/\s+/g, ""), "base64").toString("utf8")
    : body;
}

function escape(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

// O .NET quebra cabeçalhos longos em várias linhas (folding); juntamos antes de procurar o destinatário.
function unfold(text) {
  return text.replace(/\r?\n[ \t]+/g, " ");
}

function recipientPattern(email) {
  return new RegExp(`^To:.*${escape(email.trim().toLowerCase())}`, "mi");
}
