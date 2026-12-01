import React, { useCallback, useEffect, useRef, useState } from "react";
import { Alert, Share, Text } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, deleteAccount, getSession, refresh } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import { clearUserData } from "../storage";
import { EmailConfirmationCard } from "../components/EmailConfirmation";
import {
  Button,
  Card,
  ChoiceGroup,
  Field,
  Heading,
  ProgressBar,
  ScreenLayout,
  Title,
  Toggle,
} from "../components/ui";
import { useStyles, useTheme } from "../components/theme";
import type { Prefs } from "../prefs";
import type { PersonalDataExport, PersonalDataProfile } from "../types";
import type { ScreenProps } from "../navigation";

type ProfileValues = {
  [Key in "name" | "cpf" | "phone" | "address" | "city" | "state" | "postalCode"]: string;
};

const states =
  "AC AL AP AM BA CE DF ES GO MA MT MS MG PA PB PR PE PI RJ RN RS RO RR SC SP SE TO".split(
    " ",
  );

// Mesmo payload da Web: só os sete campos editáveis; CPF e CEP seguem sem máscara.
const profilePayload = (values: ProfileValues) => ({
  name: values.name,
  cpf: values.cpf.replace(/\D/g, "") || null,
  phone: values.phone || null,
  address: values.address || null,
  city: values.city || null,
  state: values.state || null,
  postalCode: values.postalCode.replace(/\D/g, "") || null,
});

function PersonalDataForm({
  onSavingChange,
}: {
  onSavingChange: (saving: boolean) => void;
}) {
  const { uid, busy, setSession } = useSignedIn();
  const styles = useStyles();
  const [profile, setProfile] = useState<PersonalDataProfile | null>(null);
  const [values, setValues] = useState<ProfileValues | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState("");
  const [status, setStatus] = useState("");
  const [needsReload, setNeedsReload] = useState(false);
  const active = useRef(false);
  const latest = useRef(0);
  const inFlight = useRef(false);
  const isCurrent = useCallback(
    (request: number) =>
      active.current &&
      latest.current === request &&
      getSession()?.user.id === uid,
    [uid],
  );

  const readProfile = useCallback(
    async (request: number, synchronizeSession: boolean) => {
      const errors: string[] = [];
      try {
        const data = await api<PersonalDataProfile>("/me/profile");
        if (!isCurrent(request)) return;
        setProfile(data);
        setValues({
          name: data.name,
          cpf: data.cpf ?? "",
          phone: data.phone ?? "",
          address: data.address ?? "",
          city: data.city ?? "",
          state: data.state ?? "",
          postalCode: data.postalCode ?? "",
        });
      } catch (cause) {
        if (!isCurrent(request)) return;
        errors.push(`Não foi possível carregar seus dados. ${errorMessage(cause)}`);
      }
      if (!isCurrent(request)) return;
      if (synchronizeSession) {
        // O PUT já foi confirmado. Uma falha aqui não desfaz o que o servidor salvou.
        try {
          const updatedSession = await refresh();
          if (!isCurrent(request) || updatedSession.user.id !== uid) return;
          setSession(updatedSession);
        } catch (cause) {
          if (!isCurrent(request)) return;
          errors.push(
            `Não foi possível atualizar o nome na sessão deste aparelho. ${errorMessage(cause)}`,
          );
        }
      }
      if (!isCurrent(request)) return;
      setNeedsReload(synchronizeSession && errors.length > 0);
      setError(
        errors.length
          ? `${synchronizeSession ? "Os dados foram salvos no servidor. " : ""}${errors.join(" ")}`
          : "",
      );
      if (synchronizeSession && !errors.length)
        setStatus("Dados pessoais atualizados.");
    },
    [isCurrent, setSession, uid],
  );

  const load = useCallback(
    async (synchronizeSession = false) => {
      if (inFlight.current || !active.current || getSession()?.user.id !== uid)
        return;
      inFlight.current = true;
      const request = ++latest.current;
      if (synchronizeSession) onSavingChange(true);
      setLoading(true);
      setError("");
      setStatus("");
      try {
        await readProfile(request, synchronizeSession);
      } finally {
        if (isCurrent(request)) {
          inFlight.current = false;
          setLoading(false);
          if (synchronizeSession) onSavingChange(false);
        }
      }
    },
    [isCurrent, onSavingChange, readProfile, uid],
  );

  useEffect(() => {
    active.current = true;
    void load();
    return () => {
      active.current = false;
      latest.current++;
      inFlight.current = false;
      onSavingChange(false);
    };
  }, [load, onSavingChange]);

  const change = (field: keyof ProfileValues, value: string) => {
    setValues((current) => current && { ...current, [field]: value });
    setStatus("");
  };
  const save = async () => {
    if (
      !values ||
      inFlight.current ||
      needsReload ||
      !active.current ||
      getSession()?.user.id !== uid
    )
      return;
    setStatus("");
    if (!values.name.trim()) {
      setError("Informe seu nome completo.");
      return;
    }
    if (values.state && !states.includes(values.state)) {
      setError("Informe uma UF válida ou deixe o estado vazio.");
      return;
    }
    inFlight.current = true;
    const request = ++latest.current;
    setSaving(true);
    onSavingChange(true);
    setError("");
    try {
      await api<void>("/me/profile", "PUT", profilePayload(values));
      if (!isCurrent(request)) return;
      await readProfile(request, true);
    } catch (cause) {
      if (isCurrent(request)) setError(errorMessage(cause));
    } finally {
      if (isCurrent(request)) {
        inFlight.current = false;
        setSaving(false);
        onSavingChange(false);
      }
    }
  };

  const editable = !loading && !saving && !needsReload && !busy;
  return (
    <Card>
      <Heading>Meus dados</Heading>
      <Text style={styles.muted}>
        É preciso ter conexão para consultar ou salvar seus dados. Os campos
        adicionais são opcionais.
      </Text>
      {loading ? (
        <Text style={styles.body} accessibilityLiveRegion="polite">
          Carregando seus dados…
        </Text>
      ) : null}
      {error ? (
        <Text
          style={styles.notice}
          accessibilityRole="alert"
          accessibilityLiveRegion="polite"
        >
          {error}
        </Text>
      ) : null}
      {status ? (
        <Text style={styles.notice} accessibilityLiveRegion="polite">
          {status}
        </Text>
      ) : null}
      {error && (!profile || needsReload) ? (
        <Button
          secondary
          title={needsReload ? "Recarregar dados e sessão" : "Tentar novamente"}
          disabled={loading || saving || busy}
          onPress={() => void load(needsReload)}
        />
      ) : null}
      {profile && values ? (
        <>
          <Text style={styles.body}>E-mail de acesso: {profile.email}</Text>
          <Text style={styles.body}>Matrícula: {profile.registrationNumber}</Text>
          <Text style={styles.body}>
            Perfil:{" "}
            {profile.role === "Student"
              ? "Aluno"
              : profile.role === "Teacher"
                ? "Professor"
                : profile.role === "Coordinator"
                  ? "Coordenador"
                  : "Administrador"}
          </Text>
          <Field
            label="Nome completo"
            value={values.name}
            onChangeText={(value) => change("name", value)}
            maxLength={120}
            autoComplete="name"
            editable={editable}
          />
          <Field
            label="CPF (opcional)"
            value={values.cpf}
            onChangeText={(value) => change("cpf", value)}
            maxLength={14}
            keyboardType="number-pad"
            placeholder="000.000.000-00"
            editable={editable}
          />
          <Field
            label="Telefone (opcional)"
            value={values.phone}
            onChangeText={(value) => change("phone", value)}
            maxLength={24}
            keyboardType="phone-pad"
            autoComplete="tel"
            placeholder="(00) 00000-0000"
            editable={editable}
          />
          <Field
            label="Endereço (opcional)"
            value={values.address}
            onChangeText={(value) => change("address", value)}
            maxLength={240}
            autoComplete="street-address"
            editable={editable}
          />
          <Field
            label="Cidade (opcional)"
            value={values.city}
            onChangeText={(value) => change("city", value)}
            maxLength={120}
            autoComplete="postal-address-locality"
            editable={editable}
          />
          <Field
            label="Estado — UF (opcional)"
            value={values.state}
            onChangeText={(value) => change("state", value.toUpperCase())}
            maxLength={2}
            autoCapitalize="characters"
            autoCorrect={false}
            autoComplete="postal-address-region"
            placeholder="UF"
            editable={editable}
          />
          <Field
            label="CEP (opcional)"
            value={values.postalCode}
            onChangeText={(value) => change("postalCode", value)}
            maxLength={9}
            keyboardType="number-pad"
            autoComplete="postal-code"
            placeholder="00000-000"
            editable={editable}
          />
          <Button
            title={saving ? "Salvando meus dados…" : "Salvar meus dados"}
            disabled={!editable || !values.name.trim()}
            onPress={() => void save()}
          />
        </>
      ) : null}
    </Card>
  );
}

// Meu aprendizado (perfil): progresso, histórico, aparência, dados (LGPD) e saída da conta.
export function ProfileScreen({ navigation }: ScreenProps<"Profile">) {
  const {
    session,
    uid,
    enrollments,
    attempts,
    refreshOverview,
    busy,
    run,
    setSession,
    setMessage,
    signOut,
  } = useSignedIn();
  const styles = useStyles();
  const { prefs, setPrefs } = useTheme();
  const [password, setPassword] = useState("");
  const [savingProfile, setSavingProfile] = useState(false);
  const profileSaving = useRef(false);
  const onProfileSavingChange = useCallback((value: boolean) => {
    profileSaving.current = value;
    setSavingProfile(value);
  }, []);
  useFocusEffect(
    useCallback(() => {
      void refreshOverview();
    }, [refreshOverview]),
  );
  // A mudança aparece na hora; se o aparelho não gravar, ela vale só até fechar o app.
  const change = (value: Partial<Prefs>) => {
    setPrefs(value).catch(() =>
      setMessage(
        "Não foi possível salvar a preferência neste aparelho. Ela vale até você fechar o aplicativo.",
      ),
    );
  };
  return (
    <ScreenLayout>
      <Title>Meu aprendizado</Title>
      <Text style={styles.body}>{session.user.name}</Text>
      <EmailConfirmationCard message="Você já pode estudar normalmente. A confirmação do e-mail só é necessária para emitir certificados; os já conquistados são emitidos assim que você confirmar." />
      <Button
        secondary
        icon="log-out"
        title="Sair da conta"
        disabled={busy || savingProfile}
        onPress={() => {
          if (!profileSaving.current) signOut();
        }}
      />
      <PersonalDataForm key={uid} onSavingChange={onProfileSavingChange} />
      <Button
        secondary
        icon="users"
        title="Meus dependentes"
        disabled={busy || savingProfile}
        onPress={() => {
          if (!profileSaving.current) navigation.navigate("Dependents");
        }}
      />
      {enrollments.map((item) => (
        <Card key={item.id}>
          <Heading>{item.courseTitle}</Heading>
          <Text style={styles.stat}>{item.progress}%</Text>
          <ProgressBar
            value={item.progress}
            label={`Progresso em ${item.courseTitle}`}
          />
          <Text style={styles.muted}>
            {item.completedLessons}/{item.totalLessons} aulas concluídas
          </Text>
        </Card>
      ))}
      <Heading>Histórico de avaliações</Heading>
      {attempts.length ? (
        attempts.map((item) => (
          <Card key={item.id}>
            <Heading>Nota: {item.score}/100</Heading>
            <Text style={styles.muted}>
              {new Date(item.submittedAt).toLocaleString("pt-BR")}
            </Text>
          </Card>
        ))
      ) : (
        <Text style={styles.body}>Nenhuma avaliação enviada.</Text>
      )}
      <Card>
        <Heading>Aparência e acessibilidade</Heading>
        <Text style={styles.muted}>
          As preferências ficam salvas só neste aparelho e valem para qualquer
          conta que entrar nele.
        </Text>
        <ChoiceGroup
          label="Tema"
          value={prefs.theme}
          onChange={(theme) => change({ theme })}
          options={[
            { value: "system", label: "Sistema", icon: "monitor" },
            { value: "light", label: "Claro", icon: "sun" },
            { value: "dark", label: "Escuro", icon: "moon" },
          ]}
        />
        <ChoiceGroup
          label="Tamanho do texto"
          value={prefs.textScale}
          onChange={(textScale) => change({ textScale })}
          options={[
            { value: 100, label: "100%" },
            { value: 112, label: "112%" },
            { value: 125, label: "125%" },
          ]}
        />
        <Toggle
          label="Alto contraste"
          description="Textos secundários e bordas mais fortes."
          value={prefs.highContrast}
          onChange={(highContrast) => change({ highContrast })}
        />
        <Toggle
          label="Reduzir movimento"
          description="Sem animações nas trocas de tela e no carregamento."
          value={prefs.reduceMotion}
          onChange={(reduceMotion) => change({ reduceMotion })}
        />
      </Card>
      <Card>
        <Heading>Cópia dos meus dados</Heading>
        <Text style={styles.body}>
          Pela LGPD, você pode receber uma cópia dos seus dados:
          cadastro, histórico acadêmico, respostas e rascunhos
          de avaliações, seus próprios textos do fórum, certificados e notificações.
          O arquivo é gerado na hora, em formato JSON, e você escolhe onde salvar
          ou com quem compartilhar.
        </Text>
        <Button
          secondary
          icon="download"
          title="Exportar meus dados"
          disabled={busy}
          onPress={() =>
            run(async () => {
              // Exige conexão; nada é guardado no aparelho além do que você escolher salvar.
              const data = await api<PersonalDataExport>("/me/export");
              await Share.share({
                title: "Meus dados na EducaTech",
                message: JSON.stringify(data, null, 2),
              });
            })
          }
        />
      </Card>
      <Card>
        <Heading>Excluir minha conta</Heading>
        <Text style={styles.body}>
          A exclusão é imediata e não pode ser desfeita. Seu nome e e-mail são
          substituídos e CPF, telefone e endereço são apagados; você perde o
          acesso e o e-mail fica livre para um novo cadastro. Seus tópicos e
          mensagens do fórum são ocultados para os alunos, preservando o conteúdo
          e as revisões para a equipe autorizada. O histórico acadêmico é mantido,
          e certificados já emitidos preservam seu nome; por isso, não há
          anonimização integral.
        </Text>
        <Field
          label="Confirme com sua senha"
          value={password}
          onChangeText={setPassword}
          secureTextEntry
          maxLength={128}
          autoComplete="current-password"
        />
        <Button
          secondary
          icon="user-x"
          title="Excluir minha conta"
          disabled={busy || savingProfile || !password}
          onPress={() =>
            Alert.alert(
              "Excluir sua conta definitivamente?",
              "Você perde o acesso agora. Esta ação não pode ser desfeita.",
              [
                { text: "Cancelar", style: "cancel" },
                {
                  text: "Excluir minha conta",
                  style: "destructive",
                  onPress: () => {
                    void run(async () => {
                      await deleteAccount(password);
                      setPassword("");
                      // Remove também a fila e o cache desta conta no aparelho.
                      await clearUserData(uid);
                      setSession(null);
                      setMessage(
                        "Cadastro excluído. Suas publicações foram ocultadas e o histórico foi preservado conforme a política de privacidade.",
                      );
                    });
                  },
                },
              ],
            )
          }
        />
      </Card>
    </ScreenLayout>
  );
}
