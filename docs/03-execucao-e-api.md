# Execução, configuração e contrato HTTP

## Pré-requisitos

Backend: SDK .NET 8 (o repositório fixa 8.0.424, disponível nesta máquina), PostgreSQL 16+ e PowerShell ou shell equivalente. Node.js 24 é utilizado no Mobile e nas ferramentas de teste. Docker é uma alternativa para executar API e banco juntos. A API e o PostgreSQL não dependem do Node em produção.

O .NET 8 foi escolhido pela instalação existente. Planeje a atualização para um LTS mais recente antes de operar além de seu suporte; não é necessário alterar o domínio ou os clientes para isso. As referências técnicas oficiais estão em `docs/07-referencias.md`.

## Atalho de desenvolvimento nesta máquina

Para a máquina atual, que possui .NET e Node e não possui Docker, existe o atalho abaixo. Ele usa um PostgreSQL local ao projeto, sem instalar serviço de banco no Windows, e é exclusivamente um ambiente de desenvolvimento:

```powershell
npm.cmd --prefix tooling ci
npm.cmd --prefix tooling run dev
```

Acesse `http://localhost:5080`. O banco fica em `.local/development-db`; encerre com Ctrl+C. Para evitar portas ocupadas, configure `DEV_DB_PORT` (padrão 55433) ou `DEV_API_PORT` (padrão 5080). A API atende só em `localhost`: outro aparelho na rede não alcança esse endereço.

A conta administrativa inicial e as configurações locais ficam em `.local/development.json`, ignorado pelo Git; não existe senha fixa versionada. Use essa conta para promover usuários a coordenador ou administrador. Alunos e professores (e-mail `@educatech.edu.br`) criam a própria conta na tela de acesso e confirmam o e-mail pelo link enviado. Sem servidor de e-mail configurado, as mensagens são gravadas como arquivos `.eml` em `.local/mail`; abra no navegador ou no Outlook para clicar no link. Para a apresentação, rode um servidor de teste local como o Mailpit e defina `$env:Email__SmtpHost='localhost'` antes do `dev` (veja a tabela de e-mail abaixo).

Os dois caminhos a seguir usam banco e infraestrutura administrados separadamente.

## Caminho A — Docker Compose, ambiente local

```powershell
Copy-Item infra/docker/.env.example infra/docker/.env
```

Preencha `infra/docker/.env` com duas senhas de banco distintas, e-mail/senha inicial do administrador e chave JWT. Gere a chave, por exemplo, com:

```powershell
$pimKeyBytes = New-Object byte[] 48
[System.Security.Cryptography.RandomNumberGenerator]::Fill($pimKeyBytes)
[Convert]::ToBase64String($pimKeyBytes)
```

Esse exemplo usa PowerShell 7/.NET moderno. Em Windows PowerShell 5, use `RandomNumberGenerator.Create().GetBytes($pimKeyBytes)`. A senha administrativa precisa ter de 15 a 128 caracteres e não pode ser comum, repetitiva ou baseada no nome do serviço; não é preciso misturar tipos de caractere. Se usar `$` em um valor de `.env`, coloque o valor entre aspas simples, conforme as regras do Docker Compose.

```powershell
docker compose --env-file infra/docker/.env -f infra/docker/compose.yaml up --build -d
docker compose --env-file infra/docker/.env -f infra/docker/compose.yaml logs migrate
docker compose --env-file infra/docker/.env -f infra/docker/compose.yaml logs api
```

Acesse `http://localhost:5080`, com Swagger em `/swagger`. O banco não publica porta no host. O serviço `migrate` aplica versões pendentes e cria a conta inicial, sem sobrescrever contas existentes. A API só sobe após esse serviço concluir. O volume nomeado mantém dados após `docker compose --env-file infra/docker/.env -f infra/docker/compose.yaml down`; evite apagar o volume se quiser preservar as contas e o progresso.

Este Compose é de desenvolvimento: API em `Development`, HTTP apenas em loopback, Swagger habilitado e cookies locais sem obrigatoriedade de TLS. Para produção, acrescente `-f infra/docker/compose.production.yaml`: API em `Production` (Swagger desligado, HSTS, redirecionamento para HTTPS e cookie `Secure`), com `PUBLIC_HOST` e `REVERSE_PROXY_IP` no `.env`; o TLS termina num proxy reverso. A topologia de produção está em `docs/05-infraestrutura.md`. O inicializador do PostgreSQL roda somente em um volume novo; trocar `.env` depois não altera automaticamente senhas existentes no banco.

## Caminho B — PostgreSQL instalado e .NET local

Crie o banco `educatech` e configure temporariamente a conexão de proprietário. Valores entre `<...>` abaixo são marcadores:

```powershell
$env:ConnectionStrings__Database = 'Host=localhost;Database=educatech;Username=postgres;Password=<senha-do-proprietario>'
$env:Bootstrap__Email = '<email-do-administrador>'
$env:Bootstrap__Password = '<senha-forte-do-administrador>'
dotnet restore backend/EducaTech.sln
dotnet build backend/EducaTech.sln --no-restore
dotnet run --project backend/EducaTech.Api --no-build -- --migrate --bootstrap
```

O comando termina após o provisionamento. Configure LOGIN e senha de `educatech_app` no PostgreSQL, como descrito no guia do banco. Em seguida, substitua a conexão e retire as variáveis da conta inicial do ambiente de execução:

```powershell
$env:ConnectionStrings__Database = 'Host=localhost;Database=educatech;Username=educatech_app;Password=<senha-da-aplicacao>'
$env:Jwt__Key = '<chave-aleatoria-com-pelo-menos-32-bytes>'
Remove-Item Env:Bootstrap__Password -ErrorAction SilentlyContinue
./tooling/scripts/start-local.ps1 -SkipRestore
```

Não coloque segredos em `appsettings.json`, no código do Mobile ou no Git. `appsettings.Local.json` é ignorado e suportado para configuração local opcional; variáveis de ambiente têm precedência. O cadastro público define o perfil pelo domínio do e-mail (`email_domains`, editável pelo administrador em Usuários): o domínio institucional cria professor sem disciplinas e os demais criam aluno; toda conta nova só entra depois de confirmar o e-mail. A primeira conta administrativa é criada pelo comando de bootstrap. A tela Usuários permite ao administrador aprovar contas pendentes da V1.3, promover contas a coordenador/administrador ou desativá-las.

### E-mail (confirmação e recuperação de senha)

| Variável | Uso |
| --- | --- |
| `Email__SmtpHost`, `Email__SmtpPort` (padrão 1025), `Email__EnableSsl`, `Email__User`, `Email__Password` | Servidor SMTP. Na apresentação offline, um servidor de teste local como o Mailpit (`mailpit.exe`, SMTP 1025 e caixa de entrada em `http://localhost:8025`) |
| `Email__PickupDirectory` | Sem SMTP, grava cada mensagem como arquivo `.eml` nessa pasta. O `npm --prefix tooling run dev` usa `.local/mail` quando `Email__SmtpHost` não está definido; os testes usam uma pasta por execução |
| `Email__From`, `Email__FromName` | Remetente (padrão `nao-responda@educatech.local`, "EducaTech") |
| `Email__PublicUrl` | Endereço da Web usado nos links (padrão `http://localhost:5080`). Para abrir o link no celular, use o IP do laptop |
| `Email__PollSeconds` | Intervalo de leitura da fila (padrão 5 s) |

Sem SMTP nem pasta configurados, a API registra um aviso e as mensagens ficam na fila: ninguém consegue confirmar o cadastro. O Compose não define essas variáveis; para usá-lo com cadastro, acrescente-as ao serviço `api`.

## Contrato REST

Base `/api/v1`. JSON em camelCase, UUIDs em texto, timestamps ISO 8601 UTC. As respostas estão formalizadas pelos tipos de `Application/Contracts.cs` e pelo OpenAPI gerado em `/swagger/v1/swagger.json`. Consulte `/swagger` em desenvolvimento para schemas completos e experimentação.

| Método e rota                   | Acesso                        | Comportamento                                      |
| ------------------------------- | ----------------------------- | -------------------------------------------------- |
| POST /auth/register             | Público, rate limit           | Perfil pelo domínio; 202 `{pending, message}`, sem sessão, e envia o link de confirmação. E-mail já cadastrado recebe a mesma resposta (o dono é avisado por e-mail); 409 só para CPF já usado |
| POST /auth/confirm-email        | Público, rate limit           | `{token}`; 204; 400 se inválido, expirado ou já usado |
| POST /auth/confirm-email/resend | Público, rate limit           | `{email}`; sempre 202; no máximo um envio por minuto por conta |
| POST /auth/password-reset       | Público, rate limit           | `{email}`; sempre 202 (não revela se o e-mail existe) |
| POST /auth/password-reset/confirm | Público, rate limit         | `{token, password}`; 204 e revoga sessões; 400 se token inválido ou senha fraca |
| POST /auth/login                | Público, rate limit           | Valida credenciais; 200 com sessão; 403 para conta pendente ou e-mail não confirmado (só após senha correta); 429 `account_throttled` após 20 senhas erradas para o e-mail em 15 min |
| POST /auth/refresh              | Público com refresh válido    | Rotaciona token (prazo de 7 dias contado do login); 200. Token já usado: 401, revoga a família e o access token |
| POST /auth/logout               | Possuidor do refresh          | Revoga família; 204                                |
| POST /auth/delete-account       | Autenticado, rate limit       | `{password}`; exclui a própria conta por anonimização (LGPD); 204 e apaga o cookie de sessão; 400 com senha incorreta; 409 se for o último administrador |
| GET /auth/me                    | Autenticado                   | Dados da própria conta                             |
| GET /courses?page=1             | Público / equipe vê rascunhos | Página com até 50 disciplinas, com `color` e `icon` da capa |
| POST /courses                   | Equipe                        | Cria disciplina; `color` e `icon` opcionais (padrão `violet`/`book-open`); 400 para chave fora das listas; 201 |
| PUT /courses/{id}               | Equipe                        | Atualiza título/descrição/publicação; `color`/`icon` null ou ausentes mantêm os atuais; 400 para chave inválida; 204 |
| POST /courses/{id}/enrollments  | Aluno                         | Matrícula idempotente; 204                         |
| GET /me/enrollments             | Autenticado                   | Matrículas e progresso próprios                    |
| GET /courses/{id}/lessons       | Aluno matriculado ou equipe   | Conteúdo e conclusão própria                       |
| GET /lessons/{id}               | Aluno matriculado ou equipe   | Atividade completa com courseTitle, previousId, nextId, canUndo e undoBlockedReason; conteúdo vazio se bloqueada; 404 se arquivada |
| DELETE /lessons/{id}/completion | Aluno                         | Desfaz a conclusão no ciclo atual; 204 (idempotente); 409 com certificado emitido ou atividade posterior concluída em disciplina sequencial |
| POST /courses/{id}/lessons      | Equipe                        | Cria aula, em módulo existente ou novo; 201        |
| GET /courses/{id}/assessments   | Matriculado ou equipe         | Lista avaliações; `questions` = quantidade sorteada (ou total ativo) |
| POST /courses/{id}/assessments  | Equipe                        | Cria avaliação e questões transacionalmente (aceita `drawCount`, `shuffleOptions`, `maxAttempts` de 1 a 20, padrão 3, e `explanation` por questão); 201 |
| PUT /assessments/{id}           | Equipe com escopo             | `{title, timeLimitMinutes, drawCount, shuffleOptions, maxAttempts}`; 204; 409 se o sorteio for maior que o banco |
| GET /assessments/{id}/questions | Equipe com escopo             | Banco de questões ativas **com gabarito**, configuração do sorteio e `maxAttempts` |
| POST /assessments/{id}/questions | Equipe com escopo            | `{prompt, explanation?, options}`; 201 `{id}` |
| PUT /questions/{id}             | Equipe com escopo             | Mesmo corpo; cria nova versão e arquiva a anterior; 204 |
| DELETE /questions/{id}          | Equipe com escopo             | Arquiva; 204; 409 se o banco ficaria menor que o sorteio |
| GET /assessments/{id}           | Matriculado ou equipe         | Sem gabarito. Equipe: todas as ativas. Aluno: só as sorteadas da sessão aberta (lista vazia antes de abrir a sessão), com `maxAttempts` e `attemptsUsed` |
| POST /assessments/{id}/attempts | Aluno matriculado             | Corrige só as sorteadas e persiste a tentativa; 200 com `review` (escolhida, correta e explicação por questão); 409 se não houver nenhuma resposta dentro do prazo |
| GET /me/attempts                | Autenticado                   | Até 100 tentativas próprias recentes (sem `review`) |
| POST /sync                      | Aluno                         | Até 100 operações, na ordem; `kind` "complete" (padrão) ou "undo"; resultado por item |
| GET /reports/courses?page=1     | Equipe                        | Matrículas, progresso e notas agregados            |
| GET /reports/overview           | Equipe                        | Visão geral das disciplinas que o usuário gerencia (professor: só as vinculadas): `students`, `enrollments`, `averageProgress`, `averageScore` (0–100 ou null), `risk {high, medium, low}`, `completionsByWeek` (8 semanas ISO, da mais antiga, com zeros) e `coursesAtRisk` (até 5, por alto e depois médio); 403 para aluno |
| GET /users?page=1               | Administrador                 | Até 50 contas da plataforma                        |
| PUT /users/{id}/access          | Administrador                 | Muda papel/status e revoga sessões (procedure `sp_set_user_access`, que revalida o admin); ativar conta pendente equivale a aprovar; 204; 403 se quem altera deixou de ser admin; 409 para conta excluída |
| POST /users/{id}/anonymize      | Administrador                 | Exclui a conta de outra pessoa a pedido dela (anonimização imediata); 204; 409 se já excluída, se for a própria conta ou o último administrador. A lista de usuários traz `anonymized` |
| GET /admin/email-domains        | Administrador                 | Lista `[{domain, role}]`                           |
| PUT /admin/email-domains        | Administrador                 | Substitui a lista; role só Student ou Teacher; 200 com a lista salva |
| GET /health/live                | Público                       | Processo em execução                               |
| GET /health/ready               | Público                       | Conexão e versão do schema válidas; 200 ou 503     |

Equipe = Teacher, Coordinator ou Admin. Student é o único perfil que se matricula, conclui aulas e responde avaliações. Administrador não pode remover seu próprio acesso pela tela/API. Listagens paginadas aceitam páginas 1–10000; clientes continuam enquanto a página tiver 50 registros. Uma última página exatamente cheia pode resultar em uma página seguinte vazia.

Professores só administram disciplinas atribuídas; coordenador/admin têm escopo global. Criação de disciplina por professor inclui o vínculo automaticamente. O catálogo público continua mostrando disciplinas publicadas. Conteúdo bloqueado é omitido até a conclusão anterior/liberação do módulo.

| Método e rota adicional                            | Acesso                                 | Comportamento                                                             |
| -------------------------------------------------- | -------------------------------------- | ------------------------------------------------------------------------- |
| GET /me/profile; PUT /me/profile                   | Autenticado; PUT com rate limit         | Próprio nome e contato; CPF opcional válido/único                         |
| GET /me/export                                     | Autenticado, rate limit                | Cópia dos próprios dados (LGPD): perfil, matrículas, desempenho, todas as tentativas, certificados e notificações |
| GET /me/performance                                | Autenticado                            | Progresso, nota 0–10 e frequência lançada; ausências são null             |
| GET /academic/users?page=1                         | Equipe                                 | Alunos/professores no escopo do perfil, até 50                            |
| GET /academic/users/{id}/performance               | Equipe com escopo                      | Desempenho do aluno                                                       |
| POST /academic/users/{id}/courses/{course}/records | Equipe com escopo                      | Nota 0–10, frequência opcional 0–100 e justificativa; lançamento auditado |
| GET /teachers/{id}/courses                         | Próprio professor ou coordenação/admin | Disciplinas atribuídas                                                    |
| PUT /teachers/{id}/courses                         | Coordenação/admin                      | Substitui vínculos por courseIds, até 1000                                |
| PUT /lessons/{id}; DELETE /lessons/{id}            | Equipe com escopo                      | Edita atividade ou arquiva preservando histórico                          |
| PUT /modules/{id}                                  | Equipe com escopo                      | Título, posição e availableFrom opcional                                  |
| POST /courses/{id}/restart                         | Aluno matriculado                      | Novo ciclo, sem apagar histórico                                          |
| POST /assessments/{id}/sessions                    | Aluno matriculado e liberado           | Cria/retoma sessão com id, deadline, serverTime e answers salvas; 409 quando as tentativas da avaliação acabaram |
| PUT /assessment-sessions/{id}/answers              | Dono da sessão no prazo                | Salva answers com questionId/optionId                                     |
| GET /announcements                                 | Autenticado                            | Últimos 100 avisos                                                        |
| POST /announcements                                | Coordenação/admin                      | Publica title/content                                                     |
| GET /calendar?from=...&until=...                   | Autenticado                            | Intervalo de até 62 dias, até 200 registros                               |
| POST /calendar                                     | Equipe                                 | Cria title/description/startsAt/endsAt                                    |
| GET /me/certificates                               | Autenticado                            | Certificados próprios                                                     |
| GET /certificates/{id}                             | Público                                | Verificação por UUID, sem CPF/e-mail                                      |
| GET /courses/{id}/forum?page=1                     | Matriculado ou equipe da disciplina    | Até 50 tópicos, do mais recente; ocultos só para a equipe; 403 para quem não participa |
| POST /courses/{id}/forum                           | Matriculado ou equipe da disciplina    | `{title, body}`; 201 `{id}`                                               |
| GET /forum/topics/{id}                             | Matriculado ou equipe da disciplina    | Tópico e mensagens com `mine`, `canEdit`, `canHide`; mensagem oculta sem texto para os demais; 404 se oculto para aluno |
| POST /forum/topics/{id}/posts                      | Matriculado ou equipe da disciplina    | `{body}`; 201 `{id}`; 409 em tópico oculto                                |
| PUT /forum/posts/{id}                              | Autor, até 15 minutos                  | `{body}`; 204; 403 para outra pessoa; 409 depois do prazo                 |
| POST /forum/posts/{id}/hide; POST /forum/topics/{id}/hide | Autor ou equipe da disciplina   | `{reason?}`; 204; motivo obrigatório para a equipe (409 sem ele); nada é apagado |
| GET /courses/{id}/risk?page=1                      | Equipe com vínculo na disciplina       | Até 50 alunos do maior para o menor risco: `points`, `level` (high/medium/low), `reasons`, progresso, dias sem atividade, nota e frequência |
| GET /search?q=                                     | Autenticado                            | `q` de 2 a 80 caracteres (400 fora disso); `{courses, lessons, topics}`, até 8 cada, por título, sem diferenciar maiúsculas e acentos; `%` e `_` são texto comum. Disciplinas publicadas ou gerenciáveis; atividades não arquivadas de disciplinas matriculadas (publicadas) ou gerenciáveis; tópicos do fórum de quem participa, ocultos só para a equipe da disciplina |
| GET /me/notifications?page=1                       | Autenticado                            | `{unread, items}`: 30 por página, mais recentes primeiro; item `{id, kind, title, body, link, targetId, createdAt, read}`; `kind` notice, forum_reply, grade, certificate ou calendar; `link` é a rota da Web |
| POST /me/notifications/read                        | Autenticado                            | `{ids}` (até 100); null ou vazio marca todas; ids de outra conta são ignorados; 204 |

Disciplina recebe `sequential`, `workloadHours`, `color` (violet, indigo, blue, teal, green, amber, rose, slate) e `icon` (book-open, code-xml, database, palette, cpu, cloud, network, brain); módulo novo pode informar `availableFrom`. Avaliações recebem `timeLimitMinutes` (1–180, padrão 30). Veja schemas completos no Swagger e diferenças para o protótipo na [auditoria](08-auditoria-interface-original.md).

As notificações são só internas (sem e-mail ou push) e nascem dos triggers da migração 014: novo aviso e novo evento (todas as contas ativas, menos o autor), resposta no fórum (autor do tópico e quem já respondeu, menos quem respondeu), nota ou frequência lançada e certificado emitido (o próprio aluno). `targetId` traz o tópico, o certificado ou a disciplina (nota); avisos e eventos vêm com null. A visão geral usa a mesma `RiskPolicy` de `/courses/{id}/risk`, sobre os alunos ativos; `averageScore` é a média, por matrícula com nota, do último lançamento da equipe ou, sem ele, da melhor tentativa.

### Exemplos de payload

Autenticação exige `X-EducaTech-Client: native` para aplicativo nativo ou `web` para navegador. O cliente Web recebe refresh em cookie HttpOnly e `refreshToken: null`; o nativo recebe o token no JSON para armazenamento seguro.

```http
POST /api/v1/auth/login
Content-Type: application/json
X-EducaTech-Client: native

{"email":"aluno@example.com","password":"<senha>"}
```

Envie `Authorization: Bearer <accessToken>` nos endpoints protegidos. Não envie cookies do Web para o Mobile.

```json
{
  "title": "Introdução à programação",
  "questions": [
    {
      "prompt": "Qual prática protege o estado de uma entidade?",
      "options": [
        { "text": "Encapsulamento", "correct": true },
        { "text": "Expor todos os atributos", "correct": false }
      ]
    }
  ]
}
```

O exemplo acima é para POST em `/courses/{id}/assessments`, pela equipe. A API aceita 1–50 questões, cada uma com 2–6 alternativas e exatamente uma correta. A interface Web usa cinco alternativas por questão, mantendo a organização sugerida no PIM III.

```json
{
  "operationId": "6d30eb58-bde0-4db0-806b-4b5a8886023c",
  "sessionId": "7bc368a2-7f01-477a-b5bb-d882fc22a30e",
  "answers": [
    {
      "questionId": "50000000-0000-0000-0000-000000000001",
      "optionId": "60000000-0000-0000-0000-000000000002"
    }
  ]
}
```

Esse é o formato de `/assessments/{id}/attempts`. Crie/retome a sessão antes e use seu `id` em `sessionId`. Respostas parciais são aceitas; questões em branco valem zero. Após o prazo, o servidor corrige somente os rascunhos salvos no prazo. Sem `sessionId`, chamadas compatíveis criam/retomam a sessão na submissão. Em timeout, reenvie os mesmos identificadores e respostas; conteúdo conflitante retorna 409. Para nova tentativa, crie outra sessão depois de finalizar a anterior.

```json
{
  "operations": [
    {
      "operationId": "c70d61b8-a54e-4147-a380-90e55be143a4",
      "lessonId": "30000000-0000-0000-0000-000000000001",
      "learningCycle": 1
    }
  ]
}
```

`/sync` retorna `results`, `enrollments` e `serverTime`. Use o `learningCycle` recebido na matrícula/aula (padrão 1 para clientes anteriores). Reiniciar rejeita operações de ciclos antigos. HTTP 200 não significa sucesso de todos os itens: verifique `results[].success`. Cada operação usa sua própria transação. Falhas não confirmadas permanecem na fila do Mobile.

Erros de domínio retornam `application/problem+json`, com status, title e traceId. 400 indica entrada inválida, 401 exige autenticação, 403 indica acesso insuficiente, 404 registro ausente e 409 conflito de regra/integridade. 429 significa limite de requisições; 503 significa indisponibilidade. O middleware de autenticação pode retornar 401/403 sem corpo; os clientes tratam esse caso. Erros internos não devolvem stack trace ao usuário.

## Verificação

```powershell
dotnet build backend/EducaTech.sln --no-restore
npm --prefix tooling ci
npm --prefix tooling test
npm --prefix tooling run test:web
Set-Location mobile
npm ci
npm run typecheck
npx expo install --check
npx expo export --platform android --output-dir dist
```

O teste integrado inicia um PostgreSQL temporário real, migra e verifica bootstrap idempotente, troca para a conta de permissões reduzidas, inicia a API e encerra os processos ao terminar. Dados temporários ficam em `.local`, ignorada pelo Git. Ele usa portas 55432 e 5087; ajuste `TEST_DB_PORT`/`TEST_API_PORT` se necessário. No Windows utiliza Edge instalado; em Linux/CI, execute `npx playwright install --with-deps chromium` dentro de `tooling`. O comando `npm --prefix tooling run test:web` provisiona suas próprias contas de teste. As capturas e os resultados ficam em `.local/test-results`.

O Mobile requer `EXPO_PUBLIC_API_URL` em `mobile/.env`, apontando para uma API alcançável pelo dispositivo. Exportar o bundle não produz APK nem substitui teste em aparelho.

## Publicar no GitHub

```powershell
npm.cmd --prefix tooling run check:repository
git status --short
```

Envie os arquivos pelo Git ou GitHub Desktop, respeitando o `.gitignore`. `.local`, arquivos `.env`, bancos locais, `node_modules`, builds, bundles e resultados de teste não fazem parte do código a publicar; os arquivos `.env.example` são modelos sem credenciais. Em outro computador, execute a instalação acima: o ambiente local e suas credenciais são gerados novamente. Nenhum comando de demonstração faz commit ou push.
