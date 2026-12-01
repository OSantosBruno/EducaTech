# Aplicativo Mobile

React Native com Expo consome a mesma API .NET e os mesmos modelos de negócio do Web. Essa escolha mantém desenvolvimento Android/iOS com TypeScript e dispensa o workload MAUI ausente nesta máquina. O manual não determina framework Mobile; exige telas, navegação, autenticação, sincronização e integração por APIs, presentes no projeto.

## Executar

```powershell
Set-Location mobile
Copy-Item .env.example .env
# Edite EXPO_PUBLIC_API_URL para a API acessível pelo dispositivo.
npm ci
npm run android
```

Use `https://seu-host/api/v1` em produção. `EXPO_PUBLIC_API_URL` é configuração pública, não um segredo. Android Emulator acessa o host por `10.0.2.2`; um celular físico precisa de host/IP alcançável. O Compose publica somente em loopback para desenvolvimento Web: para acesso físico, configure uma entrada HTTPS alcançável e inclua seu host em `AllowedHosts`. Não desative validação de certificado. HTTP só é aceito pelo código em desenvolvimento; a plataforma nativa pode exigir configuração adicional para tráfego claro. Prefira HTTPS com certificado confiável.

Para a demonstração Android no PC, configure `.env` com `EXPO_PUBLIC_API_URL=http://10.0.2.2:5080/api/v1`, mantenha a Web/API rodando com `npm --prefix tooling run dev` em outro terminal e abra o emulador antes de executar o comando acima. Para compilar binários nativos, instale Android SDK/JDK ou Xcode no ambiente adequado e execute `npm run android` ou `npm run ios`. iOS requer macOS para compilação local. `expo export --platform android` gera bundle JavaScript/Hermes, **não um APK**. Não foi instalado SDK Android, emulador, Xcode ou conta de publicação durante esta entrega.

## Telas e navegação

```mermaid
flowchart TD
  Boot[Inicialização: SecureStore e tentativa de renovação] --> Login[Entrar]
  Login --> Register[Criar conta: entra direto; confirmação para certificados]
  Login --> Forgot[Esqueci minha senha]
  Boot --> Home[Início: resumo pessoal]
  Login --> Home
  Home --> Courses[Disciplinas com paginação]
  Courses --> Course[Matrícula / atividades e avaliações da disciplina]
  Course --> Lesson[Tela da atividade: progresso, concluir e ir para a próxima, anterior, desfazer]
  Lesson --> Lesson
  Course --> Quiz[Avaliação: questões sorteadas e correção comentada]
  Home --> Profile[Meu aprendizado / histórico de notas]
  Home --> Sync[Pendências / sincronizar agora]
  Home --> Calendar[Calendário do mês]
  Home --> Notices[Avisos]
  Home --> Certificates[Certificados e comprovante]
  Home --> Performance[Desempenho por disciplina]
  Course --> Forum[Fórum da disciplina]
  Forum --> Topic[Tópico: responder, editar e ocultar o que é seu]
  Home --> Search[Busca: disciplinas, atividades e tópicos]
  Home --> Notifications[Notificações: marcar como lidas]
```

A navegação usa React Navigation (`@react-navigation/native` 7.5.1 e `native-stack` 7.21.0, com `react-native-screens`), com pilha tipada em `src/navigation.ts`. O botão voltar do Android volta para a tela anterior. `App.tsx` só monta a pilha; as telas ficam em `src/screens/`, os componentes acessíveis e o tema em `src/components/`, e o estado compartilhado (sessão, fila, sincronização, saída) em `src/app-context.tsx`. Sem sessão, a pilha tem Entrar, Criar conta e Esqueci minha senha. A administração completa acontece no Web; a equipe pode consultar conteúdo pelo Mobile, mas apenas Student envia respostas e conclusões. Como na Web, o canto direito do cabeçalho mostra as iniciais do usuário e abre o perfil (Meu aprendizado); "Sair da conta" fica só nessa tela. A tela de entrada usa o logo vertical (`assets/logo-vertical.png`).

Calendário, Avisos, Certificados e Desempenho (V1.5) usam as rotas já existentes e o mesmo cache por usuário: sem rede, mostram a última cópia baixada com o aviso de leitura offline. O calendário consulta um mês por vez (chave de cache por mês) e o certificado é compartilhado pelo link público de verificação. O fórum da disciplina permite abrir tópicos, responder, editar a própria mensagem por 15 minutos e ocultar o que é seu; escrever exige conexão. A moderação de mensagens de outras pessoas é feita pela equipe na Web.

Novo visual (V1.5): o app usa os mesmos tokens, fontes (Sora e DM Sans, carregadas com `expo-font` a partir de `mobile/assets/fonts`) e ícones Lucide da Web (`src/components/icon.tsx` desenha os dados gerados em `icon-data.ts` com `react-native-svg`). O cabeçalho tem, nesta ordem, busca, sino de notificações (com o número de não lidas, atualizado ao focar uma tela) e as iniciais do perfil. A disciplina mostra as unidades como trilha vertical com a capa (cor e ícone) da disciplina; a atividade tem o modo foco, com barra de progresso e "Concluir e ir para a próxima", que usa a mesma fila offline. Listas mostram esqueleto enquanto carregam. A primeira página de notificações fica em cache para leitura offline; marcar como lida exige conexão.

Aparência e acessibilidade (V1.5): em "Meu aprendizado", tema (igual ao sistema, claro ou escuro), tamanho do texto (100, 112 ou 125%), alto contraste e reduzir animações. `src/components/theme.tsx` fornece cores e estilos a todas as telas; reduzir animações vale também quando o próprio sistema pede. As escolhas ficam só no aparelho (AsyncStorage `educatech.prefs`, fora do prefixo da conta, então sair não as apaga); se a leitura falhar, valem os padrões.

## Sessão e armazenamento

`src/api.ts` centraliza URL, JSON, erros, JWT e renovação. A sessão inteira fica em uma chave versionada do SecureStore, protegida pelo armazenamento de credenciais da plataforma. A senha digitada é removida do estado após login/cadastro. O cadastro de aluno devolve sessão e o app entra direto; conta institucional ou e-mail já cadastrado recebem 202 sem sessão e o app mostra a mensagem e volta para Entrar. O lembrete "Confirme seu e-mail" chega nas notificações e abre "Meu aprendizado", onde o cartão de confirmação e a tela Certificados oferecem "Reenviar link de confirmação" enquanto o e-mail não for confirmado (a situação vem de `GET /auth/me`). Se o login de conta institucional for recusado por e-mail não confirmado, o app oferece o mesmo reenvio; "Esqueci minha senha" pede o link de recuperação. Os links dos e-mails abrem na Web. Um refresh token renovado substitui o anterior; falhas 401 na renovação removem a sessão local. Falha de rede permite consultar o cache previamente baixado, sem conceder autorização no servidor.

Access tokens duram dez minutos por padrão. Requisições concorrentes compartilham uma única promessa de renovação. Uma resposta que chega após troca de conta é rejeitada para não contaminar o cache do outro usuário.

`src/storage.ts` usa AsyncStorage para cache de disciplinas, aulas, matrículas e tentativas, separado por UUID de usuário e versão. Esse cache não guarda senhas/tokens e não oferece a mesma proteção criptográfica do SecureStore. Na saída normal sem pendências, o cache daquela conta é removido. Dados já baixados podem permanecer em dispositivos offline mesmo após uma revogação remota, até a próxima comunicação; operações no servidor continuam exigindo sessão válida.

## Sincronização

O cliente não envia percentual, nota, timestamp de conclusão ou usuário. Cada operação contém UUID, identificador da aula, `learningCycle` recebido do servidor e `kind`: "complete" (marcar como feita; padrão para filas antigas) ou "undo" (desfazer). O servidor define hora, matrícula, sequência, liberação e a regra do desfazer (só antes do certificado e, em disciplina sequencial, só a última concluída). Reiniciar na Web incrementa o ciclo; pendências antigas são rejeitadas, sem contaminar o novo progresso.

1. Ao marcar ou desfazer, a operação é persistida antes do feedback local.
2. Repetir o mesmo pedido (mesmo kind da última operação pendente da aula no ciclo) não cria operação nova. Pedidos alternados são acrescentados no fim, sem cancelar os anteriores, porque um deles pode já estar sendo enviado; o servidor processa na ordem.
3. A situação mostrada na tela é a do servidor ajustada pela última operação pendente (`pendingKind`).
4. O aplicativo envia lotes de até 100 para `/sync`.
5. IDs confirmados com `success: true` são removidos, lendo novamente a fila sob lock. Operações criadas durante a chamada permanecem.
6. Desfazer recusado pela regra é definitivo: sai da fila e o aluno recebe o motivo. Conclusões recusadas, falhas de rede, autorização ou conflito preservam as pendências; a tela informa o erro e permite tentar novamente.
7. A sincronização ocorre com o app aberto, a cada 30 segundos, ao retornar ao primeiro plano ou por comando manual.

Com operações pendentes, sair da conta pede confirmação explícita: "Cancelar" (para sincronizar antes) ou "Sair e descartar", que encerra a sessão e apaga a fila e o cache daquela conta. Assim um aparelho compartilhado nunca fica preso na conta de outro aluno. Não há serviço de background garantido pelo sistema operacional. A fila tem limite de mil operações. Falhas permanentes de conclusão exigem corrigir acesso/matrícula ou análise administrativa; não há descarte silencioso automático. O backup automático do Android está desligado (`allowBackup: false`), para que o cache local não vá para a nuvem.

Matrículas e avaliações exigem conexão. Respostas não ficam em fila offline. A avaliação abre (ou retoma) a sessão no servidor antes de buscar as questões: o aluno recebe só as questões sorteadas para ele. A tela mostra "Tentativa X de N" e avisa que vale a maior nota; o servidor mantém o limite de tentativas. Cada seleção é salva como rascunho online; abrir novamente restaura as respostas confirmadas. Ao encerrar o prazo, o app bloqueia novas escolhas e tenta enviar automaticamente, sem confirmação. Ao voltar de uma pausa, recalcula o prazo e envia se necessário. Há proteção contra envio manual/automático concorrente; uma falha automática é exibida e permite reenvio manual idempotente com os mesmos identificadores. A correção continua no servidor, usando os rascunhos confirmados depois do prazo. Depois do envio aparecem nota e correção comentada. Não há garantia de execução com o aplicativo fechado ou suspenso pelo sistema; o envio ocorre com ele aberto ou ao retornar ativo. Imagens vêm da mesma origem da API.

Em "Meu aprendizado", "Exportar meus dados" busca `GET /me/export` (exige conexão) e abre o compartilhamento do sistema com o JSON, para o aluno escolher onde salvar. Nada é gravado no aparelho pelo app. "Excluir minha conta" pede a senha e uma confirmação, chama `POST /auth/delete-account` e, no sucesso, apaga a sessão do SecureStore, a fila e o cache da conta no aparelho.

Em "Meu aprendizado", o cartão "Meus dados" permite editar nome e dados opcionais (CPF, telefone, endereço, cidade, UF e CEP), usando `GET/PUT /me/profile` e as mesmas validações da Web. E-mail, perfil e matrícula não são editáveis. A leitura/salvamento exige conexão; CPF e contatos não ganham novo cache. O nome é atualizado na sessão persistida; erros de atualização posteriores ao PUT distinguem dados já salvos. Sair/excluir ficam bloqueados durante o salvamento para não cruzar sessões.

Na disciplina, o aluno matriculado pode usar "Reiniciar disciplina" com confirmação explícita e conexão. O app sincroniza antes e recusa o reinício se ainda houver operações dessa disciplina não confirmadas; pendências de outras disciplinas não são apagadas. Após o servidor confirmar o novo ciclo, invalida o progresso, listas e detalhes da disciplina. Revisões de cache e guardas da pilha impedem respostas antigas de restaurar o ciclo anterior; falhas de atualização são exibidas sem afirmar que o reinício confirmado foi desfeito. Notas, tentativas, certificados e o limite total de tentativas permanecem preservados.

O aluno pode "Cancelar matrícula" com conexão e confirmação na disciplina. O app sincroniza antes e bloqueia o cancelamento enquanto restarem pendências dessa disciplina; não apaga filas de outras disciplinas. Após confirmação, invalida o cache relacionado. O servidor corta o acesso ao conteúdo e encerra vínculos de turma, mas Desempenho, tentativas, presença própria e certificados continuam disponíveis. Matricular-se novamente retoma o mesmo ciclo, progresso e limite de tentativas, sem readmissão automática em turma.

"Meu aprendizado" também abre "Meus dependentes": cadastro privado de nome e vínculo/parentesco opcional, com inclusão, edição, arquivamento e paginação. Arquivados são somente consulta; não são criadas contas ou permissões acadêmicas. Essas telas usam conexão e guardas de conta/foco; nomes e vínculos não são armazenados no cache offline. Excluir a conta remove esses campos também dos dependentes arquivados.

Atividades disponíveis e mensagens visíveis podem usar Markdown textual quando o autor seleciona explicitamente esse formato. O app mostra o HTML sanitizado pela API com componentes nativos (`@native-html/render`), não WebView; mantém fontes/cores/tamanho acessível, títulos, listas, citações e código com rolagem local. Texto puro continua selecionável e não interpreta marcações. No fórum, criar, responder e editar permitem "Texto puro" ou "Markdown", preservando o formato e a indentação do original.

Somente links HTTPS completos podem abrir no navegador, mediante toque; falhas são informadas. Não há imagens, vídeos, recursos externos automáticos ou parser Markdown no cliente. Formato/HTML acompanham os caches de conteúdo já escopados por usuário e não contornam bloqueios de acesso. As exportações de mensagens/revisões preservam texto e `contentFormat`, sem HTML derivado. Os conteúdos anteriores não foram convertidos nem reescritos.

O contrato `PersonalDataExport` em `src/types.ts` espelha o JSON completo, inclusive `history` (respostas, rascunhos, sessões, ciclos de progresso, reversões, lançamentos, próprios textos e revisões do fórum, vínculos docentes e publicações institucionais de autoria própria). O app compartilha o JSON sem remover campos nem paginar; o efeito da anonimização e a retenção de certificados/fórum não foram alterados por essa ampliação.

Turmas por disciplina: a tela da disciplina abre `Cohorts` (`courseId`, `title`) e cada item abre `Cohort` (`cohortId`). As telas mostram situação, vínculo próprio e descrição, com paginação, estados de erro/vazio/carregamento e cache separado por usuário com aviso de leitura offline. Alunos não consultam roster nem candidatos; gestão de turmas e participantes permanece na Web. `history.cohortMemberships` inclui todos os episódios do titular na exportação JSON.

Diário da turma: `Diary` (`cohortId`, `title`) lista as aulas e `Meeting` (`meetingId`) mostra data, conteúdo e somente a situação de presença do próprio usuário. Sem chamada registrada, informa essa ausência de lançamento, não uma falta. Há paginação, cache por UID com aviso offline e estados de erro/vazio/carregamento; aulas/turmas arquivadas permanecem consultáveis. O app não solicita a lista de chamada da equipe. Registros/correções próprios e aulas criadas pelo titular integram `history.attendanceRecords` e `history.authoredMeetings` na exportação integral.

Materiais da atividade: a atividade disponível mostra os PDFs autorizados, com paginação e metadados em cache por UID. Baixar exige conexão e usa o mesmo transporte autenticado, renovação de sessão e verificação de troca de conta. `expo-file-system` cria um arquivo temporário separado por usuário; `expo-sharing` abre o compartilhamento nativo e o temporário é removido ao terminar, inclusive em erro/cancelamento. Uma cópia salva pelo usuário em outro aplicativo fica sob controle desse aplicativo. Não há fila nem acervo de PDFs offline; a leitura offline do texto da atividade permanece como antes. Publicação/arquivo de materiais ficam na Web. `history.authoredAttachments` preserva os metadados próprios na exportação.

Na exclusão de conta, a interface informa a retenção do histórico acadêmico e dos certificados com o nome da emissão. A partir da migração 016, os tópicos e mensagens do titular são ocultados para os alunos, mas continuam preservados para a equipe autorizada. Não é prometida anonimização integral. A confirmação e a limpeza do cache/fila/sessão permanecem as mesmas.

O download de dados é um snapshot atualizado por consulta, com paginação no catálogo. `serverTime` documenta o instante do servidor, mas não há protocolo de delta por cursor nem tombstones. A tela da atividade (`GET /lessons/{id}`) fica em cache por usuário; sem rede e sem esse cache, ela é montada a partir da lista da disciplina já baixada.

## Validação e acessibilidade

O TypeScript usa modo estrito. Os testes em `tooling/tests/unit/sync.test.mjs` verificam deduplicação e confirmação parcial com operações concorrentes. O código foi exportado em bundle Android. Isso não substitui teste em dispositivo: executar login, reiniciar app, operar em modo avião após carregar aulas, reconectar, verificar isolamento entre contas e testar TalkBack/VoiceOver antes de uma distribuição.

Controles têm nomes acessíveis, estados de radio/disabled e alvos de toque de ao menos 48 unidades nos botões. Texto utiliza o escalonamento padrão do sistema. A tela de convivência no Web e o cartão no Mobile explicitam respeito à diversidade e encaminhamento de barreiras à coordenação. Os recursos não constituem uma certificação formal de acessibilidade.
