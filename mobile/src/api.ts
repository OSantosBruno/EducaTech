import * as SecureStore from "expo-secure-store";
import type { RegistrationResult, Session, User } from "./types";

const SESSION_KEY = "educatech.session.v1";
const baseUrl = process.env.EXPO_PUBLIC_API_URL?.replace(/\/$/, "");
if (!baseUrl || (!baseUrl.startsWith("https://") && !__DEV__))
  throw new Error(
    "Configure EXPO_PUBLIC_API_URL. Builds de produção exigem HTTPS.",
  );
let session: Session | null = null;
let refreshing: Promise<Session> | null = null;
let onExpired: (() => void) | null = null;
export const getSession = () => session;
export const assetUrl = (path: string) => new URL(path, baseUrl).toString();
export const onSessionExpired = (callback: () => void) => {
  onExpired = callback;
};
// `code` identifica casos que a interface trata de forma especial (ex.: "email_not_confirmed").
export class ApiError extends Error {
  constructor(
    message: string,
    public status: number,
    public code?: string,
  ) {
    super(message);
  }
}
async function fetchResponse(
  path: string,
  method: string,
  body?: unknown,
  token?: string,
): Promise<Response> {
  const response = await fetch(`${baseUrl}${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      "X-EducaTech-Client": "native",
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(15000),
  });
  if (!response.ok) {
    const data = (await response.json().catch(() => null)) as {
      title?: unknown;
      code?: unknown;
    } | null;
    throw new ApiError(
      typeof data?.title === "string"
        ? data.title
        : "Não foi possível concluir a solicitação.",
      response.status,
      typeof data?.code === "string" ? data.code : undefined,
    );
  }
  return response;
}
async function fetchJson<T>(
  path: string,
  method: string,
  body?: unknown,
  token?: string,
): Promise<T> {
  const response = await fetchResponse(path, method, body, token);
  if (response.status === 204) return undefined as T;
  return (await response.json().catch(() => ({}))) as T;
}
async function persist(value: Session, expectedUser?: string) {
  // Uma única chave reduz inconsistência entre o refresh token e os dados da sessão.
  if (expectedUser !== undefined) requireSessionUser(expectedUser);
  await SecureStore.setItemAsync(SESSION_KEY, JSON.stringify(value), {
    keychainAccessible: SecureStore.WHEN_UNLOCKED_THIS_DEVICE_ONLY,
  });
  if (expectedUser !== undefined && expectedUser !== session?.user.id) {
    // Uma renovação antiga não pode restaurar a conta anterior após a troca/saída.
    if (session)
      await SecureStore.setItemAsync(SESSION_KEY, JSON.stringify(session), {
        keychainAccessible: SecureStore.WHEN_UNLOCKED_THIS_DEVICE_ONLY,
      });
    else await SecureStore.deleteItemAsync(SESSION_KEY);
    requireSessionUser(expectedUser);
  }
  session = value;
  return value;
}
export async function login(email: string, password: string) {
  return persist(
    await fetchJson<Session>("/auth/login", "POST", { email, password }),
  );
}
// Aluno novo entra direto (200 com sessão, guardada como no login); e-mail já cadastrado
// e contas institucionais recebem 202 genérico, sem sessão.
export async function register(
  name: string,
  email: string,
  password: string,
): Promise<RegistrationResult> {
  const result = await fetchJson<RegistrationResult>("/auth/register", "POST", {
    name,
    email,
    password,
  });
  return "accessToken" in result ? persist(result) : result;
}
// Respostas genéricas (202): o servidor não revela se o e-mail tem conta.
export async function resendConfirmation(email: string) {
  await fetchJson<unknown>("/auth/confirm-email/resend", "POST", { email });
}
export async function requestPasswordReset(email: string) {
  await fetchJson<unknown>("/auth/password-reset", "POST", { email });
}
export async function refresh(): Promise<Session> {
  if (!refreshing)
    refreshing = (async () => {
      if (!session) throw new ApiError("Entre novamente.", 401);
      const expectedUser = session.user.id;
      const refreshToken = session.refreshToken;
      try {
        return await persist(
          await fetchJson<Session>("/auth/refresh", "POST", {
            refreshToken,
          }),
          expectedUser,
        );
      } catch (error) {
        requireSessionUser(expectedUser);
        if (error instanceof ApiError && error.status === 401) {
          session = null;
          await SecureStore.deleteItemAsync(SESSION_KEY);
          onExpired?.();
        }
        throw error;
      }
    })().finally(() => {
      refreshing = null;
    });
  return refreshing;
}
export async function restoreSession() {
  const saved = await SecureStore.getItemAsync(SESSION_KEY);
  if (!saved) return null;
  try {
    session = JSON.parse(saved) as Session;
  } catch {
    await SecureStore.deleteItemAsync(SESSION_KEY);
    return null;
  }
  try {
    return await refresh();
  } catch (error) {
    if (error instanceof ApiError && error.status === 401) return null;
    return session; // Sem rede: permite leitura do cache, sem autorizar operações no servidor.
  }
}
function requireSessionUser(expectedUser: string | undefined) {
  if (expectedUser !== session?.user.id)
    throw new ApiError("A conta foi alterada durante a solicitação.", 409);
}
async function authenticated<T>(
  request: (token?: string) => Promise<T>,
  retry: boolean,
): Promise<T> {
  const expectedUser = session?.user.id;
  try {
    const result = await request(session?.accessToken);
    requireSessionUser(expectedUser);
    return result;
  } catch (error) {
    requireSessionUser(expectedUser);
    if (error instanceof ApiError && error.status === 401 && retry && session) {
      await refresh();
      requireSessionUser(expectedUser);
      const result = await request(session?.accessToken);
      requireSessionUser(expectedUser);
      return result;
    }
    throw error;
  }
}
export async function api<T>(
  path: string,
  method = "GET",
  body?: unknown,
  retry = true,
): Promise<T> {
  return authenticated(
    (token) => fetchJson<T>(path, method, body, token),
    retry,
  );
}
export async function apiBytes(path: string): Promise<ArrayBuffer> {
  return authenticated(async (token) => {
    const response = await fetchResponse(path, "GET", undefined, token);
    return response.arrayBuffer();
  }, true);
}
// Relê o usuário atual (ex.: `emailConfirmed`) e atualiza a sessão já guardada no aparelho.
export async function refreshCurrentUser(): Promise<Session> {
  const user = await api<User>("/auth/me");
  // Só aplica sobre a sessão vigente da mesma conta (pode ter sido renovada ou trocada).
  const current = session;
  if (!current || current.user.id !== user.id)
    throw new ApiError("Entre novamente.", 401);
  return persist({ ...current, user }, user.id);
}
// Exclusão da própria conta (LGPD): anonimização imediata no servidor, confirmada pela senha.
// No sucesso, a sessão guardada no aparelho é apagada (o servidor já revogou todas).
export async function deleteAccount(password: string) {
  await api<void>("/auth/delete-account", "POST", { password });
  session = null;
  await SecureStore.deleteItemAsync(SESSION_KEY);
}
export async function logout() {
  try {
    await fetchJson("/auth/logout", "POST", {
      refreshToken: session?.refreshToken,
    });
  } finally {
    session = null;
    await SecureStore.deleteItemAsync(SESSION_KEY);
  }
}
