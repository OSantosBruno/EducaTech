import React, {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
} from "react";
import { Alert, AppState } from "react-native";
import {
  api,
  ApiError,
  getSession,
  logout,
  onSessionExpired,
  restoreSession,
} from "./api";
import { cached, clearUserData, pending, sync } from "./storage";
import type {
  Attempt,
  Enrollment,
  NotificationPage,
  Operation,
  Session,
} from "./types";

// Estado compartilhado entre as telas da pilha: sessão, aviso, fila offline, resumo do aluno
// e o total de notificações não lidas (sino do cabeçalho).
interface AppContextValue {
  loading: boolean;
  session: Session | null;
  setSession: (value: Session | null) => void;
  busy: boolean;
  run: (action: () => Promise<void>) => Promise<void>;
  message: string;
  setMessage: (value: string) => void;
  offline: boolean;
  setOffline: (value: boolean) => void;
  queue: Operation[];
  refreshQueue: () => Promise<void>;
  enrollments: Enrollment[];
  attempts: Attempt[];
  refreshOverview: () => Promise<void>;
  synchronize: () => Promise<void>;
  refusals: string[];
  signOut: () => void;
  // null = total desconhecido (sem conexão e sem cópia salva): o sino aparece sem número.
  unread: number | null;
  setUnread: (value: number | null) => void;
  refreshUnread: () => Promise<void>;
}

const AppContext = createContext<AppContextValue | null>(null);

// Mensagem para o usuário: a do servidor (title) ou um texto em português para falhas de rede.
export function errorMessage(error: unknown) {
  if (error instanceof ApiError) return error.message;
  if (
    error instanceof TypeError ||
    (error instanceof Error &&
      (error.name === "AbortError" || error.name === "TimeoutError"))
  )
    return "Sem conexão com o servidor. Verifique a internet e tente novamente.";
  return error instanceof Error ? error.message : "Não foi possível concluir.";
}

export function AppProvider({ children }: { children: React.ReactNode }) {
  const [loading, setLoading] = useState(true);
  const [session, setSession] = useState<Session | null>(null);
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState("");
  const [offline, setOffline] = useState(false);
  const [queue, setQueue] = useState<Operation[]>([]);
  const [enrollments, setEnrollments] = useState<Enrollment[]>([]);
  const [attempts, setAttempts] = useState<Attempt[]>([]);
  const [refusals, setRefusals] = useState<string[]>([]);
  const [unread, setUnread] = useState<number | null>(null);
  const uid = session?.user.id;
  const student = session?.user.role === "Student";

  const run = useCallback(async (action: () => Promise<void>) => {
    setBusy(true);
    setMessage("");
    try {
      await action();
    } catch (error) {
      setMessage(errorMessage(error));
    } finally {
      setBusy(false);
    }
  }, []);

  const refreshQueue = useCallback(async () => {
    if (!uid) return;
    const latest = await pending(uid);
    if (getSession()?.user.id === uid) setQueue(latest);
  }, [uid]);

  const refreshOverview = useCallback(async () => {
    if (!uid) return;
    try {
      const [es, ats, latest] = await Promise.all([
        cached(uid, "enrollments", () => api<Enrollment[]>("/me/enrollments")),
        cached(uid, "attempts", () => api<Attempt[]>("/me/attempts")),
        pending(uid),
      ]);
      if (getSession()?.user.id !== uid) return;
      setEnrollments(es.data);
      setAttempts(ats.data);
      setQueue(latest);
      setOffline(es.offline || ats.offline);
    } catch (error) {
      setMessage(errorMessage(error));
    }
  }, [uid]);

  // Total de não lidas para o sino. A cópia salva é a mesma da tela de notificações (primeira página).
  const refreshUnread = useCallback(async () => {
    if (!uid) return;
    try {
      const result = await cached(uid, "notifications-1", () =>
        api<NotificationPage>("/me/notifications?page=1"),
      );
      if (getSession()?.user.id === uid) setUnread(result.data.unread);
    } catch {
      // Falha só do indicador: o sino continua acessível, sem afirmar um número.
      if (getSession()?.user.id === uid) setUnread(null);
    }
  }, [uid]);

  const synchronize = useCallback(async () => {
    if (!uid || !student) return;
    const outcome = await sync(uid);
    if (getSession()?.user.id !== uid) return;
    setQueue(await pending(uid));
    if (!outcome) return;
    setEnrollments(outcome.result.enrollments);
    setOffline(false);
    // Desfazer recusado já saiu da fila: o aluno precisa saber o motivo.
    const refused = outcome.refusedUndos.map(
      (item) => item.error ?? "O servidor não permitiu desfazer a conclusão.",
    );
    const refusedIds = new Set(
      outcome.refusedUndos.map((item) => item.operationId),
    );
    const kept = outcome.result.results.filter(
      (item) => !item.success && !refusedIds.has(item.operationId),
    );
    if (refused.length) setRefusals(refused);
    setMessage(
      refused.length
        ? `Não foi possível desfazer a conclusão: ${refused.join(" ")}`
        : kept.length
          ? `Pendências preservadas: ${kept[0].error ?? "o servidor não aceitou a operação."}`
          : "Dados sincronizados com sucesso.",
    );
  }, [uid, student]);

  useEffect(() => {
    onSessionExpired(() => {
      setSession(null);
      setMessage("Sessão expirada. Entre novamente.");
    });
    restoreSession()
      .then(setSession)
      .catch(() => setMessage("Não foi possível recuperar a sessão."))
      .finally(() => setLoading(false));
  }, []);

  useEffect(() => {
    // Troca de conta: nada da conta anterior permanece na memória.
    setEnrollments([]);
    setAttempts([]);
    setQueue([]);
    setRefusals([]);
    setOffline(false);
    setUnread(null);
    if (uid) void refreshOverview();
  }, [uid, refreshOverview]);

  useEffect(() => {
    if (!uid || !student) return;
    // Sincronização em primeiro plano e retorno ao aplicativo. Falhas mantêm a fila intacta.
    const attempt = () => {
      synchronize().catch(() => {
        setOffline(true);
      });
    };
    const interval = setInterval(attempt, 30000);
    const listener = AppState.addEventListener("change", (state) => {
      if (state === "active") attempt();
    });
    attempt();
    return () => {
      clearInterval(interval);
      listener.remove();
    };
  }, [uid, student, synchronize]);

  const signOut = useCallback(() => {
    void (async () => {
      // Lê a fila gravada, não o estado da tela, para não apagar operações recém-criadas.
      const count = uid ? (await pending(uid)).length : 0;
      const leave = () => {
        void run(async () => {
          // A sessão local é removida mesmo sem rede.
          const remote = await logout().then(
            () => true,
            () => false,
          );
          if (uid) await clearUserData(uid);
          setSession(null);
          if (!remote)
            setMessage(
              "Você saiu deste aparelho. Sem conexão, a sessão no servidor se encerra quando expirar.",
            );
        });
      };
      // Com pendências, sair continua possível (aparelho compartilhado), mas o aluno decide descartá-las.
      Alert.alert(
        "Sair da conta?",
        count
          ? `Existem ${count} operações pendentes (conclusões ou desfazimentos). Sincronize antes de sair para preservá-las, ou saia e descarte essas operações.`
          : "Os dados locais desta conta serão removidos.",
        [
          { text: "Cancelar", style: "cancel" },
          count
            ? { text: "Sair e descartar", style: "destructive", onPress: leave }
            : { text: "Sair", onPress: leave },
        ],
      );
    })();
  }, [uid, run]);

  const value = useMemo<AppContextValue>(
    () => ({
      loading,
      session,
      setSession,
      busy,
      run,
      message,
      setMessage,
      offline,
      setOffline,
      queue,
      refreshQueue,
      enrollments,
      attempts,
      refreshOverview,
      synchronize,
      refusals,
      signOut,
      unread,
      setUnread,
      refreshUnread,
    }),
    [
      loading,
      session,
      busy,
      run,
      message,
      offline,
      queue,
      refreshQueue,
      enrollments,
      attempts,
      refreshOverview,
      synchronize,
      refusals,
      signOut,
      unread,
      refreshUnread,
    ],
  );
  return <AppContext.Provider value={value}>{children}</AppContext.Provider>;
}

export function useApp() {
  const context = useContext(AppContext);
  if (!context) throw new Error("useApp precisa estar dentro de AppProvider.");
  return context;
}

// Telas autenticadas: a pilha só as monta com sessão ativa. A última sessão fica guardada
// para a tela que está saindo durante a animação de saída da conta não quebrar.
export function useSignedIn() {
  const context = useApp();
  const last = useRef(context.session);
  if (context.session) last.current = context.session;
  const session = last.current;
  if (!session) throw new Error("Tela exige sessão ativa.");
  return {
    ...context,
    session,
    uid: session.user.id,
    student: session.user.role === "Student",
  };
}
