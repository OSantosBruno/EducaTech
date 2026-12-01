import { api, getSession } from "./api.js?v=1.5";
import { escape, field, button } from "./academic.js?v=1.5";

const uuid = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
let state = null;
const current = (scope) => state === scope && getSession()?.user.id === scope.uid && location.hash === "#dependentes" && scope.isCurrent();
const timestamp = (value) => escape(new Date(value).toLocaleString("pt-BR"));

export function leaveDependents() {
  state = null;
}

function editor(dependent) {
  const archived = dependent?.archived;
  if (archived) return `<div class="form" aria-labelledby="dependent-editor-title"><h2 id="dependent-editor-title">Consultar dependente arquivado</h2>${field("Nome do dependente", "name", "text", dependent.name, 'readonly autocomplete="off"')}${field("Vínculo/parentesco (opcional)", "relationship", "text", dependent.relationship || "", 'readonly autocomplete="off"')}<p class="muted">Cadastrado em ${timestamp(dependent.createdAt)} · Atualizado em ${timestamp(dependent.updatedAt)}</p><p class="notice">Cadastro arquivado: somente consulta. Não é possível editar nem reativar.</p><div class="actions">${button("Voltar ao cadastro", "dependent-new", "", true)}</div></div>`;
  return `<form id="dependent-form" class="form" data-id="${escape(dependent?.id || "")}" aria-labelledby="dependent-editor-title"><h2 id="dependent-editor-title">${dependent ? "Editar dependente" : "Cadastrar dependente"}</h2>${field("Nome do dependente", "name", "text", dependent?.name || "", 'required maxlength="120" autocomplete="off"')}${field("Vínculo/parentesco (opcional)", "relationship", "text", dependent?.relationship || "", 'maxlength="80" autocomplete="off"')}<p class="notice error" role="alert" data-form-error hidden></p><div class="actions"><button class="btn" type="submit">${dependent ? "Salvar dependente" : "Cadastrar dependente"}</button>${dependent ? button("Voltar ao cadastro", "dependent-new", "", true) : ""}</div></form>`;
}

function busy(scope, value) {
  scope.busy = value;
  if (!current(scope)) return;
  const container = document.querySelector("[data-dependents]");
  container?.setAttribute("aria-busy", String(value));
  container?.querySelectorAll("button, input").forEach((control) => { control.disabled = value; });
}

export async function dependentsPage(isCurrent) {
  const uid = getSession()?.user.id;
  if (!uid) throw new Error("Entre na sua conta para consultar seus dependentes.");
  const page = state?.uid === uid ? state.page : 1;
  const scope = { uid, page, rows: [], busy: false, isCurrent };
  state = scope;
  const rows = await api(`/me/dependents?page=${page}`);
  if (!current(scope)) return "";
  scope.rows = rows;
  return `<header class="page-head"><div><h1>Meus dependentes</h1><p class="muted">Cadastro privado da sua conta. Não cria conta, matrícula nem acesso acadêmico para dependentes.</p></div><div class="actions"><a class="btn secondary" href="#perfil">Voltar ao perfil</a></div></header><div class="stack" data-dependents aria-busy="false"><section class="card" id="dependent-editor">${editor()}</section><section class="card table-wrap"><table><caption>Dependentes cadastrados por você, incluindo arquivados</caption><thead><tr><th>Nome do dependente</th><th>Vínculo/parentesco</th><th>Situação</th><th>Última atualização</th><th>Ações</th></tr></thead><tbody>${rows.map((d) => `<tr><td>${escape(d.name)}</td><td>${escape(d.relationship) || "Não informado"}</td><td><span class="badge">${d.archived ? "Arquivado" : "Ativo"}</span></td><td>${timestamp(d.updatedAt)}</td><td><div class="actions">${button(`${d.archived ? "Consultar" : "Editar"}<span class="sr-only"> — ${escape(d.name)}</span>`, "dependent-edit", d.id, true)}${d.archived ? "" : button(`Arquivar dependente<span class="sr-only"> — ${escape(d.name)}</span>`, "dependent-archive", d.id, true)}</div></td></tr>`).join("") || `<tr><td colspan="5">${page === 1 ? "Você ainda não cadastrou dependentes." : "Não há dependentes nesta página. Volte à página anterior."}</td></tr>`}</tbody></table><nav class="pager" aria-label="Paginação de dependentes">${page > 1 ? button("Anterior", "dependent-prev", "", true) : ""}<span>Página ${page}</span>${rows.length === 50 && page < 10000 ? button("Próxima", "dependent-next", "", true) : ""}</nav></section></div>`;
}

export async function dependentAction(target, { render, confirmAction, toast }) {
  const scope = state;
  if (!scope || !current(scope) || scope.busy) return;
  const { action, id } = target.dataset;
  if (action === "dependent-retry") {
    await render();
    return;
  }
  if (action === "dependent-prev" || action === "dependent-next") {
    scope.page = Math.max(1, Math.min(10000, scope.page + (action === "dependent-next" ? 1 : -1)));
    await render();
    return;
  }
  if (action === "dependent-new" || action === "dependent-edit") {
    const dependent = action === "dependent-edit" ? scope.rows.find((d) => d.id === id) : null;
    if (action === "dependent-edit" && (!uuid.test(id || "") || !dependent)) throw new Error("Cadastro não encontrado. Atualize a página.");
    const container = document.querySelector("#dependent-editor");
    container.innerHTML = editor(dependent);
    container.querySelector("input").focus();
    return;
  }
  if (action !== "dependent-archive") return;
  const dependent = scope.rows.find((d) => d.id === id);
  if (!uuid.test(id || "") || !dependent || dependent.archived) throw new Error("Cadastro indisponível para arquivamento.");
  busy(scope, true);
  try {
    if (!await confirmAction("Arquivar dependente?", "O cadastro será preservado para consulta, mas não poderá ser editado ou reativado. Este cadastro não possui acesso acadêmico.", "Arquivar dependente")) return;
    if (!current(scope)) return;
    await api(`/me/dependents/${id}`, { method: "DELETE" });
    if (!current(scope)) return;
    await render();
    if (getSession()?.user.id !== scope.uid || location.hash !== "#dependentes") return;
    toast("Dependente arquivado. Cadastro preservado para consulta.");
  } catch (error) {
    if (current(scope)) throw error;
  } finally {
    busy(scope, false);
  }
}

export async function submitDependent(form, values, { render, toast }) {
  const scope = state;
  if (!scope || !current(scope) || scope.busy || !form.isConnected) return;
  const id = form.dataset.id;
  if (id && (!uuid.test(id) || !scope.rows.some((d) => d.id === id && !d.archived))) throw new Error("Cadastro indisponível para edição. Atualize a página.");
  const name = String(values.name || "").trim().replace(/\s+/g, " ");
  const relationship = String(values.relationship || "").trim().replace(/\s+/g, " ") || null;
  if (!name || name.length > 120) throw new Error("Informe o nome do dependente com até 120 caracteres.");
  if (relationship && relationship.length > 80) throw new Error("Informe o vínculo/parentesco com até 80 caracteres.");
  busy(scope, true);
  try {
    await api(id ? `/me/dependents/${id}` : "/me/dependents", { method: id ? "PUT" : "POST", body: { name, relationship } });
    if (!current(scope)) return;
    await render();
    if (getSession()?.user.id !== scope.uid || location.hash !== "#dependentes") return;
    toast(id ? "Dependente atualizado." : "Dependente cadastrado. Nenhum acesso acadêmico foi criado.");
  } catch (error) {
    if (current(scope)) throw error;
  } finally {
    busy(scope, false);
  }
}
