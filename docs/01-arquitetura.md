# Arquitetura da EducaTech SAAI

O sistema dá continuidade à empresa fictícia EducaTech Solutions, do segmento EdTech, e ao SAAI do PIM III. A implementação transforma os fluxos simulados do HTML em operações persistidas: quatro perfis, catálogo, matrículas, conteúdo, questões, avaliação automática, progresso e gestão de usuários.

## Organização e decisões

```mermaid
flowchart LR
  Web[Web HTML/CSS/JavaScript] -->|HTTPS / JSON| Api[API ASP.NET Core / Controllers]
  Mobile[React Native / Expo] -->|HTTPS / JSON| Api
  Mobile --> Secure[SecureStore: sessão]
  Mobile --> Local[Cache por usuário / fila de conclusões]
  Api --> App[Application: serviços, DTOs, contratos]
  App --> Domain[Domain: entidades, invariantes, políticas]
  Infra[Infrastructure: Npgsql, repositórios, segurança] --> App
  Api -->|Injeção de dependência| Infra
  Infra --> Pg[(PostgreSQL: saai)]
  Pg --> Audit[Auditoria por triggers]
```

As setas de dependência do código apontam para dentro: Domain não conhece ASP.NET, Npgsql ou clientes. Application conhece somente Domain; Infrastructure implementa os contratos de Application; API é a raiz de composição. Web e Mobile consomem o mesmo contrato `/api/v1`.

| Camada         | Arquivos principais                                                                           | Responsabilidade                                                     |
| -------------- | --------------------------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| Domain         | `Entities.cs`, `EmailAccessPolicy.cs`, `PasswordPolicy.cs`                                    | `User`, `Course`, perfil pelo domínio do e-mail, política de senha e de avaliação |
| Application    | `Contracts.cs`, `Services.cs`, `AcademicContracts.cs`, `AcademicService.cs`                   | Casos de uso, perfil, regras acadêmicas e interfaces de persistência |
| Infrastructure | `LearningRepository.cs`, `AcademicRepository.cs`, `UserRepository.cs`, `SessionRepository.cs`, `EmailDomainRepository.cs` | SQL parametrizado, transações e mapeamento explícito |
| Infrastructure | `Security.cs`                                                                                 | Hash de senha e emissão de JWT/refresh token                         |
| API            | `Controllers/`, `Program.cs`, `ErrorMiddleware.cs`                                            | HTTP, autenticação, autorização, limites, Problem Details e OpenAPI  |
| Web            | `frontend/app.js`, `academic.js`, `forum.js`, `global-ui.js`, `api.js`, `main.css`            | Rotas, telas no visual da V1.5, busca, notificações, gestão e consumo da API |
| Mobile         | `mobile/App.tsx`, `src/api.ts`, `src/storage.ts`                                              | Navegação, armazenamento seguro, cache e sincronização               |

O monólito modular reduz custo operacional para a organização acadêmica. Não há necessidade demonstrada de microsserviços. Os contratos permitem separar módulos posteriormente sem alterar os clientes. Repositórios específicos expressam as operações necessárias e evitam um repositório genérico com consultas ilimitadas.

## Pilares da orientação a objetos

- **Encapsulamento:** `User` e `Course` possuem propriedades com alterações privadas. Construtores e `Guard` impedem objetos com dados obrigatórios inválidos. A senha em texto não é uma propriedade persistida. O cadastro público usa `User.Register`, que recebe perfil e situação de `EmailAccessPolicy`, nunca do cliente; uma conta pendente não pode estar ativa.
- **Herança:** `User` e `Course` especializam `Entity`; `PercentageGradingPolicy` especializa `GradingPolicy`.
- **Abstração:** interfaces de repositórios, `IPasswordService`, `ITokenService` e a política abstrata isolam os detalhes da infraestrutura.
- **Polimorfismo:** `LearningService` recebe `GradingPolicy`, utilizando `IsPassing` sem conhecer a classe concreta. Os serviços também utilizam repositórios por interface, selecionados pelo contêiner de DI.

`PercentageGradingPolicy` considera aprovação a partir de 70/100, premissa técnica configurada em código para a demonstração, não uma média institucional fornecida pelo manual. A correção efetiva ocorre na procedure SQL. `Calculate` explicita a fórmula do domínio e `IsPassing` classifica os resultados entregues pelo serviço. Os perfis são papéis de autorização, não subclasses artificiais de usuário: uma mesma pessoa pode mudar de papel sem trocar sua identidade.

## Fluxo de avaliação

```mermaid
sequenceDiagram
  participant C as Web / Mobile
  participant A as Controller
  participant S as LearningService
  participant R as LearningRepository
  participant D as PostgreSQL
  C->>A: GET /assessments/{id} + JWT
  A->>D: Confere usuário ativo e versão da sessão
  A->>R: Busca somente questões e alternativas, sem gabarito
  R-->>C: AssessmentDto
  C->>A: POST /assessments/{id}/sessions
  A->>D: Cria ou retoma sessão com prazo do servidor
  C->>A: PUT /assessment-sessions/{id}/answers
  A->>D: Persiste rascunho antes do prazo
  C->>A: POST /attempts (operationId, sessionId, respostas)
  A->>S: Submeter para usuário do JWT
  S->>R: Valida formato e respostas duplicadas
  R->>D: BEGIN + app.actor_id + CALL sp_submit_timed_assessment
  D->>D: Valida matrícula, prazo e idempotência; corrige e audita
  D-->>R: Tentativa e nota
  R->>D: COMMIT
  S-->>C: AttemptDto, score, passed
```

Não existem parâmetros públicos `userId` ou `score` nos comandos do aluno. O identificador é obtido do JWT. Campos desconhecidos no JSON são rejeitados: enviar `role` no registro ou `score` na tentativa não altera permissões ou notas.

## Identidade visual (V1.5)

Web e app usam os mesmos tokens (`frontend/tokens.css` e `mobile/src/components/tokens.ts`, conferidos por teste), as fontes Sora e DM Sans salvas no projeto (licença OFL, funcionam sem internet) e os ícones Lucide (licença ISC) de `frontend/assets/icons.svg`, dos quais o app recebe um módulo gerado (`node tooling/scripts/icons.mjs`). Logos: `logo-mark.png` (só o símbolo) na barra do topo e no menu; `logo-horizontal.png` na abertura, nas telas de acesso e no certificado; `logo-vertical.png` nas telas de acesso estreitas (celular) e na entrada do app. Os arquivos originais ficam em `.local/logos`; os do projeto são versões recortadas e reduzidas. A barra do topo não tem botão de sair: o canto direito tem busca, notificações e o atalho para "Perfil e configurações", onde fica "Sair da conta".

Todos os logos são PNG transparentes. No tema escuro, o símbolo (`logo-mark.png`) é o mesmo; os logos com nome usam `logo-horizontal-dark.png` e `logo-vertical-dark.png` (também em `mobile/assets`), derivados dos originais só clareando o texto: "Educa" na cor do texto do tema escuro (`#ece9f6`) e "Tech" e o traço de circuito no violeta do tema (`#a78bfa`). Na Web, as classes `only-light`/`only-dark` mostram um dos dois, e a imagem escondida não é baixada (`loading="lazy"`). O certificado usa sempre o logo claro, porque é impresso em fundo branco.

Na Web, `main.css` importa `tokens.css` (cores, tipografia, espaço, as oito cores de disciplina e a paleta escura), `styles.css` (base, moldura, Início e Disciplina) e `screens.css` (demais telas, busca, notificações, painel, esqueleto e preferências). As cores vêm dos tokens; valores fixos só aparecem em sombras, fundos translúcidos, branco sobre a cor da disciplina e no certificado, que é sempre claro para impressão. O tema escuro troca só as variáveis (`:root[data-theme="dark"]`).

Cache do navegador: a V1.2 servia `app.js`, `api.js` e `academic.js` sem `Cache-Control`, e o navegador podia reaproveitar essas cópias por dias sem consultar o servidor; com o `index.html` novo, isso misturava telas antigas com o estilo novo. Por isso esses três módulos são carregados como `?v=1.5` em todos os imports (o mesmo endereço em todo lugar, para não haver duas instâncias de `api.js` com sessões separadas). Hoje todo arquivo da Web sai com `Cache-Control: no-cache` (o navegador confere a versão a cada carga), então versões futuras não precisam trocar esse sufixo.

Preferências do aparelho: `frontend/prefs.js` é carregado no `<head>` antes dos estilos, lê `localStorage["educatech.prefs"]` e marca `<html>` com `data-theme` (claro, escuro ou o do sistema, acompanhando a troca do sistema operacional), `data-text` (100, 112 ou 125% do texto), `data-contrast` e `data-motion`. Assim o tema escuro não "pisca" claro ao abrir. A seção "Aparência e acessibilidade" do perfil grava as escolhas; nada é salvo antes disso.

Busca, notificações e preferências ficam em `frontend/global-ui.js`. A busca abre pelo botão da barra, por Ctrl+K ou "/" e consulta `GET /search`; Esc fecha. O sino mostra o número de não lidas (`GET /me/notifications`): ao navegar, no máximo uma consulta a cada 30 segundos, porque o limite global da API é por IP e uma sala inteira pode sair pelo mesmo endereço; com a página aberta, a cada minuto; trocar de conta zera o contador na hora. O painel só aceita links de rota interna (`#rota/uuid`). Na atividade, o modo foco mostra o progresso da disciplina e o botão principal "Concluir e ir para a próxima"; "Marcar como feita" continua disponível. Gráficos do painel da equipe são SVG com atributos (a CSP não permite estilo inline) e têm descrição em texto para leitores de tela.

Correções de acessibilidade funcional: o link "Pular para o conteúdo" move o foco para o `main` sem alterar o fragmento da rota nem recriar a tela, preservando formulários e a avaliação em andamento. A rolagem considera a altura real do cabeçalho fixo para não encobrir o destino. O campo de busca usa o indicador global de `:focus-visible`; Esc fecha o diálogo e devolve o foco ao controle de abertura. As regressões Web cobrem o salto no catálogo e no login (incluindo dados preenchidos), a visibilidade do destino e o foco da busca. Isso não constitui certificação WCAG nem substitui ensaios com leitores de tela e aplicativo nativo.

## Segurança e operação

Senhas utilizam `PasswordHasher<User>` do ASP.NET Core, com PBKDF2, salt e 210 mil iterações. JWTs HS256 validam assinatura, algoritmo, emissor, audiência e expiração, durando 10 minutos por padrão. A chave vem do ambiente, com validação de tamanho. A API confere usuário ativo e `token_version` a cada requisição autenticada. Mudanças de acesso incrementam essa versão e revogam refresh tokens.

`PasswordPolicy` segue o NIST SP 800-63B: de 15 a 128 caracteres, sem exigir mistura de tipos, e recusa senhas comuns (lista local, para funcionar sem internet), repetitivas, sequenciais ou que dependam do nome do serviço, do nome ou do e-mail. A regra vale para novos cadastros, para a troca de senha e para o bootstrap; senhas antigas continuam aceitas no login. `EmailAccessPolicy` define o perfil pelo domínio cadastrado em `email_domains`: domínio institucional gera professor sem disciplinas; domínios desconhecidos geram aluno.

Desde a V1.4 o cadastro gera o link de confirmação; desde a migração 025, alunos entram sem confirmar e a confirmação só é exigida para emitir certificado (`try_issue_certificate` confere `email_confirmed_at`; ao confirmar, um trigger emite os certificados já conquistados e marca como lido o lembrete "Confirme seu e-mail" criado no cadastro). Contas institucionais (professor), coordenação e administração continuam entrando só depois de confirmar. O cadastro grava a conta e, por trigger na mesma transação, uma mensagem em `email_outbox`. `EmailOutboxWorker` (BackgroundService da API) reserva lotes com `FOR UPDATE SKIP LOCKED` e prazo de reserva, chama `AccountEmailService`, que gera o token de uso único (32 bytes aleatórios, base64url), grava só o hash SHA-256 em `email_tokens` e envia por `SmtpEmailSender` (System.Net.Mail: SMTP, como o Mailpit da apresentação, ou arquivos `.eml` em pasta local). Falhas são reenviadas em 1, 5, 15 e 60 minutos; depois de 5, a mensagem fica marcada como falha, guardando só o tipo do erro. Confirmação vale 24 h e recuperação 30 min; só o link mais recente vale. Trocar a senha consome o token, incrementa `token_version` e revoga os refresh tokens. Reenvio de confirmação e pedido de recuperação respondem sempre 202, sem revelar se o e-mail existe, e aceitam no máximo um envio por minuto por conta. As situações "conta pendente" e "e-mail não confirmado" só são reveladas depois da senha correta.

Refresh tokens aleatórios de 48 bytes valem até sete dias contados do login: cada rotação herda o prazo do token anterior, então a sessão não se estende indefinidamente com o uso. Apenas SHA-256 é persistido no banco; a rotação usa lock por família. Reapresentar um token já utilizado revoga a família, inclusive seu sucessor, e incrementa `token_version`, derrubando na hora também o access token emitido. Logout revoga a família de refresh; um access token já emitido pode permanecer válido até expirar (até 10 minutos). Desativar uma conta invalida também o access token imediatamente.

O cadastro de aluno novo responde 200 com sessão (o aluno entra direto); cadastro institucional novo e e-mail já cadastrado respondem 202 genérico: conta existente e confirmada recebe por e-mail um aviso de tentativa de cadastro, sem link; conta ainda não confirmada recebe de novo o link de confirmação. Risco aceito pelo responsável (01/12/2026): como o aluno entra sem confirmar, cadastrar e tentar entrar revela se um e-mail já tem conta; continuam valendo os limites de tentativa e o aviso ao dono. Os e-mails não reproduzem o nome digitado no cadastro, para que ninguém insira texto próprio numa mensagem oficial enviada a um endereço alheio. O CPF duplicado continua recusado com mensagem genérica, porque silenciar o erro perderia o cadastro do aluno.

No Web, access token existe apenas em memória; refresh token é cookie HttpOnly, SameSite Strict e Secure em produção. A renovação usa Single-flight e Web Locks entre abas quando disponíveis. Sem Web Locks, rotações simultâneas em abas diferentes podem exigir novo login por detecção de replay. No Mobile, a sessão é armazenada no SecureStore; senhas não são persistidas. Não há CORS aberto: o Web é servido pela API e o Mobile é cliente nativo. Requisições de autenticação exigem cabeçalho próprio e origem de navegador compatível.

Queries são parametrizadas; criação de aula/avaliação e comandos críticos são transacionais. A conta `educatech_app` não pode criar tabelas, gerenciar papéis nem escrever/alterar a auditoria diretamente; desde a versão 010 também não insere tentativas nem respostas: a nota só nasce de `sp_submit_timed_assessment`, que executa como proprietária. Desde a versão 011, perfil, situação e aprovação de contas só mudam por `sp_set_user_access` (SECURITY DEFINER), que revalida no banco, sob lock, que quem altera ainda é administrador ativo; assim, dois administradores rebaixando um ao outro ao mesmo tempo nunca deixam o sistema sem administrador. A aplicação só pode alterar nome, senha, versão do token e confirmação de e-mail em `users`, e um trigger impede que ela cadastre administrador ou coordenador. Não se executam migrações com essa conta. O usuário proprietário é exclusivo do provisionamento.

Cada avaliação aceita no máximo `max_attempts` tentativas por aluno (padrão 3, de 1 a 20), conferidas no banco ao abrir a sessão; vale a maior nota. Dentro do prazo, envio sem nenhuma resposta é recusado; depois do prazo, valem os rascunhos salvos. `GET /me/export` entrega ao próprio titular uma cópia dos seus dados (LGPD); o log registra só o id da conta.

A exclusão de conta (LGPD) é uma anonimização imediata em `sp_anonymize_user`, pedida pelo titular (`POST /auth/delete-account`, com a senha) ou por um administrador (`POST /users/{id}/anonymize`). CPF e contatos são apagados, nome e e-mail substituídos, a senha trocada por uma aleatória e todas as sessões revogadas; matrículas, tentativas, notas e certificados (que mantêm o nome) continuam no banco. A conta anonimizada não pode ser reativada, e o último administrador ativo não pode ser excluído. O log da API guarda só os ids; a auditoria de `users` registra a desativação sem dados pessoais.

O rate limit de autenticação é de 10 requisições por minuto por cliente e por rota (endpoint), não pelo texto da URL: variações de maiúsculas ou barra final contam juntas. Endereços IPv6 são agrupados por /64. `X-Forwarded-For` só é aceito de um proxy declarado em `ReverseProxy:KnownProxy`; sem ele, o IP é o da conexão. Além do limite por IP, cada conta aceita no máximo 20 senhas erradas em 15 minutos (NIST SP 800-63B §5.2.2); a contagem usa o hash do e-mail, igual para e-mails com e sem conta, e o login correto ou a espera libera a conta (resposta 429, código `account_throttled`). Há ainda limite geral de requisições e corpo máximo de 512 KiB. Em múltiplas réplicas, os limites em memória devem ser complementados no gateway. Logs de erro incluem traceId; não se registram senhas ou tokens por código da aplicação. O Swagger e a exceção de CSP para sua interface existem apenas em Development. Toda resposta leva `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy` e `Permissions-Policy` (câmera, microfone, localização, pagamento e USB desligados); páginas da Web levam CSP com `form-action 'self'`; HSTS fora de Development; o cabeçalho `Server` não é enviado.

Na Web, ids que vêm do endereço (`#curso/{id}` etc.) só são usados se forem UUID; os tokens dos links de e-mail, só se forem base64url. Isso impede que um link montado com `..\` ou `?` desvie a chamada da API para outra rota com a sessão do usuário. O token de nova senha sai da barra de endereço e do histórico assim que a tela abre.

## Limites da implementação

O catálogo atende uma instituição, sem multitenancy ou turmas. Professores administram disciplinas atribuídas; coordenadores e administradores têm escopo global. Professores que criam uma disciplina recebem seu vínculo automaticamente. Atividades podem ser editadas ou arquivadas; notas/frequências são novos lançamentos justificados e imutáveis, sem sobrescrever as tentativas corrigidas. A frequência é informada pela equipe, não inferida da leitura de aulas.

CPF e contato são opcionais; CPF é validado e único. A matrícula é gerada pelo servidor. O reinício incrementa o ciclo de estudo, preservando notas, certificados e conclusões anteriores. Operações offline de um ciclo antigo são rejeitadas explicitamente.

O quiz possui sessão de 1–180 minutos (30 no original), prazo e rascunhos no servidor. Após o prazo somente os rascunhos previamente salvos são corrigidos; questões não respondidas valem zero. A Web envia automaticamente enquanto a tela está aberta; se estiver fechada/offline, a finalização acontece na próxima tentativa de envio. O Mobile apresenta o encerramento e permite registrar essas respostas. O servidor não depende do relógio do aparelho para aceitar respostas.

Cada avaliação é um banco de questões. A equipe define quantas questões cada aluno recebe (vazio = todas) e se as alternativas são embaralhadas. O sorteio acontece no servidor, quando a sessão é criada, e fica gravado em `assessment_session_questions`; o aluno só recebe e só pode responder essas questões, e a nota conta só elas. Editar uma questão cria uma nova versão e arquiva a anterior: tentativas antigas e sessões abertas continuam com a versão sorteada. Depois do envio, a resposta traz a correção comentada (alternativa escolhida, correta e explicação) apenas das questões daquela tentativa; antes do envio o gabarito nunca sai do servidor.

Certificados são emitidos com 100% das atividades e nota mínima 7 em todas as avaliações, ou lançamento pedagógico vigente de aprovação. Carga horária é um valor cadastral, não tempo medido de permanência. Nome, título e carga horária são snapshots históricos; a consulta pública pelo identificador mostra esses dados, sem CPF ou e-mail. Há visualização e impressão/salvamento em PDF pelo navegador.

Cada atividade tem tela própria (`#atividade/{id}`, `GET /lessons/{id}`), com anterior/próxima na ordem da disciplina. O aluno pode desfazer uma conclusão enquanto não houver certificado no ciclo; em disciplina sequencial, só a última atividade concluída. A regra fica em `fn_undo_blocker` e `sp_undo_lesson_completion`, usada pela tela e pela procedure.

Não há upload de anexos, dependentes ou cancelamento de matrícula. A [auditoria funcional](08-auditoria-interface-original.md) documenta cada grupo de recursos e as adaptações de segurança.

## Fórum e indicadores de risco (V1.5)

O fórum é por disciplina: participam os alunos ativos matriculados em disciplina publicada e a equipe da disciplina (`fn_forum_member`). Leituras usam `ForumRepository`; toda escrita passa pelas procedures `sp_forum_*` (SECURITY DEFINER), e a conta da aplicação só tem `SELECT` nas tabelas do fórum. O autor edita a própria mensagem por 15 minutos (o texto anterior vai para `forum_post_revisions`) e oculta mensagens e tópicos seus a qualquer momento; a equipe da disciplina oculta qualquer mensagem ou tópico informando o motivo, que a turma vê. Nada é apagado (triggers recusam `DELETE`). Mensagens ocultas chegam sem texto para quem não é o autor nem da equipe; tópicos ocultos somem para os alunos e não aceitam respostas. O texto é puro: a Web e o app o exibem escapado; Markdown depende da aprovação do sanitizador (pendente).

Os indicadores de risco seguem uma regra estatística explicável (`RiskPolicy`, no Domain), sem aprendizado de máquina. O repositório reúne, por aluno ativo da disciplina, progresso, dias de matrícula, dias sem atividade (última conclusão de atividade ou envio de avaliação), nota (último lançamento da equipe ou melhor tentativa, como no desempenho) e frequência lançada. Pontuação: 14 dias ou mais sem atividade, 35 (de 7 a 13, 20); menos de 25% de progresso após 14 dias de matrícula, 25; nota abaixo do mínimo de aprovação (`GradingPolicy`), 25; frequência abaixo de 75%, 15; limite de 100. Nível alto a partir de 60 e médio a partir de 30; disciplina concluída com nota suficiente não pontua. Cada ponto tem o motivo em texto. Só a equipe com vínculo na disciplina acessa `GET /courses/{id}/risk`; a política de privacidade explica o uso e o direito de revisão (LGPD, art. 20).
