# Tech Spec — EducaTech

> Especificacao tecnica para implementacao
> Companheiro do PRD.md

---

---

## 1. Stack

**Tecnologias:** _nao definido_

---

## Security & Privacy

- Senhas com hash PBKDF2, com salt e 210 mil iterações (já existe).
 - Senha conforme o NIST: tamanho mínimo e bloqueio de senhas comuns ou
   vazadas, sem exigir mistura de tipos de caractere (mudança proposta).
 - Token de acesso de 10 minutos; refresh token de 7 dias, trocado a cada uso,
   com revogação ao detectar reuso (já existe).
 - O refresh token da Web fica em cookie HttpOnly e SameSite Strict; o do
   Mobile, no SecureStore (já existe).
 - Permissões verificadas no servidor por perfil e por vínculo com a disciplina
   (já existe).
 - O gabarito nunca vai para o cliente e a nota é sempre calculada no banco (já
   existe).
 - (novo) Acesso pelo domínio do e-mail só depois da confirmação; tokens de uso
   único com validade curta.
 - (novo) A recuperação de senha responde sempre da mesma forma, para não
   revelar se o e-mail existe.
 - Consultas SQL parametrizadas e conteúdo escapado na tela contra injeção e
   XSS (já existe).
 - (novo) O conteúdo em Markdown das atividades e do fórum passa por
   sanitização.
 - Auditoria por triggers; notas, tentativas e certificados não podem ser
   alterados depois de registrados (já existe).
 - A conta do banco usada pela aplicação não pode alterar a estrutura do banco
   nem a auditoria (já existe).
 - LGPD:
   - CPF e contato são opcionais (já existe).
   - A consulta pública de certificado não mostra CPF nem e-mail (já existe).
   - Dados pessoais não entram nos logs de auditoria (já existe).
   - (novo) Os indicadores de risco ficam visíveis só para a equipe, e a
     política de privacidade explica esse uso.
 - Segredos ficam em variáveis de ambiente e nunca são versionados (já existe).

> **Agent note:** The rules in CLAUDE.md are non-negotiable and override any relaxation suggested here.

---

## Auditoria de Acessibilidade

### Checklist de Acessibilidade (WCAG 2.1 AA)
- [ ] Todos os elementos interativos devem ser acessiveis via teclado (Tab, Enter, Escape)
- [ ] Cor nao pode ser o unico meio de transmitir informacao
- [ ] Todos os inputs de formulario devem ter <label> associado
- [ ] Pagina deve ter um unico <h1> e hierarquia logica de headings
- [ ] Link de pular navegacao no topo da pagina
- [ ] Gestao de foco: prender foco em modais, restaurar ao fechar

---

## Mapa de Workspace — Monorepo

| Pacote | Descricao | Dependencias Internas |
|---|---|---|
| `Levantado das referências entre projetos (.csproj), dos imports e dos arquivos` |  | nenhuma |
| `Docker. Os itens marcados com (novo) são previstos para a próxima versão.` |  | nenhuma |
| `PACOTES` |  | nenhuma |
| `backend/EducaTech.Domain` | entidades, regras e política de nota; não depende | nenhuma |
| `de nenhum outro pacote` |  | nenhuma |
| `backend/EducaTech.Application` | casos de uso, DTOs e interfaces; depende do | nenhuma |
| `Domain` |  | nenhuma |
| `backend/EducaTech.Infrastructure` | repositórios Npgsql, segurança e JWT; | nenhuma |
| `depende do Application` |  | nenhuma |
| `backend/EducaTech.Api` | controllers, Program.cs e migrações; depende do | nenhuma |
| `Infrastructure (e, por ele, de Application e Domain)` |  | nenhuma |
| `frontend` | Web em HTML, CSS e JavaScript, sem pacote npm próprio | nenhuma |
| `mobile (educatech-mobile)` | app Expo/React Native | nenhuma |
| `tooling (educatech-validation)` | scripts de desenvolvimento, testes de | nenhuma |
| `integração, Playwright e verificação do repositório` |  | nenhuma |
| `database` | scripts SQL de 001 a 007, sem pacote | nenhuma |
| `infra/docker` | Dockerfile e Compose | nenhuma |
| `infra/postgres` | init.sh de inicialização do banco | nenhuma |
| `docs` | documentação técnica | nenhuma |
| `.github/workflows` | CI (ci.yml) | nenhuma |
| `MÓDULOS INTERNOS` |  | nenhuma |
| `Domain/Entities.cs` | User, Course, UserRole, GradingPolicy, Guard | nenhuma |
| `Application/Services.cs` | AuthService, LearningService | nenhuma |
| `Application/AcademicService.cs` | perfil, notas, avisos e calendário | nenhuma |
| `Application/Contracts.cs e AcademicContracts.cs` | DTOs e interfaces dos | nenhuma |
| `repositórios` |  | nenhuma |
| `Infrastructure/UserRepository.cs, SessionRepository.cs, LearningRepository.cs,` |  | nenhuma |
| `AcademicRepository.cs` | persistência | nenhuma |
| `Infrastructure/Security.cs` | hash de senha e emissão de tokens | nenhuma |
| `Infrastructure/Database.cs` | conexões e comandos | nenhuma |
| `Api/Controllers` | AuthController, LearningController, AcademicController, | nenhuma |
| `UsersController` |  | nenhuma |
| `Api/DatabaseSetup.cs` | executa as migrações e cria o primeiro administrador | nenhuma |
| `Api/ErrorMiddleware.cs` | respostas de erro no padrão Problem Details | nenhuma |
| `frontend/app.js` | rotas, telas e ações | nenhuma |
| `frontend/academic.js` | componentes e telas de gestão | nenhuma |
| `frontend/api.js` | cliente HTTP e controle de sessão | nenhuma |
| `frontend/main.css`, `tokens.css`, `styles.css`, `screens.css`, `prefs.js` | estilos, tema claro/escuro e preferências de acessibilidade | nenhuma |
| `mobile/App.tsx` | todas as telas do app | nenhuma |
| `mobile/src/api.ts` | cliente HTTP e SecureStore | nenhuma |
| `mobile/src/storage.ts` | cache e fila offline | nenhuma |
| `mobile/src/sync-core.mjs` | lógica pura da fila de sincronização | nenhuma |
| `mobile/src/types.ts` | tipos do contrato da API | nenhuma |
| `tooling/scripts/dev.mjs` | ambiente local com embedded-postgres | nenhuma |
| `tooling/scripts/test-environment.mjs` | banco e API temporários para os testes | nenhuma |
| `tooling/tests/api/integration.mjs` e os demais `*-checks.mjs` | testes da API e do SQL | nenhuma |
| `tooling/tests/web/platform.spec.mjs` | testes de navegador | nenhuma |
| `tooling/tests/unit/sync.test.mjs` | testes da fila do app | nenhuma |
| `DEPENDÊNCIAS CRUZADAS` |  | nenhuma |
| `EducaTech.Api → frontend/**` | copiado para wwwroot no build; a API serve a Web | nenhuma |
| `EducaTech.Api → database/*.sql` | copiados para a pasta Database e executados | nenhuma |
| `pelo DatabaseSetup` |  | nenhuma |
| `frontend → EducaTech.Api` | usa as rotas /api/v1 da mesma origem | nenhuma |
| `mobile → EducaTech.Api` | usa as rotas /api/v1 pelo EXPO_PUBLIC_API_URL | nenhuma |
| `mobile/src/types.ts → Application/Contracts.cs` | contrato espelhado à mão, sem | nenhuma |
| `geração automática` |  | nenhuma |
| `frontend/api.js → Application/Contracts.cs` | contrato espelhado à mão, sem | nenhuma |
| `tipos` |  | nenhuma |
| `tooling/tests/unit/sync.test.mjs → mobile/src/sync-core.mjs` | importa o código | nenhuma |
| `do app diretamente` |  | nenhuma |
| `tooling/scripts/test-environment.mjs → backend/EducaTech.Api` | compila e sobe | nenhuma |
| `a API para testar` |  | nenhuma |
| `tooling/scripts/dev.mjs → backend + database` | sobe a API e o banco local | nenhuma |
| `tooling/scripts/check-repository.mjs → raiz do repositório` | confere os | nenhuma |
| `arquivos que vão para o Git` |  | nenhuma |
| `infra/docker/Dockerfile → backend/, frontend/, database/` | copia os três para | nenhuma |
| `a imagem` |  | nenhuma |
| `infra/docker/compose.yaml → infra/docker/Dockerfile e infra/postgres` | build | nenhuma |
| `pela raiz do repositório` |  | nenhuma |
| `.github/workflows/ci.yml → backend, tooling, mobile` | build e testes de todos | nenhuma |
| `(novo) mobile → design tokens compartilhados com frontend` | mesma fonte de | nenhuma |
| `cores, tipografia e espaçamento` |  | nenhuma |
| `(novo) Infrastructure → provedor de e-mail` | envio de confirmação e de | nenhuma |
| `recuperação de senha` |  | nenhuma |
| `(novo) Api → BackgroundService da outbox` | processa os eventos e as filas | nenhuma |
| `Pontos de atenção` |  | nenhuma |
| `- Os tipos do contrato da API estão copiados à mão no app (types.ts) e na Web` |  | nenhuma |
| `(api.js). Qualquer mudança nos DTOs precisa ser replicada nos dois. Gerar os` |  | nenhuma |
| `tipos a partir do OpenAPI elimina esse risco.` |  | nenhuma |
| `- O teste da fila importa código diretamente de dentro de mobile/src. Mover ou` |  | nenhuma |
| `renomear sync-core.mjs quebra os testes do tooling.` |  | nenhuma |
| `- A Web não tem build próprio: ela é publicada junto com a API, então qualquer` |  | nenhuma |
| `mudança no frontend exige um novo deploy da API.` |  | nenhuma |

### Regras de Workspace
- Mudancas em pacote compartilhado devem rodar testes em todos os dependentes
- Cada pacote deve ter seu proprio README e script de build
- Bumps de versao seguem o grafo de dependencias — pacotes folha primeiro
- Nunca importe de outro pacote via caminho relativo — sempre use o alias do workspace

---

## Roles & Permissions

ALUNO
 - Cria a própria conta e edita seus dados pessoais.
 - Navega pelo catálogo e se matricula em disciplinas.
 - Lê as atividades e marca como concluídas, em sequência, inclusive offline no app.
 - Reinicia uma disciplina; o histórico é mantido.
 - Faz avaliações com tempo, salvando as respostas durante a prova, e vê a nota.
 - Consulta desempenho, notas, frequência, medalhas e certificados.
 - Vê calendário e avisos.

 PROFESSOR
 - Cria disciplinas; quem cria fica vinculado automaticamente.
 - Nas disciplinas a que está vinculado:
   - cria, edita e arquiva atividades;
   - edita unidades;
   - cria avaliações.
 - Vê os alunos das suas disciplinas e lança notas e frequência, com justificativa obrigatória.
 - Cria eventos no calendário.
 - Vê relatórios das suas disciplinas e exporta em CSV.

 COORDENADOR
 - Faz tudo o que o professor faz, em todas as disciplinas.
 - Vê todos os alunos e professores.
 - Atribui disciplinas aos professores.
 - Publica avisos.

 ADMINISTRADOR
 - Faz tudo o que o coordenador faz.
 - Lista todos os usuários do sistema.
 - Muda o perfil de qualquer usuário (promove ou rebaixa) e ativa ou desativa contas.

 O nível de acesso é cumulativo: cada perfil acima do aluno inclui as permissões do anterior. As
 ações de estudar (matricular-se, concluir atividades e fazer avaliações) são exclusivas do aluno.

---

## Modelo de Dados

ALTERADAS

 1. users: novos campos de e-mail confirmado e status pendente; o perfil passa
    a ser definido pelo domínio do e-mail no cadastro.
 2. User (domínio, Entities.cs): o perfil passa a ser definido pela política de
    e-mail, com o estado de confirmação.
 3. assessments: quantidade de questões sorteadas, opção de embaralhar
    alternativas e possibilidade de edição (título e duração).
 4. questions: versão, arquivamento, data de atualização e explicação da
    resposta correta.
 5. question_options: amarradas à versão da questão; nenhuma é apagada depois
    de ter sido usada.
 6. assessment_sessions: guardam o conjunto de questões sorteado na sessão.
 7. assessment_drafts: só aceitam respostas das questões sorteadas na sessão.
 8. lesson_progress: permite desfazer a conclusão no ciclo atual, se a regra
    for aprovada.
 9. sync_operations: passam a registrar também a operação de desfazer, mantendo
    a idempotência.
 10. courses: cor e ícone gravados no banco, em vez de calculados a partir do
     identificador.
 11. lessons: conteúdo com formatação (Markdown) e endpoint próprio para a tela
     da atividade.

 NOVAS

 12. email_domains: domínios aceitos e o perfil padrão de cada um.
 13. EmailAccessPolicy (domínio): regra que define o perfil a partir do
     domínio.
 14. email_tokens: tokens de uso único para confirmar o e-mail e recuperar a
     senha, com validade.
 15. assessment_session_questions: questões sorteadas em cada sessão de
     avaliação, com a ordem.
 16. forum_topics: tópicos do fórum por disciplina.
 17. forum_posts: respostas dentro de cada tópico.
 18. student_risk_indicators: indicadores calculados de risco de abandono ou de
     reprovação por aluno e disciplina, para a parte de análise de dados.
 19. design_tokens (Web e Mobile): arquivo compartilhado de cores, tipografia e
     espaçamento do novo visual.
 20. LessonScreen e AssessmentScreen (Mobile): novas telas na navegação em
     pilha do app.

 Precisam ser atualizados junto com as tabelas acima:
 - as procedures fn_start_assessment e sp_submit_timed_assessment, porque a
   correção passa a contar só as questões sorteadas;
 - a nova migração 008;
 - os DTOs de LessonDto, AssessmentDto e QuestionDto.

> **Para o agente:** Esse modelo e o ponto de partida. Antes de criar migrations, gerar entidades como tipos TypeScript / schemas Zod / modelos do ORM. Manter consistencia entre camadas.

### Diagrama Entidade-Relacionamento (auto-gerado)

```mermaid
erDiagram
    ALTERADAS {
        int id
    }
    E {
        string mail
        string com_o_estado_de_confirma_o
    }
    NOVAS {
        int id
    }
```

---

## API Contract / Rotas

Todas as rotas usam o prefixo /api/v1. As marcadas com (novo) são propostas
 para a próxima versão e ainda não existem.

 AUTENTICAÇÃO

 Como funciona hoje
 - Token de acesso: JWT no cabeçalho "Authorization: Bearer <token>", válido
   por 10 minutos.
 - Renovação na Web: o refresh token fica no cookie HttpOnly
   "educatech.refresh", com SameSite Strict.
 - Renovação no Mobile: o refresh token vai no corpo da requisição e é guardado
   no SecureStore. Dura 7 dias e é trocado a cada uso.
 - Rotas /auth/*: exigem o cabeçalho "X-EducaTech-Client: web" ou "native",
   aceitam só a mesma origem e têm limite de 10 requisições por minuto.
 - Campos desconhecidos no JSON são rejeitados.
 - Erros seguem o padrão Problem Details.

 Níveis de acesso usados abaixo
 - Público: sem login.
 - Logado: qualquer usuário autenticado.
 - Aluno: somente perfil aluno.
 - Equipe: professor, coordenador ou administrador.
 - Coord/Admin: coordenador ou administrador.
 - Admin: somente administrador.

 ROTAS DE AUTENTICAÇÃO

 POST /auth/register (Público)
   envia: { name, email, password, profile? }
   recebe: { accessToken, refreshToken?, expiresAt, user }
   (novo) O perfil é definido pelo domínio do e-mail; contas institucionais
 ficam pendentes até a confirmação.

 POST /auth/login (Público)
   envia: { email, password }
   recebe: o mesmo do cadastro

 POST /auth/refresh (Público)
   envia: { refreshToken } no Mobile, ou o cookie na Web
   recebe: uma nova sessão

 POST /auth/logout (Público)
   envia: { refreshToken } ou o cookie
   recebe: 204

 GET /auth/me (Logado)
   recebe: { id, name, email, role, active }

 (novo) POST /auth/confirm-email (Público)
   envia: { token }
   recebe: 204

 (novo) POST /auth/password-reset (Público)
   envia: { email }
   recebe: 202 (sempre a mesma resposta, para não revelar se o e-mail existe)

 (novo) POST /auth/password-reset/confirm (Público)
   envia: { token, password }
   recebe: 204

 PERFIL

 GET /me/profile (Logado)
   recebe: { name, email, role, registrationNumber, cpf, phone, address, city,
 state, postalCode }

 PUT /me/profile (Logado)
   envia: { name, cpf?, phone?, address?, city?, state?, postalCode? }
   recebe: 204

 GET /me/performance (Logado)
   recebe: [{ courseId, courseTitle, progress, grade, attendance,
 completedLessons, totalLessons }]

 GET /me/certificates (Logado)
   recebe: [{ id, studentName, courseTitle, workloadHours, issuedAt }]

 GET /certificates/{id} (Público)
   recebe: o certificado, sem CPF nem e-mail

 DISCIPLINAS E ATIVIDADES

 GET /courses?page= (Público)
   recebe: [{ id, title, description, published, lessonCount, sequential,
 workloadHours, canManage }]

 POST /courses e PUT /courses/{id} (Equipe)
   envia: { title, description, published, sequential, workloadHours, color?, icon? }
   (V1.5) color e icon vêm de listas fixas (8 cores, 8 ícones); ausentes: violet/book-open ao criar,
   valor atual ao editar
   recebe: { id } ou 204

 GET /courses/{id}/lessons (Logado)
   recebe: [{ id, moduleId, moduleTitle, title, content, position, completed,
 available, availableFrom }]

 POST /courses/{id}/lessons (Equipe)
   envia: { moduleId?, moduleTitle, title, content, position, availableFrom? }
   recebe: { id }

 PUT /lessons/{id} (Equipe)
   envia: o mesmo de criar atividade
   recebe: 204

 DELETE /lessons/{id} (Equipe)
   arquiva a atividade
   recebe: 204

 PUT /modules/{id} (Equipe)
   envia: { title, position, availableFrom? }
   recebe: 204

 (novo) GET /lessons/{id} (Logado)
   recebe: a atividade completa, com { previousId, nextId }

 POST /courses/{id}/enrollments (Aluno)
   recebe: 204

 GET /me/enrollments (Logado)
   recebe: [{ courseId, courseTitle, totalLessons, completedLessons, progress,
 learningCycle }]

 POST /sync (Aluno)
   envia: { operations: [{ operationId, lessonId, learningCycle }] }
   recebe: { results, enrollments, serverTime }

 (novo) DELETE /lessons/{id}/completion (Aluno)
   desfaz a conclusão, se a regra for aprovada
   recebe: 204

 POST /courses/{id}/restart (Aluno)
   recebe: 204

 AVALIAÇÕES

 GET /courses/{id}/assessments (Logado)
   recebe: [{ id, title, questions, available }]

 POST /courses/{id}/assessments (Equipe)
   envia: { title, timeLimitMinutes, questions: [{ prompt, options: [{ text,
 correct }] }] }
   recebe: { id }
   (novo) aceita também { drawCount, shuffleOptions }

 GET /assessments/{id} (Logado)
   recebe: { id, courseId, title, timeLimitMinutes, questions: [{ id, prompt,
 options: [{ id, text }] }] }
   O gabarito nunca é enviado. (novo) O aluno recebe só as questões sorteadas
 na sessão dele.

 POST /assessments/{id}/sessions (Aluno)
   recebe: { id, deadline, serverTime, answers }

 PUT /assessment-sessions/{id}/answers (Aluno)
   envia: { answers: [{ questionId, optionId }] }
   recebe: 204

 POST /assessments/{id}/attempts (Aluno)
   envia: { operationId, sessionId, answers }
   recebe: { id, score, submittedAt, passed }

 GET /me/attempts (Logado)
   recebe: o histórico de tentativas

 (novo) PUT /assessments/{id} (Equipe)
   envia: { title, timeLimitMinutes, drawCount, shuffleOptions }
   recebe: 204

 (novo) GET /assessments/{id}/questions (Equipe)
   recebe: o banco de questões, com o gabarito

 (novo) POST /assessments/{id}/questions (Equipe)
   envia: { prompt, explanation?, options: [{ text, correct }] }
   recebe: { id }

 (novo) PUT /questions/{id} (Equipe)
   envia: o mesmo de criar questão; gera uma nova versão
   recebe: 204

 (novo) DELETE /questions/{id} (Equipe)
   arquiva a questão
   recebe: 204

 GESTÃO ACADÊMICA

 GET /academic/users?page= (Equipe; o professor só vê alunos das suas
 disciplinas)
   recebe: [{ id, name, email, role, registrationNumber }]

 GET /academic/users/{id}/performance (Equipe)
   recebe: o desempenho do aluno

 POST /academic/users/{id}/courses/{course}/records (Equipe)
   envia: { grade, attendance?, reason }
   recebe: 204

 GET /teachers/{id}/courses (Equipe)
   recebe: [ids das disciplinas]

 PUT /teachers/{id}/courses (Coord/Admin)
   envia: { courseIds }
   recebe: 204

 GET /reports/courses?page= (Equipe)
   recebe: [{ courseId, courseTitle, students, averageProgress, averageScore }]

 (novo) GET /reports/risk?courseId= (Equipe)
   recebe: [{ studentId, name, riskLevel, factors }]

 (V1.5) GET /reports/overview (Equipe; professor só vê as disciplinas vinculadas)
   recebe: { students, enrollments, averageProgress, averageScore, risk { high, medium, low },
             completionsByWeek [{ weekStart, count }] (8 semanas), coursesAtRisk [{ courseId,
             courseTitle, high, medium }] }

 (V1.5) GET /search?q= (Logado; q de 2 a 80 caracteres)
   recebe: { courses [{ id, title, color, icon }], lessons [{ id, courseId, courseTitle, title }],
             topics [{ id, courseId, courseTitle, title }] } (até 8 de cada, só o que a pessoa pode ver)

 (V1.5) GET /me/notifications?page= (Logado)
   recebe: { unread, items [{ id, kind, title, body, link, targetId, createdAt, read }] }
   kind: notice | forum_reply | grade | certificate | calendar (gerados por triggers no banco)

 (V1.5) POST /me/notifications/read (Logado)
   envia: { ids } (até 100; null marca todas)
   recebe: 204

 COMUNICAÇÃO

 GET /announcements (Logado)
   recebe: [{ id, title, content, authorName, createdAt }]

 POST /announcements (Coord/Admin)
   envia: { title, content }
   recebe: 201

 GET /calendar?from=&until= (Logado; período de até 62 dias)
   recebe: [{ id, title, description, startsAt, endsAt }]

 POST /calendar (Equipe)
   envia: { title, description, startsAt, endsAt }
   recebe: 201

 (novo) GET /courses/{id}/forum (Logado e matriculado, ou equipe)
   recebe: a lista de tópicos

 (novo) POST /courses/{id}/forum (Logado)
   envia: { title, content }
   recebe: { id }

 (novo) GET /forum/{topicId}/posts (Logado)
   recebe: as respostas do tópico

 (novo) POST /forum/{topicId}/posts (Logado)
   envia: { content }
   recebe: { id }

 USUÁRIOS

 GET /users?page= (Admin)
   recebe: [{ id, name, email, role, active }]

 PUT /users/{id}/access (Admin)
   envia: { role, active }
   recebe: 204
   Também invalida as sessões anteriores do usuário.

 (novo) GET /admin/email-domains e PUT /admin/email-domains (Admin)
   envia (no PUT): [{ domain, role }]
   recebe: a lista de domínios configurados

> **Nota para o agente:** Estes sao os endpoints planejados. Implemente conforme definido — nao adicione, remova ou altere rotas sem aprovacao.

---

## Milestones

### M1 — ACESSO E FLUXO DE ESTUDO (hoje, 08/11/2026, até o fim do dia.)
**Entrega:** - Perfil definido pelo domínio do e-mail, sem os seletores de tipo de acesso e
   cargo.
 - Contas institucionais pendentes até o administrador aprovar.
 - Tela própria para cada atividade, com anterior, próxima e "Marcar como
   feita".
 - Desfazer conclusão, permitido só antes de o certificado ser emitido.
 - Navegação dentro da barra do topo, com a logo à esquerda e o menu lateral só
   em telas estreitas.

 Pronto quando:
 - Um aluno se cadastra e entra direto.
 - Um e-mail institucional fica pendente até a aprovação.
 - A atividade abre em tela própria, marcar como feita libera a próxima e
   desfazer é bloqueado quando já existe certificado.
 - A navegação funciona no desktop e em largura de celular.
 - Os testes atualizados passam.
**Criterios de aceite:**
- [ ] Implementation complete
- [ ] Tests passing
- [ ] Code reviewed
- [ ] Deployed to staging
**Branch:** `feature/m1-acesso-e-fluxo-de-estudo`
**Registro da entrega (08/11/2026):**
- Migração `008_access_and_study_flow.sql` (o banco de questões fica para a 009, no M2).
- Implementado: perfil pelo domínio (`email_domains`, `GET/PUT /admin/email-domains`), conta de
  professor pendente (`POST /auth/register` responde 202 e o login responde 403 até a aprovação),
  política de senha com 15 caracteres e lista local de senhas comuns, `GET /lessons/{id}`,
  `DELETE /lessons/{id}/completion`, tela própria da atividade na Web, navegação na barra do topo e
  aprovação/domínios na tela Usuários.
- Decisões: e-mails fora dos domínios entram como aluno; desfazer só antes do certificado e, em
  disciplina sequencial, só a última concluída. Divergências registradas em
  `docs/06-rastreabilidade-pim.md`.
- Pendente para o M2: tela de atividade e desfazer no app (com a fila offline), confirmação de e-mail.
  Não implementado: `GET /features` e as flags de lançamento (rota fora do contrato aprovado).

### M2 — AVALIAÇÕES COM BANCO DE QUESTÕES E APP (09/11/2026)
**Entrega:** - Backup do banco local em .local/backups antes da migração.
 - Migração 008: versionamento e arquivamento de questões, sorteio por sessão e
   correção que conta só as questões sorteadas.
 - Rotas e tela da equipe para criar, editar, arquivar e configurar o sorteio.
 - Resultado da avaliação com a resposta correta.
 - No app: navegação em pilha, tela de atividade, avaliação com questões
   sorteadas e desfazer conclusão pela fila offline.
 - Confirmação de e-mail e recuperação de senha com o servidor de e-mail de
   teste local.

 Pronto quando:
 - Com 10 questões e sorteio de 5, dois alunos recebem conjuntos diferentes.
 - Editar uma questão não altera notas antigas.
 - Envio repetido não duplica a tentativa.
 - Sorteio maior que o banco é recusado.
 - O fluxo de estudo e de avaliação funciona no app, com typecheck e exportação
   sem erros.
 - O cadastro é confirmado pelo link, e o link expirado ou já usado é recusado.
 - A migração roda no banco local sem perder dados.
**Criterios de aceite:**
- [ ] Implementation complete
- [ ] Tests passing
- [ ] Code reviewed
- [ ] Deployed to staging
**Branch:** `feature/m2-avalia-es-com-banco-de-quest-es-e-app`
**Registro da entrega (08/11/2026):**
- Backup do banco local em `.local/backups/before-m2-20261108-185156` (cópia a frio; o banco estava na versão 8). A 009 foi ensaiada numa cópia desse backup: dados preservados e sessão aberta passando a usar todas as questões.
- Migração `009_question_bank_and_email.sql` (o banco de questões ficou na 009 porque a 008 foi usada no M1).
- Implementado: banco de questões com versionamento, arquivamento e configuração do sorteio; sorteio por sessão no servidor; correção só das sorteadas; correção comentada após o envio; confirmação de e-mail, reenvio e recuperação de senha com fila no PostgreSQL e `System.Net.Mail` (SMTP/Mailpit ou `.eml`); `/sync` com `kind: "undo"`.
- App: React Navigation (`@react-navigation/native` 7.5.1, `native-stack` 7.21.0, `react-native-screens` ~4.30.1).
- Decisões e divergências registradas em `docs/06-rastreabilidade-pim.md`.

### M3 — NOVO VISUAL, REQUISITOS DO PIM III E ENTREGA (10/11)
**Entrega:** - Tema novo na Web e no app a partir dos designs, que precisam chegar até
   09/11. Sem eles, uso um tema próprio baseado no protótipo do PIM III.
 - Tokens compartilhados e ícones vetoriais.
 - Revisão de contraste AA, teclado e leitor de tela.
 - Requisitos do PIM III em versão simples:
   - fórum por disciplina;
   - indicadores de risco de abandono ou de reprovação no painel da equipe;
   - recurso de LIBRAS (VLibras ou vídeos locais, conforme a decisão sobre a
     internet).
 - Telas do app que faltam: calendário, avisos, certificados e desempenho.
 - Documentação em docs/ atualizada.
 - Ensaio no laptop, feito por vocês: dados de demonstração, teste com o Wi-Fi
   desligado e app no celular ou emulador.

 Pronto quando:
 - Todas as telas estão no tema novo sem perder funcionalidades.
 - Fórum, indicadores e LIBRAS funcionam com teste próprio.
 - A suíte completa passa.
 - O ensaio é concluído sem erros.
 - O backup final do banco é gerado. Essa é a versão de entrega.
**Criterios de aceite:**
- [ ] Implementation complete
- [ ] Tests passing
- [ ] Code reviewed
- [ ] Deployed to staging
**Branch:** `feature/m3-novo-visual-requisitos-do-pim-iii-e-entrega`

### Regras para o agente
- **Um milestone por vez.** Nao comece o proximo antes de validar o atual.
- **Cada milestone entrega:** software funcionando, testado e deployavel.
- **Ao completar um milestone:** rodar typecheck + testes, atualizar README se relevante, parar para revisao humana.

---

## Integracoes Externas

Já existem
 - Web e API: chamadas em JSON para /api/v1. A Web é servida pela própria API,
   então não há CORS.
 - App e API: as mesmas rotas da Web. O endereço da API vem de
   EXPO_PUBLIC_API_URL e o app se identifica com X-EducaTech-Client: native.
 - API e PostgreSQL: via Npgsql, com procedures e funções. As migrações
   (database/*.sql) rodam na inicialização.
 - App e armazenamento local: sessão no SecureStore; cache e fila offline no
   AsyncStorage.
 - CI no GitHub Actions: build do .NET, testes da API e da Web, typecheck e
   exportação do app.

 Novas
 - (novo) API e serviço de e-mail, por SMTP ou provedor transacional:
   confirmação de cadastro e recuperação de senha. Exige credenciais em
   variáveis de ambiente e remetente com SPF/DKIM configurados.
 - (novo) Web e VLibras: script oficial do governo para tradução em LIBRAS, que
   atende o requisito de acessibilidade do PIM III.
 - (novo) Análise de dados: rotina que calcula os indicadores de risco a partir
   do banco. Pode rodar na própria API (ML.NET ou regra estatística) ou em um
   script agendado; o resultado vai para a tabela student_risk_indicators.
 - (novo) Vídeos nas atividades: incorporados por link (YouTube ou Vimeo)
   dentro do conteúdo em Markdown, sem hospedagem própria.
 - (novo) Nuvem, só no plano: registro de imagens de container, PostgreSQL
   gerenciado, serviço de containers e monitoramento.

> **Para cada integracao:** documentar variaveis de ambiente necessarias em `.env.example` e listar no `README.md`.

---

## Requisitos Nao-Funcionais

### Performance

- Público previsto: uma instituição, com até cerca de 5 mil alunos cadastrados
   e 500 usuários ao mesmo tempo em pico de avaliação (meta).
 - Tempo de resposta da API: 95% das requisições abaixo de 300 ms; envio de
   avaliação abaixo de 1 s (meta).
 - Carregamento inicial da Web abaixo de 3 s em conexão 4G (meta).
 - Listas paginadas com no máximo 50 itens por página (já existe).
 - Corpo de requisição limitado a 512 KiB e limite geral de requisições por IP
   (já existe).
 - Consultas com índices nas buscas principais; relatórios agregados direto no
   banco (já existe).
 - A API não guarda estado em memória entre requisições, então pode ter várias
   instâncias atrás de um balanceador. Nesse cenário, o rate limit precisa ir
   para o gateway.
 - O app continua funcionando offline para leitura e conclusão de atividades;
   as avaliações exigem conexão (já existe).
 - (novo) O sorteio de questões e a correção acontecem em uma única transação
   no banco, sem consultas extras por questão.

### Acessibilidade e i18n

Meta de conformidade com o WCAG 2.2, nível AA, na Web e no Mobile.  - Contraste mínimo de 4,5:1 no texto, incluindo o novo tema escuro ou    tecnológico.  - Navegação completa pelo teclado, com foco visível e link "Pular para o    conteúdo" (já existe).  - Rótulos e papéis acessíveis para leitores de tela (NVDA, TalkBack e    VoiceOver), mensagens de erro anunciadas e diálogos acessíveis (já existe).  - Ícones sempre acompanhados de texto ou rótulo acessível, sem depender só de    cor ou de emoji.  - Áreas de toque de pelo menos 44x44 pontos no Mobile.  - Respeitar o tamanho de fonte do sistema e a preferência por movimento    reduzido.  - Recurso de LIBRAS (requisito do PIM III): integração com o VLibras na Web ou    vídeos em LIBRAS nos conteúdos principais.  - Idioma: português do Brasil (pt-BR) como único idioma desta versão.  - Os textos da interface ficam centralizados em arquivos de tradução, para    permitir outros idiomas no futuro sem mudar o código.  - Datas, horários e números formatados com o padrão do navegador ou do    aparelho (hoje fixo em pt-BR).  - Horários guardados em UTC no servidor e exibidos no fuso do usuário (já existe).

---

## Compliance — Requisitos Tecnicos

### LGPD — Implementacao tecnica
- Criptografia em transito (TLS 1.2+) e em repouso para dados pessoais
- Logs de acesso a dados pessoais com retencao auditavel
- Endpoint DELETE /api/users/:id/data para DSAR
- Soft-delete com expurgo automatico apos periodo legal
- Consentimento armazenado com timestamp e versao da politica

### Auditoria & Monitoramento
- Logs de acesso a dados regulados com retencao conforme framework
- Alertas automaticos para acessos anomalos
- Revisao trimestral de compliance
- Documentacao de evidencias para auditoria

---

## Estrutura de Projeto Recomendada

```
├── src/
│   ├── components/       # Componentes de UI (se frontend)
│   ├── lib/              # Logica de negocio core
│   ├── services/         # Integracoes externas
│   ├── types/            # Definicoes de tipos
│   └── utils/            # Funcoes utilitarias
├── tests/                # Arquivos de teste
├── docs/                 # PRD.md, TECH-SPEC.md, ADRs
└── .env.example          # Template de variaveis de ambiente
```

### Convencoes de Nomenclatura

| Tipo | Convencao | Exemplo |
|------|-----------|---------|
| Componentes | PascalCase | `UserProfile.tsx` |
| Funcoes/hooks | camelCase | `useAuth.ts`, `formatDate.ts` |
| Tipos/interfaces | PascalCase | `UserRole.ts` |
| Constantes | UPPER_SNAKE_CASE | `MAX_RETRIES` |
| Arquivos | kebab-case | `user-profile.ts` |
| Tabelas DB | snake_case | `user_profiles` |
| CSS classes | kebab-case | `.user-card` |
| Vars de ambiente | UPPER_SNAKE_CASE | `DATABASE_URL` |

---

## Estrategia de Banco de Dados

### Modelo de Dados
ALTERADAS

 1. users: novos campos de e-mail confirmado e status pendente; o perfil passa
    a ser definido pelo domínio do e-mail no cadastro.
 2. User (domínio, Entities.cs): o perfil passa a ser definido pela política de
    e-mail, com o estado de confirmação.
 3. assessments: quantidade de questões sorteadas, opção de embaralhar
    alternativas e possibilidade de edição (título e duração).
 4. questions: versão, arquivamento, data de atualização e explicação da
    resposta correta.
 5. question_options: amarradas à versão da questão; nenhuma é apagada depois
    de ter sido usada.
 6. assessment_sessions: guardam o conjunto de questões sorteado na sessão.
 7. assessment_drafts: só aceitam respostas das questões sorteadas na sessão.
 8. lesson_progress: permite desfazer a conclusão no ciclo atual, se a regra
    for aprovada.
 9. sync_operations: passam a registrar também a operação de desfazer, mantendo
    a idempotência.
 10. courses: cor e ícone gravados no banco, em vez de calculados a partir do
     identificador.
 11. lessons: conteúdo com formatação (Markdown) e endpoint próprio para a tela
     da atividade.

 NOVAS

 12. email_domains: domínios aceitos e o perfil padrão de cada um.
 13. EmailAccessPolicy (domínio): regra que define o perfil a partir do
     domínio.
 14. email_tokens: tokens de uso único para confirmar o e-mail e recuperar a
     senha, com validade.
 15. assessment_session_questions: questões sorteadas em cada sessão de
     avaliação, com a ordem.
 16. forum_topics: tópicos do fórum por disciplina.
 17. forum_posts: respostas dentro de cada tópico.
 18. student_risk_indicators: indicadores calculados de risco de abandono ou de
     reprovação por aluno e disciplina, para a parte de análise de dados.
 19. design_tokens (Web e Mobile): arquivo compartilhado de cores, tipografia e
     espaçamento do novo visual.
 20. LessonScreen e AssessmentScreen (Mobile): novas telas na navegação em
     pilha do app.

 Precisam ser atualizados junto com as tabelas acima:
 - as procedures fn_start_assessment e sp_submit_timed_assessment, porque a
   correção passa a contar só as questões sorteadas;
 - a nova migração 008;
 - os DTOs de LessonDto, AssessmentDto e QuestionDto.

### Estrategia de Migrations
- Toda mudanca de schema DEVE ser uma migration — nunca modificar o banco diretamente
- Toda migration DEVE ser reversivel (incluir up + down)
- Nomenclatura de migrations: `YYYYMMDDHHMMSS_descriptive_name`
- Nunca modifique uma migration que ja foi aplicada — crie uma nova
- Teste migrations em uma copia dos dados de producao antes de deployar

### Dados de Seed
- Criar script de seed para ambiente de desenvolvimento com dados de teste realistas
- Seed deve ser idempotente (seguro rodar multiplas vezes)
- Incluir no minimo: 1 usuario admin, 2-3 usuarios regulares, dados de exemplo para toda entidade

### Padroes de Query
- Sempre usar queries parametrizadas ou ORM — nunca interpolar input do usuario
- Adicionar indices para colunas usadas em clausulas WHERE, JOIN e ORDER BY
- Usar paginacao para todos os endpoints de listagem (cursor-based preferido para datasets grandes)
- Implementar soft delete para entidades voltadas ao usuario (adicionar coluna `deleted_at`)
- Toda query que toca dados de usuario DEVE filtrar por tenant/org_id

---

## Ambiente e Deploy

**Deploy:** Localmente, em ambientes com Windows OS.

### Variaveis de ambiente
Geradas automaticamente pelo script de desenvolvimento
 (tooling/scripts/dev.mjs)
 - ASPNETCORE_ENVIRONMENT=Development: libera o cookie sem HTTPS e ativa o
   Swagger.
 - ConnectionStrings__Database: conexão com o banco local, usando a conta
   educatech_app.
 - Jwt__Key: chave aleatória gerada no laptop.
 - Bootstrap__Email e Bootstrap__Password: administrador inicial, usados só na
   primeira execução.
 - Todas as credenciais ficam em .local/development.json, fora do Git.

 Ajustáveis pelo usuário
 - DEV_API_PORT (padrão 5080) e DEV_DB_PORT (padrão 55433): trocar se a porta
   estiver em uso.
 - ASPNETCORE_URLS: hoje é http://localhost:5080. Para o celular acessar,
   precisa ser http://0.0.0.0:5080 (ajuste pendente).
 - AllowedHosts: incluir o IP do laptop na rede do roteador do celular (ajuste
   pendente).

 App (mobile/.env)
 - EXPO_PUBLIC_API_URL: http://IP-DO-LAPTOP:5080/api/v1 no celular, ou
   http://10.0.2.2:5080/api/v1 no emulador. Em modo de desenvolvimento, http é
   aceito.

 Previstas para a próxima versão
 - Email__SmtpHost, Email__SmtpPort, Email__User, Email__Password e
   Email__From. Como a apresentação é offline, use um servidor de e-mail de
   teste local (por exemplo, smtp4dev ou Mailpit) para mostrar a confirmação de
   cadastro e a recuperação de senha sem precisar de internet.
 - Institution__StaffDomains e Institution__StudentDomains: domínios fictícios
   da instituição para a demonstração.

 Fora de uso nesta configuração
 - As variáveis do Docker Compose (POSTGRES_PASSWORD, APP_DB_PASSWORD, JWT_KEY,
   BOOTSTRAP_*) continuam documentadas para o plano de nuvem, mas não são
   usadas no laptop.
 - ReverseProxy__KnownProxy não é necessária, porque não há proxy nem túnel.

### CI/CD
CI (continua igual, no GitHub Actions, a cada push e pull request)
 1. Build do .NET.
 2. Verificação do repositório.
 3. Testes da fila do app.
 4. Testes de integração da API e do SQL.
 5. Testes de navegador com Playwright.
 6. Typecheck e exportação do app.
 7. Build da imagem Docker.
 Serve como garantia de que a versão levada ao laptop está correta.

 Entrega no laptop (substitui o CD)
 1. Conferir que o CI está verde na branch main.
 2. No laptop: git pull da main e npm.cmd --prefix tooling ci.
 3. Fazer backup do banco atual em .local/backups.
 4. Rodar npm.cmd --prefix tooling run dev. A API aplica sozinha as migrações
    novas, sem apagar dados.
 5. Rodar npm.cmd --prefix tooling run test:web para validar o sistema no
    laptop.
 6. Restaurar ou conferir os dados de demonstração.
 7. Gerar o backup final, que serve de ponto de restauração no dia.

 Plano de contingência no dia
 - Se o banco der problema, restaurar o backup final.
 - Se o laptop falhar, usar o desktop com o mesmo procedimento.
 - Se o app não conectar, mostrar o app no emulador do laptop ou a Web em
   largura de celular.

 Requisitos do laptop
 - SDK .NET 8, Node.js 24 e Git.
 - Internet só na primeira instalação.
 - Portas 5080 e 55433 livres.
 - Pasta do projeto fora do OneDrive.
 - Liberação no Firewall do Windows apenas se o celular for usado.

---

## Criterios de Aceite

### Criterios de aceite
- Comportamento implementado conforme o pedido, na Web e no app quando a
   funcionalidade é do aluno.
 - Permissões verificadas no servidor.
 - Testes da regra escritos e passando: dotnet build, npm --prefix tooling
   test, test:web e typecheck do app sem erros.
 - Mudanças de banco em migração nova, aplicada sem perder dados existentes.
 - Funcionalidades do PIM III continuam funcionando.
 - Acessibilidade conferida: teclado, foco, rótulos e contraste.
 - Contrato da API atualizado na Web e no app.
 - Sistema rodando localmente sem internet.
 - Documentação técnica em docs/ atualizada.
 - Nenhum segredo versionado.
 - Limitações e pendências registradas.

### Definition of Done
- M0, insumos: designs recebidos e as dúvidas da lista 2 respondidas e
   registradas.
 - M1, visual e navegação da Web: tema novo aplicado em todas as telas,
   navegação dentro da barra do topo, layout responsivo, testes de navegador
   atualizados e passando, contraste AA.
 - M2, tela de atividade: rota e endpoint próprios, anterior e próxima,
   bloqueio respeitado e botão "Marcar como feita" funcionando.
 - M3, desfazer conclusão (se aprovado): regra com o certificado, idempotência
   e fila offline testadas.
 - M4, banco de questões: CRUD com versionamento, sorteio por sessão, correção
   usando só as questões sorteadas, notas antigas inalteradas e casos-limite
   testados.
 - M5, acesso por e-mail: perfil pelo domínio, confirmação, recuperação de
   senha, seletores removidos da tela e testes de segurança passando.
 - M6, Mobile: navegação em pilha, visual novo, todas as telas do aluno,
   typecheck e exportação funcionando, testado no celular ou no emulador.
 - M7, consolidação: suíte completa verde, documentação atualizada, ensaio
   feito no laptop e backup final do banco gerado.

---

## Estrategia de Implementacao (fatias verticais)

Implementar feature por feature em fatias completas (DB → backend → UI → testes), na ordem de prioridade da lista MoSCoW do PRD.

### Regras para o agente
- **Uma fatia por vez.** Nao comece a proxima antes de validar a atual.
- **Cada fatia entrega:** migration/schema, domain logic, endpoint/server action, UI component, and minimal test.
- **Ao terminar uma fatia:** rodar typecheck + tests, atualizar README se relevante, parar para revisao humana.
- **Se uma fatia levar > 4 horas:** esta grande demais — quebre em sub-fatias antes de continuar.
- **Sem codigo morto:** toda linha de codigo deve ser alcancavel e testada. Remova imports, variaveis e funcoes nao utilizados.

### Ordem de operacoes por fatia
1. **Schema/types** — definir o modelo de dados desta fatia
2. **Migration** — criar e rodar a migration
3. **Domain logic** — funcoes puras com regras de negocio (testaveis em isolamento)
4. **Data access** — camada de repository/query
5. **API/endpoint** — route handler, server action, ou GraphQL resolver
6. **UI component** — com todos os estados (loading, vazio, erro, sucesso)
7. **Tests** — unitario para logica de dominio, integracao para acesso a dados, componente para UI
8. **Commit** — um commit por fatia completa

### Regras Especificas para Evolucao
- **Nunca quebre funcionalidade existente.** Escreva testes de caracterizacao antes de modificar codigo legado.
- **Padrao strangler fig** para substituicoes grandes: construa o novo ao lado do antigo, mude o trafego gradualmente, remova o antigo.
- **Feature flags** para mudancas arriscadas: faca deploy do codigo desabilitado, habilite para testes, depois habilite para todos.
- **Analise de impacto primeiro:** antes de tocar em qualquer modulo, identifique todos os chamadores e consumidores.

---

## Contrato de Tratamento de Erros

### Principios
- Erros sao cidadaos de primeira classe — nunca silenciados, sempre estruturados
- Todo erro deve ser: capturavel, logavel e amigavel ao usuario
- Distinguir entre erros operacionais (esperados) e erros de programacao (bugs)

### Formato de Resposta de Erro (API)
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Mensagem legivel para o cliente",
    "details": [
      { "field": "email", "message": "Formato de email invalido" }
    ]
  }
}
```

### Uso de Status Codes HTTP
| Code | Quando usar |
|------|-----------|
| 200 | Sucesso com corpo de resposta |
| 201 | Recurso criado |
| 204 | Sucesso sem corpo (delete, update) |
| 400 | Cliente enviou dados invalidos (erro de validacao) |
| 401 | Nao autenticado (sem/token invalido) |
| 403 | Autenticado mas nao autorizado |
| 404 | Recurso nao encontrado |
| 409 | Conflito (duplicado, versao incompativel) |
| 422 | Semanticamente invalido (violacao de regra de negocio) |
| 429 | Rate limit excedido |
| 500 | Erro inesperado no servidor (logar + alertar) |

### Tratamento de Erros no Cliente
- Mostrar erros de validacao inline perto do campo, nao apenas no topo
- Erros de rede: mostrar botao de retry + mensagem clara ("Conexao perdida, tente novamente")
- 401/403: redirecionar para login ou mostrar "nao autorizado" — nunca tela em branco
- 500: "Algo deu errado" + ID do erro para suporte — nunca mostrar stack traces

---

## Budget de Performance

### Metas de Carregamento
| Metrica | Meta | Ferramenta |
|--------|------|------|
| LCP (Largest Contentful Paint) | < 2.5s | Lighthouse |
| FID (First Input Delay) | < 100ms | Lighthouse |
| CLS (Cumulative Layout Shift) | < 0.1 | Lighthouse |
| TTI (Time to Interactive) | < 3.5s | Lighthouse |
| Bundle JS (inicial) | < 200KB gzip | Output do build |

### Metas de API
| Operacao | Meta |
|---------|------|
| Leitura simples (por ID) | < 100ms |
| Listagem com paginacao | < 300ms |
| Escrita (criar/atualizar) | < 500ms |
| Query complexa / relatorio | < 2s |

### Regras para o agente
- Lazy load de rotas e componentes pesados (code splitting)
- Otimizar imagens: formato WebP/AVIF, tamanho adequado, lazy loading
- Evitar importar bibliotecas inteiras — usar imports tree-shakeable
- Queries de banco devem usar indices — nenhum full table scan em producao
- Cachear computacoes caras e respostas de API quando apropriado
- Fazer profiling antes de otimizar — nunca adivinhe onde esta o gargalo

### Requisitos Especificos do Projeto
- Público previsto: uma instituição, com até cerca de 5 mil alunos cadastrados
   e 500 usuários ao mesmo tempo em pico de avaliação (meta).
 - Tempo de resposta da API: 95% das requisições abaixo de 300 ms; envio de
   avaliação abaixo de 1 s (meta).
 - Carregamento inicial da Web abaixo de 3 s em conexão 4G (meta).
 - Listas paginadas com no máximo 50 itens por página (já existe).
 - Corpo de requisição limitado a 512 KiB e limite geral de requisições por IP
   (já existe).
 - Consultas com índices nas buscas principais; relatórios agregados direto no
   banco (já existe).
 - A API não guarda estado em memória entre requisições, então pode ter várias
   instâncias atrás de um balanceador. Nesse cenário, o rate limit precisa ir
   para o gateway.
 - O app continua funcionando offline para leitura e conclusão de atividades;
   as avaliações exigem conexão (já existe).
 - (novo) O sorteio de questões e a correção acontecem em uma única transação
   no banco, sem consultas extras por questão.

---

## Observabilidade e Monitoramento

### Padroes de Logging
- Usar logging estruturado (JSON) em producao
- Toda entrada de log deve incluir: `timestamp`, `level`, `message`, `requestId`
- Niveis de log: ERROR (quebrado), WARN (degradado), INFO (eventos importantes), DEBUG (apenas dev)
- Nunca logar: senhas, tokens, numeros completos de cartao, PII sem mascaramento

### O que Logar
| Evento | Nivel | Contexto a incluir |
|-------|-------|--------|
| Login/logout de usuario | INFO | userId, IP, userAgent |
| Tentativa de auth falhada | WARN | IP, email (mascarado), contagem de tentativas |
| Erro de API (4xx) | WARN | endpoint, statusCode, requestId, userId |
| Erro de servidor (5xx) | ERROR | endpoint, statusCode, error, stack, requestId |
| Query de DB lenta (>1s) | WARN | query (sanitizada), duration, table |
| Chamada de API externa | INFO | service, endpoint, duration, status |
| Evento de negocio critico | INFO | tipo do evento, ID da entidade, ator |

### Endpoint de Health Check
- Expor `GET /health` retornando:
  - `status: "ok" | "degraded" | "down"`
  - `version`: versao do deploy atual
  - `uptime`: segundos desde o startup
  - Check de conectividade com DB
  - Status de servicos externos (se criticos)

---

## Checklist de Estados de UI

Para cada tela/feature, garantir que TODOS esses estados estao tratados:

| Estado | Requisitos |
|--------|-----------|
| **Loading** | Skeleton ou spinner. Nunca tela em branco. Mostrar em ate 100ms apos interacao. |
| **Empty** | Mensagem clara explicando porque esta vazio + CTA para tomar acao. Nunca apenas "Sem dados". |
| **Error** | Mensagem amigavel + botao de retry. Logar detalhes do erro. Nunca mostrar erro bruto. |
| **Success** | Feedback visual (toast, animacao). Persistir estado. Confirmar acao completada. |
| **Partial** | Tratar sucesso/falha parcial graciosamente. Mostrar o que funcionou e o que nao. |
| **Offline** | Detectar conectividade. Enfileirar acoes se possivel. Mostrar indicador offline claro. |
| **Permission** | Se usuario nao tem acesso, mostrar porque + quem contatar. Nunca features ocultas sem explicacao. |

### Regras de Interacao
- Desabilitar botoes de submit apos clique para prevenir dupla submissao
- Mostrar estado de loading no botao que disparou a acao (nao um spinner global)
- Validar formularios client-side E server-side — client para UX, server para seguranca
- Confirmar acoes destrutivas (deletar, cancelar) com dialog — nunca delete com um clique
- Acessibilidade por teclado: todos os elementos interativos devem ser alcancaveis via Tab e ativaveis via Enter/Space

---

## Plano de Testes

### Metas de Cobertura
| Camada | Meta | O que testar |
|--------|------|-------|
| Logica de dominio | > 90% | Regras de negocio, validacoes, calculos |
| Endpoints de API | > 80% | Caminho feliz + auth + validacao + casos de erro |
| UI componentes | > 70% | Renderizacao, interacoes, mudancas de estado |
| E2E | Caminhos criticos | Jornadas completas do usuario do PRD |

### Estrutura de Testes
- **Unit:** logica de dominio, validacoes, helpers, funcoes puras — rapido, isolado, sem I/O
- **Integration:** queries de DB, server actions, API routes — com DB real (test container ou in-memory)
- **Component:** componentes UI com dados mock — renderizacao, interacao, assercoes de estado
- **E2E:** jornadas criticas listadas no PRD — automacao completa de browser
- **Manual:** revisao visual em mobile + desktop antes de cada release

### Convencao de Nomenclatura de Testes
```
describe('[Module/Component]', () => {
  it('should [expected behavior] when [condition]', () => {
    // Arrange → Act → Assert
  })
})
```

### O que SEMPRE testar
- Auth: login, logout, expiracao de token, acesso nao autorizado
- Pagamentos: cobranca, reembolso, tratamento de webhook, idempotencia
- Mutacoes de dados: criar, atualizar, deletar, soft delete, cascade
- Permissoes: quem pode acessar o que, restricoes por role
- Casos extremos: inputs vazios, tamanho maximo, caracteres especiais, operacoes concorrentes

---

## Gates de Qualidade de Codigo

Antes de todo PR merge, TODOS estes devem passar:

| Gate | Comando | Criterio |
|------|---------|----------|
| TypeScript | `tsc --noEmit` | Zero erros |
| Linter | `eslint .` | Zero erros, zero warnings |
| Testes | `npm test` | 100% passando |
| Seguranca | `npm audit` | Nenhuma vuln critica/alta |
| Build | `npm run build` | Build bem-sucedido |
| Tamanho do bundle | Output do build | Nenhum aumento inesperado > 10% |

### Checklist de Review de PR
- [ ] Codigo segue convencoes de nomenclatura do projeto
- [ ] Nenhum valor hardcoded que deveria ser env var ou constante
- [ ] Nenhum console.log ou statement de debug deixado para tras
- [ ] Tratamento de erros esta implementado (nenhum catch vazio)
- [ ] Novos endpoints de API estao documentados e validados
- [ ] Mudancas de banco incluem migration reversivel
- [ ] Dados sensiveis nao sao logados ou expostos
- [ ] Acessibilidade: labels, ARIA, navegacao por teclado testados

---

## Estrategia de Rollback

### Quando fazer rollback
- Erro critico afetando >5% dos usuarios
- Corrupcao de dados ou vulnerabilidade de seguranca
- Degradacao de performance >50% do baseline

### Como fazer rollback
- Manter artefatos de deploy anteriores disponiveis por pelo menos 7 dias.
- Documentar o procedimento exato de rollback no README do projeto.

### Pos-rollback
1. Comunicar aos stakeholders que um rollback ocorreu e porque
2. Criar issue de post-mortem com: o que aconteceu, impacto, causa raiz, plano de correcao
3. Corrigir o problema em uma branch, adicionar cobertura de teste para o caso de falha, depois redeployar

---

## SLA e Requisitos de Uptime

DISPONIBILIDADE
 - Meta de 99,5% ao mês, o que dá cerca de 3,6 horas de indisponibilidade
   permitidas.
 - Manutenções programadas fora do horário de aula (por exemplo, domingo das 0h
   às 6h), avisadas com 48 horas de antecedência na tela de avisos. Não contam
   na meta.
 - Durante períodos de avaliação marcados no calendário, a meta sobe para 99,9%
   e manutenções ficam proibidas.
 - Backup diário do banco, guardado por 7 dias.
 - Recuperação: no máximo 24 horas de dados perdidos e sistema de volta em até
   4 horas.
 - Se a API cair, o app continua funcionando offline para leitura e conclusão
   de atividades.

 LATÊNCIA
 - Leituras da API (catálogo, atividades, perfil): 95% abaixo de 300 ms.
 - Escritas (conclusão de atividade, salvar respostas, lançar notas): 95%
   abaixo de 500 ms.
 - Envio e correção de avaliação: 95% abaixo de 1 s.
 - Relatórios e indicadores: 95% abaixo de 2 s.
 - Primeira tela da Web em até 3 s no 4G; abertura do app em até 2 s com dados
   em cache.
 - Medição por logs com traceId e pelo health check; a meta é conferida por
   semana.

 RESPOSTA A INCIDENTES
 - Severidade 1, sistema fora do ar ou avaliações sem funcionar: resposta em
   até 30 minutos no horário de aula e solução ou contorno em até 4 horas.
 - Severidade 2, funcionalidade importante com falha (login, notas,
   sincronização): resposta em até 2 horas e solução em até 1 dia útil.
 - Severidade 3, problema pontual ou visual: tratado na próxima sprint.
 - Incidente que afete uma avaliação: o coordenador pode reabrir a avaliação ou
   estender o prazo, e a ação fica registrada na auditoria.
 - Comunicação: aviso no sistema ao identificar o problema e outro ao resolver.
 - Depois de cada incidente de severidade 1 ou 2: relatório curto com causa,
   impacto e ação preventiva, revisado na retrospectiva da sprint.
 - Vazamento de dados pessoais: conta desativada e tokens revogados na hora, e
   comunicação aos afetados conforme a LGPD.

### Alertas de Monitoramento
Com base no SLA acima, configurar alertas para:
- **Uptime:** Alertar se disponibilidade cair abaixo da meta em janela de 5 minutos
- **Latencia:** Alertar se p99 exceder limite definido por 3+ minutos consecutivos
- **Taxa de erro:** Alertar se taxa de 5xx exceder 1% das requisicoes
- **Recursos:** Alertar se CPU > 85% ou memoria > 90% por 5+ minutos

---

## Contratos de Eventos e Comunicacao entre Servicos

O EducaTech hoje é um monólito modular e não tem um sistema de mensageria. As
 reações internas que existem são síncronas: triggers no banco emitem
 certificados e gravam auditoria. A única fila de verdade é a de sincronização
 offline do app.

 Para a próxima versão, a proposta é usar o padrão outbox no próprio
 PostgreSQL, com um processo em segundo plano dentro da API
 (BackgroundService). Ele cobre o que o sistema precisa: e-mails, indicadores e
 avisos com reenvio garantido. A alternativa seria RabbitMQ ou Kafka, mas isso
 traria mais infraestrutura, mais custo e mais um ponto de falha, sem volume
 que justifique para uma única instituição.

 CONTRATO PADRÃO DOS EVENTOS (envelope)
 - Campos: { eventId, type, version, occurredAt, actorId, correlationId,
   payload }.
 - eventId é um UUID único. Os consumidores registram os eventIds já
   processados, então o mesmo evento nunca é aplicado duas vezes.
 - O nome do evento fica no passado, no formato contexto.acao (por exemplo,
   lesson.completed).
 - version começa em 1. Mudanças incompatíveis geram uma nova versão, e o
   consumidor aceita as duas durante a transição.
 - O evento é gravado na tabela outbox_events na mesma transação da operação
   que o gerou. Se a operação falhar, o evento não existe.
 - O payload leva só identificadores e dados mínimos. CPF, senha e tokens nunca
   entram no evento.

 EVENTOS

 Contas
 - user.registered: { userId, emailDomain, role, pending }
   Consumidores: e-mail (enviar a confirmação) e auditoria.
 - user.email_confirmed: { userId }
   Consumidores: ativação da conta e auditoria.
 - user.password_reset_requested: { userId, tokenId }
   Consumidor: e-mail (enviar o link).
 - user.access_changed: { userId, oldRole, newRole, active }
   Consumidores: revogação de sessões (hoje é síncrona e continua síncrona) e
   auditoria.

 Aprendizagem
 - enrollment.created: { userId, courseId }
   Consumidor: indicadores.
 - lesson.completed: { userId, lessonId, courseId, learningCycle, operationId }
   Consumidores: indicadores e verificação de certificado.
 - lesson.completion_reverted: { userId, lessonId, learningCycle }
   Consumidor: indicadores. Só existe se a regra de desfazer for aprovada.
 - course.restarted: { userId, courseId, newCycle }
   Consumidor: indicadores.

 Avaliações
 - assessment.session_started: { sessionId, userId, assessmentId, deadline }
   Consumidor: agendamento da finalização automática quando o prazo vencer.
 - assessment.submitted: { attemptId, userId, assessmentId, score, passed }
   Consumidores: indicadores e verificação de certificado.
 - assessment.session_expired: { sessionId, userId }
   Consumidor: correção automática com as respostas que foram salvas.
 - question.versioned: { questionId, previousVersionId, assessmentId }
   Consumidor: auditoria.

 Acadêmico
 - grade.recorded: { userId, courseId, grade, attendance, actorId }
   Consumidores: indicadores e verificação de certificado.
 - certificate.issued: { certificateId, userId, courseId }
   Consumidor: e-mail (parabenizar e enviar o link de verificação).

 Comunicação
 - announcement.published: { announcementId, authorId }
   Consumidor: fila de notificações (preparação para push ou e-mail no futuro).
 - calendar_event.created: { eventId, startsAt }
   Consumidor: lembrete agendado, para uso futuro.
 - forum.post_created: { postId, topicId, courseId, authorId }
   Consumidores: moderação e auditoria.

 Indicadores
 - risk.recalculated: { userId, courseId, riskLevel }
   Consumidor: painel da equipe. Não é enviado ao aluno.

 FILAS

 - outbox_events (PostgreSQL)
   Fila central. O processo em segundo plano lê lotes com FOR UPDATE SKIP
   LOCKED, o que permite várias instâncias da API ao mesmo tempo sem processar
   o mesmo evento duas vezes, e marca cada evento como processado.
 - email_queue
   Mensagens a enviar, com { to, template, data, attempts, nextAttemptAt }.
   Novas tentativas com espera crescente (1, 5, 15 e 60 minutos). Depois de 5
   falhas, a mensagem vai para a fila de falhas.
 - risk_recalc_queue
   Pares aluno e disciplina que precisam ter o risco recalculado. Pedidos
   repetidos se juntam em um só, e o processamento é em lote a cada 15 minutos.
 - scheduled_jobs
   Tarefas com horário marcado: fechar sessões de avaliação vencidas e, no
   futuro, lembretes do calendário.
 - dead_letter_events
   Eventos que falharam depois de todas as tentativas. Ficam para análise
   manual e podem ser reprocessados pelo administrador.
 - Fila offline do Mobile (já existe, no AsyncStorage)
   Conclusões feitas sem internet, com operationId único, enviadas a POST /sync
   quando a conexão volta.

 CONTRATOS ENTRE OS MÓDULOS INTERNOS

 - Contas → E-mail: user.registered, user.password_reset_requested e
   certificate.issued. O módulo de e-mail não lê as tabelas de usuários; recebe
   só o que precisa no evento ou consulta por uma interface própria
   (IEmailRecipientReader).
 - Aprendizagem e Avaliações → Indicadores: lesson.completed,
   assessment.submitted, grade.recorded e course.restarted. Os indicadores
   aceitam atraso de até 15 minutos.
 - Avaliações → Agendador: assessment.session_started agenda o fechamento;
   quando o prazo vence, o agendador gera assessment.session_expired.
 - Acadêmico → Certificados: hoje a emissão é feita por trigger, de forma
   síncrona e atômica. Ela continua assim, porque precisa ser exata e
   auditável; só o aviso por e-mail passa a ser por evento.
 - Todos os módulos → Auditoria: continua por triggers no banco, que não
   dependem do código da aplicação.

 O QUE CONTINUA SÍNCRONO, DE PROPÓSITO
 - Correção da avaliação, conclusão de atividade, emissão de certificado e
   revogação de sessões. São regras críticas que precisam ser consistentes na
   hora; tornar essas operações assíncronas criaria janelas em que o aluno
   veria dados errados.

### Regras de Contrato
- Eventos sao imutaveis — nunca modifique um schema publicado sem versionar
- Use validacao de schema (JSON Schema, Zod, Avro) tanto no producer quanto no consumer
- Todo evento deve incluir: eventId, eventType, timestamp, version
- Consumers devem ser idempotentes — tratar eventos duplicados sem efeito colateral
- Dead letter queue para eventos que falharam no processamento