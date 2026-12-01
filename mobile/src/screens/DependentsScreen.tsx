import React, { useCallback, useRef, useState } from "react";
import { Alert, Text, View } from "react-native";
import { useFocusEffect } from "@react-navigation/native";
import { api, getSession } from "../api";
import { errorMessage, useSignedIn } from "../app-context";
import {
  Button,
  Card,
  EmptyState,
  Field,
  Heading,
  ScreenLayout,
  Skeleton,
  Title,
} from "../components/ui";
import { useStyles } from "../components/theme";
import type { DependentDto, DependentInput } from "../types";

const PAGE_SIZE = 50;
const normalize = (value: string) => value.trim().replace(/\s+/g, " ");

// A chave descarta imediatamente dados do titular anterior ao trocar de conta.
export function DependentsScreen() {
  const { uid } = useSignedIn();
  return <OwnerDependents key={uid} />;
}

function OwnerDependents() {
  const { uid, busy } = useSignedIn();
  const styles = useStyles();
  const [items, setItems] = useState<DependentDto[] | null>(null);
  const [page, setPage] = useState(1);
  const [name, setName] = useState("");
  const [relationship, setRelationship] = useState("");
  const [editingId, setEditingId] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [archivingId, setArchivingId] = useState<string | null>(null);
  const [needsReload, setNeedsReload] = useState(false);
  const [error, setError] = useState("");
  const [status, setStatus] = useState("");
  const focused = useRef(false);
  const generation = useRef(0);
  const lock = useRef(false);
  const confirming = useRef(false);
  const currentEditingId = useRef(editingId);
  const loadRef = useRef<((target: number) => Promise<void>) | null>(null);
  currentEditingId.current = editingId;
  const isCurrent = useCallback(
    (request: number) => focused.current &&
      generation.current === request && getSession()?.user.id === uid,
    [uid],
  );

  const finishRequest = useCallback((request: number) => {
    // A exclusão mútua pertence à requisição real, nunca à geração visual.
    lock.current = false;
    if (!focused.current || getSession()?.user.id !== uid) return;
    setSaving(false);
    setArchivingId(null);
    if (isCurrent(request)) setLoading(false);
    else void loadRef.current?.(1);
  }, [isCurrent, uid]);

  const readPage = useCallback(async (request: number, target: number) => {
    // Online apenas: nomes e vínculos nunca entram no armazenamento/cache do app.
    const data = await api<DependentDto[]>(`/me/dependents?page=${target}`);
    if (!isCurrent(request)) return;
    setItems(data);
    setNeedsReload(false);
    if (data.some((item) => item.id === currentEditingId.current && item.archived)) {
      setEditingId(null);
      setName("");
      setRelationship("");
    }
  }, [isCurrent]);

  const load = useCallback(async (target: number) => {
    if (lock.current || !focused.current || getSession()?.user.id !== uid) return;
    lock.current = true;
    const request = ++generation.current;
    setPage(target);
    setLoading(true);
    setItems(null);
    setError("");
    try {
      await readPage(request, target);
    } catch (cause) {
      if (isCurrent(request)) setError(errorMessage(cause));
    } finally {
      finishRequest(request);
    }
  }, [finishRequest, readPage, uid]);
  loadRef.current = load;

  useFocusEffect(useCallback(() => {
    focused.current = true;
    setLoading(true);
    if (!lock.current) {
      setSaving(false);
      setArchivingId(null);
    }
    void load(1);
    return () => {
      focused.current = false;
      generation.current++;
      confirming.current = false;
      // A tela não mantém uma cópia cadastral ao sair dela.
      setItems(null);
      setLoading(true);
      setName("");
      setRelationship("");
      setEditingId(null);
      setError("");
      setStatus("");
    };
  }, [load]));

  const clearForm = () => {
    setEditingId(null);
    setName("");
    setRelationship("");
  };
  const save = async () => {
    if (lock.current || busy || needsReload || !focused.current || getSession()?.user.id !== uid) return;
    const input: DependentInput = {
      name: normalize(name),
      relationship: normalize(relationship) || null,
    };
    if (!input.name || input.name.length > 120 || (input.relationship?.length ?? 0) > 80) {
      setError("Informe o nome com até 120 caracteres e o vínculo, se houver, com até 80.");
      return;
    }
    lock.current = true;
    const request = ++generation.current;
    setSaving(true);
    setError("");
    setStatus("");
    let confirmed = false;
    try {
      if (editingId) {
        await api<void>(`/me/dependents/${editingId}`, "PUT", input, false);
      } else {
        await api<{ id: string }>("/me/dependents", "POST", input, false);
      }
      confirmed = true;
      if (!isCurrent(request)) return;
      clearForm();
      setNeedsReload(true);
      setItems(null);
      setStatus(editingId ? "Dependente atualizado." : "Dependente cadastrado.");
      await readPage(request, page);
    } catch (cause) {
      if (isCurrent(request)) setError(
        `${confirmed ? "Os dados foram salvos no servidor. Recarregue a lista; não é necessário salvar novamente. " : ""}${errorMessage(cause)}`,
      );
    } finally {
      finishRequest(request);
    }
  };

  const archive = async (dependent: DependentDto, expectedGeneration: number) => {
    if (lock.current || busy || !isCurrent(expectedGeneration) || dependent.archived) return;
    lock.current = true;
    const request = ++generation.current;
    setArchivingId(dependent.id);
    setError("");
    setStatus("");
    let confirmed = false;
    try {
      await api<void>(`/me/dependents/${dependent.id}`, "DELETE", undefined, false);
      confirmed = true;
      if (!isCurrent(request)) return;
      if (editingId === dependent.id) clearForm();
      setNeedsReload(true);
      setItems(null);
      setStatus("Dependente arquivado. O cadastro permanece disponível somente para consulta.");
      await readPage(request, page);
    } catch (cause) {
      if (isCurrent(request)) setError(
        `${confirmed ? "O cadastro foi arquivado no servidor. Recarregue a lista. " : ""}${errorMessage(cause)}`,
      );
    } finally {
      finishRequest(request);
    }
  };

  const confirmArchive = (dependent: DependentDto) => {
    const expectedGeneration = generation.current;
    if (confirming.current || lock.current || busy || !isCurrent(expectedGeneration) || dependent.archived) return;
    confirming.current = true;
    Alert.alert(
      "Arquivar dependente?",
      `O cadastro de ${dependent.name} ficará somente para consulta e não poderá ser reaberto ou editado.`,
      [
        { text: "Voltar", style: "cancel", onPress: () => { confirming.current = false; } },
        { text: "Arquivar dependente", style: "destructive", onPress: () => {
          confirming.current = false;
          void archive(dependent, expectedGeneration);
        } },
      ],
      { cancelable: true, onDismiss: () => { confirming.current = false; } },
    );
  };

  const disabled = busy || loading || saving || archivingId !== null || needsReload;
  return (
    <ScreenLayout>
      <Title>Meus dependentes</Title>
      <Text style={styles.body}>
        Este cadastro é apenas pessoal. Não cria conta, acesso acadêmico,
        matrícula nem permissão para consultar notas de outra pessoa.
      </Text>
      <Text style={styles.muted}>É preciso ter conexão para consultar ou alterar os cadastros.</Text>
      {error ? <Text style={styles.notice} accessibilityRole="alert" accessibilityLiveRegion="polite">{error}</Text> : null}
      {status ? <Text style={styles.notice} accessibilityLiveRegion="polite">{status}</Text> : null}
      {error ? (
        <Button secondary title="Tentar novamente" disabled={busy || loading || saving || archivingId !== null} onPress={() => { void load(page); }} />
      ) : null}
      <Card>
        <Heading>{editingId ? "Editar dependente" : "Cadastrar dependente"}</Heading>
        <Field
          label="Nome do dependente"
          value={name}
          onChangeText={(value) => { setName(value); setStatus(""); }}
          maxLength={120}
          autoCapitalize="words"
          editable={!disabled}
        />
        <Field
          label="Vínculo/parentesco (opcional)"
          value={relationship}
          onChangeText={(value) => { setRelationship(value); setStatus(""); }}
          maxLength={80}
          editable={!disabled}
        />
        <Button
          title={saving ? "Salvando dependente..." : editingId ? "Salvar dependente" : "Cadastrar dependente"}
          disabled={disabled || !normalize(name)}
          onPress={() => { void save(); }}
        />
        {editingId ? <Button secondary title="Cancelar edição" disabled={disabled} onPress={clearForm} /> : null}
      </Card>
      <Heading>Cadastros</Heading>
      {loading ? <Skeleton label="Carregando dependentes" /> : items?.length === 0 ? (
        <EmptyState icon="users" message={page === 1 ? "Nenhum dependente cadastrado." : "Nenhum cadastro nesta página."} />
      ) : items?.map((dependent) => (
        <Card key={dependent.id}>
          <Heading>{dependent.name}</Heading>
          {dependent.relationship ? <Text style={styles.body}>{dependent.relationship}</Text> : null}
          <Text style={styles.pill}>{dependent.archived ? "Arquivado · somente leitura" : "Ativo"}</Text>
          {dependent.archived ? null : (
            <>
              <Button secondary title="Editar dependente" accessibilityLabel={`Editar dependente ${dependent.name}`} disabled={disabled} onPress={() => {
                if (lock.current || getSession()?.user.id !== uid) return;
                setEditingId(dependent.id);
                setName(dependent.name);
                setRelationship(dependent.relationship ?? "");
                setError("");
                setStatus("");
              }} />
              <Button secondary title={archivingId === dependent.id ? "Arquivando dependente..." : "Arquivar dependente"} accessibilityLabel={`Arquivar dependente ${dependent.name}`} disabled={disabled} onPress={() => confirmArchive(dependent)} />
            </>
          )}
        </Card>
      ))}
      <View style={styles.between}>
        <Button secondary title="Anterior" accessibilityLabel="Página anterior de dependentes" disabled={disabled || page <= 1} onPress={() => { clearForm(); void load(page - 1); }} />
        <Text style={styles.muted}>Página {page}</Text>
        <Button secondary title="Próxima" accessibilityLabel="Próxima página de dependentes" disabled={disabled || items?.length !== PAGE_SIZE || page >= 10000} onPress={() => { clearForm(); void load(page + 1); }} />
      </View>
    </ScreenLayout>
  );
}
