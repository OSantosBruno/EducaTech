# MER, modelo lógico e modelo físico

## Modelo conceitual (MER)

Um usuário pode possuir perfil pessoal, matrículas e tentativas de avaliação. Professores vinculam-se às disciplinas. Um curso contém módulos e avaliações; um módulo contém aulas. Uma avaliação contém questões e sessões cronometradas; questões não respondidas recebem zero. A conclusão relaciona aluno, aula e ciclo de estudo; uma conclusão desfeita sai do progresso, mas fica registrada em histórico próprio. Notas/frequências lançadas pela equipe e certificados têm histórico próprio. Domínios de e-mail definem o perfil inicial do cadastro público. Sessões de autenticação e operações de sincronização são entidades técnicas; a auditoria registra mudanças sem armazenar credenciais.

```mermaid
erDiagram
    USUARIO ||--o{ MATRICULA : realiza
    CURSO ||--o{ MATRICULA : recebe
    CURSO ||--o{ MODULO : organiza
    MODULO ||--o{ AULA : contem
    USUARIO ||--o{ CONCLUSAO : registra
    AULA ||--o{ CONCLUSAO : recebe
    CURSO ||--o{ AVALIACAO : possui
    AVALIACAO ||--|{ QUESTAO : contem
    QUESTAO ||--|{ ALTERNATIVA : oferece
    USUARIO ||--o{ TENTATIVA : submete
    AVALIACAO ||--o{ TENTATIVA : recebe
    TENTATIVA ||--|{ RESPOSTA : registra
    QUESTAO ||--o{ RESPOSTA : identifica
    ALTERNATIVA ||--o{ RESPOSTA : selecionada
    USUARIO ||--o{ SESSAO : autentica
    USUARIO ||--o{ OPERACAO_SYNC : envia
    AULA ||--o{ OPERACAO_SYNC : identifica
    USUARIO ||--o| PERFIL : possui
    USUARIO ||--o{ PROFESSOR_CURSO : leciona
    CURSO ||--o{ PROFESSOR_CURSO : recebe
    USUARIO ||--o{ LANCAMENTO : recebe
    CURSO ||--o{ LANCAMENTO : refere
    USUARIO ||--o{ CERTIFICADO : conquista
    CURSO ||--o{ CERTIFICADO : identifica
    AVALIACAO ||--o{ SESSAO_PROVA : inicia
    USUARIO ||--o{ SESSAO_PROVA : responde
    SESSAO_PROVA ||--o{ RASCUNHO : salva
    QUESTAO ||--o{ RASCUNHO : identifica
    USUARIO ||--o{ AVISO : publica
    USUARIO ||--o{ EVENTO : agenda
    USUARIO ||--o{ CONCLUSAO_DESFEITA : desfaz
    AULA ||--o{ CONCLUSAO_DESFEITA : refere
    SESSAO_PROVA ||--|{ QUESTAO_SORTEADA : sorteia
    QUESTAO ||--o{ QUESTAO_SORTEADA : aparece
    QUESTAO |o--o| QUESTAO : "nova versao de"
    USUARIO ||--o{ TOKEN_EMAIL : recebe
    USUARIO ||--o{ FILA_EMAIL : destinatario
    USUARIO ||--o{ NOTIFICACAO : recebe
    DOMINIO_EMAIL {
        string dominio
        string perfil_inicial
    }
```

O MER descreve as cardinalidades válidas do negócio. A criação transacional pela API impede publicar avaliações vazias e alternativas sem resposta correta. Nem toda cardinalidade mínima de coleção é traduzida em FK: uma FK garante existência do pai, não exige filhos.

Desde a versão 009, a avaliação é um **banco de questões**: cada sessão de prova sorteia um subconjunto (ou todas) e guarda o resultado em QUESTAO_SORTEADA. Editar uma questão cria uma nova versão ligada à anterior, que é arquivada; respostas antigas continuam apontando para a versão respondida. TOKEN_EMAIL (confirmação e recuperação de senha) e FILA_EMAIL (outbox) são entidades técnicas da conta.

Desde a versão 014, cada curso tem cor e ícone de capa (listas fixas) e cada usuário recebe NOTIFICACAO interna quando sai um aviso, um evento do calendário, uma resposta em tópico do fórum de que participa, uma nota ou frequência lançada para ele ou o seu certificado. As notificações são geradas por triggers; a aplicação só as lê e marca como lidas.

## Modelo lógico e dicionário

Schema `saai`. `PK` = chave primária; `FK` = estrangeira; `UQ` = candidata única. Identificadores de negócio são UUIDs; timestamps usam `timestamptz` e os clientes recebem UTC. O PostgreSQL gera UUIDs com `gen_random_uuid()` sem extensão adicional nas versões adotadas.

| Relação              | Atributos principais e chaves                                                                                                                                          |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| users                | **id PK**, name varchar(120), **email UQ** varchar(254), password_hash text, role varchar(16), active bool, pending_approval bool, email_confirmed_at, token_version int, created_at, updated_at; CHECK: conta pendente nunca ativa |
| courses              | **id PK**, title varchar(160), description varchar(4000), published bool, color varchar(16) (violet, indigo, blue, teal, green, amber, rose ou slate; padrão violet), icon varchar(16) (book-open, code-xml, database, palette, cpu, cloud, network ou brain; padrão book-open), created_at, updated_at |
| modules              | **id PK**, **course_id FK courses**, title varchar(160), position int; **UQ(course_id,position)**                                                                      |
| lessons              | **id PK**, **module_id FK modules**, title varchar(160), content text, position int; **UQ(module_id,position)**, created_at, updated_at                                |
| enrollments          | **id PK**, **user_id FK users**, **course_id FK courses**, enrolled_at; **UQ(user_id,course_id)**                                                                      |
| lesson_progress      | **PK(user_id,lesson_id,learning_cycle)**, FKs users/lessons, completed_at                                                                                              |
| sync_operations      | **PK(user_id,operation_id)**, **lesson_id FK lessons**, learning_cycle, kind ('complete' ou 'undo'), processed_at                                                     |
| assessments          | **id PK**, **course_id FK courses**, title varchar(160), draw_count int (1–50, vazio = todas), shuffle_options bool, created_at, updated_at                             |
| questions            | **id PK**, **assessment_id FK assessments**, prompt varchar(4000), explanation varchar(2000), position int, version int, **previous_version_id FK questions** (UQ), archived bool, created_at; **UQ parcial(assessment_id,position) das não arquivadas** |
| question_options     | **id PK**, **question_id FK questions**, text varchar(2000), is_correct bool, position smallint; **UQ(question_id,id)**; imutável                                      |
| attempts             | **id PK**, **user_id FK users**, **assessment_id FK assessments**, operation_id, request_hash char(64), score numeric(5,2), submitted_at; **UQ(user_id,operation_id)** |
| answers              | **PK(attempt_id,question_id)**, FKs attempts/questions, option_id; **FK(question_id,option_id) question_options(question_id,id)**                                      |
| refresh_tokens       | **token_hash PK** char(64), **user_id FK users**, family_id uuid, created_at, expires_at, revoked_at                                                                   |
| audit_log            | **id PK** bigint identity, occurred_at, actor_id uuid, table_name, record_id, action, old_data/new_data jsonb                                                          |
| schema_versions      | **version PK** int, applied_at                                                                                                                                         |
| user_profiles        | **user_id PK/FK users**, **cpf UQ** opcional, phone, address, city, state, postal_code                                                                                 |
| course_teachers      | **PK(course_id,user_id)**, FKs courses/users                                                                                                                           |
| academic_adjustments | **id PK**, FKs user_id/course_id/actor_id, score 0–100, attendance opcional 0–100, reason, created_at                                                                  |
| assessment_sessions  | **id PK**, FKs user_id/assessment_id/attempt_id, started_at, deadline, closed_at, submitted_request_hash; UQ parcial de sessão aberta por aluno/avaliação              |
| assessment_drafts    | **PK(session_id,question_id)**, FKs sessions/questions; FK composta (question_id,option_id)                                                                            |
| announcements        | **id PK**, **author_id FK users**, title, content, created_at                                                                                                          |
| calendar_events      | **id PK**, **author_id FK users**, title, description, starts_at, ends_at, created_at                                                                                  |
| certificates         | **id PK**, FKs user_id/course_id, learning_cycle, student_name, course_title, workload_hours, issued_at; **UQ(user_id,course_id,learning_cycle)**                      |
| email_domains        | **id PK**, **domain UQ** varchar(253), role ('Student' ou 'Teacher'), created_at                                                                                      |
| lesson_completion_reversals | **id PK**, FKs user_id/lesson_id, learning_cycle, completed_at, reverted_at, operation_id; **UQ(user_id,operation_id)**; imutável                             |
| assessment_session_questions | **PK(session_id,question_id)**, FKs sessions/questions, position; **UQ(session_id,position)**; imutável                                                         |
| email_tokens         | **id PK**, **user_id FK users**, purpose ('confirm' ou 'reset'), **token_hash UQ** char(64), created_at, expires_at, used_at                                           |
| email_outbox         | **id PK**, **user_id FK users**, template ('confirm_email', 'password_reset' ou 'account_exists'), created_at, attempts, next_attempt_at, sent_at, failed_at, last_error |
| login_failures       | email_hash char(64) (SHA-256 do e-mail normalizado, existindo conta ou não), failed_at; índice (email_hash, failed_at); falhas com mais de 1 dia são descartadas ao registrar novas |
| forum_topics         | **id PK**, **course_id FK courses**, **author_id FK users**, title varchar(160), created_at, last_post_at, hidden_at, hidden_by FK users, hidden_reason varchar(300); índice (course_id, last_post_at); sem DELETE |
| forum_posts          | **id PK**, **topic_id FK forum_topics**, **author_id FK users**, body varchar(4000), created_at, edited_at, hidden_at, hidden_by FK users, hidden_reason; sem DELETE |
| forum_post_revisions | **id PK** identity, **post_id FK forum_posts**, body, replaced_at; imutável (texto anterior de cada edição) |
| notifications        | **id PK**, **user_id FK users**, kind ('notice', 'forum_reply', 'grade', 'certificate' ou 'calendar'), title varchar(160), body varchar(300), link varchar(200) (rota da Web), target_id uuid (tópico, certificado ou disciplina; null para aviso e evento), created_at, read_at; índices (user_id, created_at DESC) e parcial das não lidas por user_id; sem DELETE |

Extensões das relações iniciais: `users.registration_number` gerado/UQ; `courses.sequential/workload_hours`; `modules.available_from`; `lessons.archived`; `enrollments.learning_cycle`; `sync_operations.learning_cycle`; `assessments.time_limit_minutes/prerequisite_lesson_id FK lessons`; `questions.image_path/image_alt`; na versão 008, `users.pending_approval` e `sync_operations.kind`; na versão 009, as colunas de banco de questões, sorteio e confirmação de e-mail acima.

`email_domains` não tem FK: é uma lista de configuração. Domínios fora da lista concedem o perfil de aluno; o domínio institucional concede professor sem disciplinas. Coordenador e administrador nunca vêm do domínio (CHECK). Contas pendentes da V1.3 continuam dependendo da aprovação do administrador.

`email_tokens` guarda só o hash SHA-256 do token; o valor original existe apenas no e-mail. `email_outbox` não guarda endereço nem token: o endereço é lido do cadastro no envio e o token é gerado nessa hora. Nenhuma das duas tabelas é auditada.

`role` é um domínio fechado por CHECK, sem atributos adicionais dependentes do papel. Não há tabela de papéis com descrições duplicadas. `actor_id` não possui FK propositalmente: a trilha histórica continua válida independentemente da política futura de anonimização de contas. `operation_id` é único por usuário e tipo de operação, não um identificador global entre todos os dispositivos.

## Normalização

- **1FN:** colunas operacionais são atômicas; alternativas e respostas são linhas próprias, não listas de texto. JSONB é utilizado apenas na trilha técnica de auditoria e como parâmetro de procedure, não como substituto das relações.
- **2FN:** atributos de `lesson_progress`, `sync_operations` e `answers` dependem da chave composta completa.
- **3FN:** dados operacionais do usuário/curso/módulo ficam em suas relações próprias. Progresso percentual é calculado pela view, sem duplicação. Certificados guardam snapshots históricos deliberados de nome, título e carga horária para manter a emissão verificável após alterações cadastrais.

`attempts.score` é um resultado histórico da regra de correção, mantido imutável para rastreabilidade. `request_hash` é um fingerprint técnico SHA-256 do pedido canônico para detectar reuso conflitante da chave de idempotência; não duplica o conjunto de respostas. Auditoria é uma projeção histórica deliberada dos registros, separada do modelo operacional normalizado.

## Modelo físico e instalação

O DDL físico integral, com tipos, CHECKs, FKs, índices, views e triggers, é `database/001_schema.sql`. Os demais arquivos completam a instalação:

1. `001_schema.sql`: estrutura e integridade.
2. `002_procedures.sql`: regras críticas e relatórios.
3. `003_seed.sql`: cinco disciplinas, seis aulas e uma avaliação demonstrativa; nenhuma conta ou senha fixa.
4. `004_permissions.sql`: conta de execução com privilégios reduzidos.
5. `005_academic_features.sql`: perfil, vínculos, ciclos, ajustes acadêmicos, avisos, eventos e certificados.
6. `006_timed_assessments.sql`: sessões, rascunhos e prazo de avaliações.
7. `007_original_content.sql`: conteúdo e quiz recuperados do protótipo original.
8. `008_access_and_study_flow.sql`: domínios de e-mail, contas pendentes de aprovação e desfazer conclusão de atividade.
9. `009_question_bank_and_email.sql`: banco de questões com versionamento, sorteio por sessão, correção comentada, confirmação de e-mail e recuperação de senha.
10. `010_security_hardening.sql`: limite de tentativas de login por conta, aviso de cadastro com e-mail existente, correção executada como proprietária (`sp_submit_timed_assessment` SECURITY DEFINER) e retirada da escrita direta de `educatech_app` em `attempts`/`answers` e do relatório antigo sem filtro de vínculo.
11. `011_attempt_limit_and_access.sql`: `assessments.max_attempts` (1 a 20, padrão 3) conferido em `fn_start_assessment`; envio sem respostas recusado dentro do prazo em `sp_submit_timed_assessment`; troca de perfil só por `sp_set_user_access` (SECURITY DEFINER), com `educatech_app` limitado a `UPDATE (name, password_hash, token_version, email_confirmed_at)` em `users`; trigger `tr_users_insert_role` impede a aplicação de criar administrador ou coordenador.
12. `012_account_anonymization.sql`: `users.anonymized_at` (conta anonimizada nunca ativa) e `sp_anonymize_user` (SECURITY DEFINER): apaga `user_profiles` e as falhas de login do e-mail, substitui nome e e-mail, troca a senha por uma aleatória, revoga sessões, links e e-mails pendentes; tentativas, notas e certificados não são tocados. `sp_set_user_access` passa a recusar contas anonimizadas.
13. `013_course_forum.sql`: fórum por disciplina (`forum_topics`, `forum_posts`, `forum_post_revisions`), `fn_forum_member` e procedures `sp_forum_create_topic`, `sp_forum_reply`, `sp_forum_edit_post`, `sp_forum_hide_post`, `sp_forum_hide_topic` (SECURITY DEFINER); a aplicação só lê as tabelas. Os indicadores de risco não precisam de tabela: são calculados na consulta.
14. `014_course_appearance_and_notifications.sql`: `courses.color`/`courses.icon` (NOT NULL, CHECK nas listas fixas). **Altera dados existentes (aprovado pelo grupo):** as disciplinas já cadastradas recebem cores distintas pela ordem do título (ciclo das 8 cores) e um ícone pela palavra-chave do título (Computação → cpu; Design → palette; Dados/Banco → database; Sistemas/Programação → code-xml; Redes/T.I/Tecnologia da Informação → network; Nuvem → cloud; Inteligência → brain; demais → book-open); essa atualização passa pelos triggers de `updated_at` e de auditoria. Cria `fn_search_key` (minúsculas e sem acentos, usada pela busca global, sem extensão nova), a tabela `notifications` e os triggers de notificação (`SECURITY DEFINER`, `search_path` fixo); `educatech_app` recebe só SELECT e `UPDATE (read_at)` em `notifications`.

Com PostgreSQL 16+ e um banco vazio já criado:

```powershell
psql -h localhost -U postgres -d educatech -f database/install.sql
```

`install.sql` é um script do cliente **psql**, com `\ir` para todos os arquivos, de 001 a 014. Para executar por driver SQL ou ferramenta gráfica em banco vazio, aplique os arquivos em ordem. Cada arquivo possui transação. A versão 005 substitui a chave de conclusões e a procedure correspondente, preservando os registros. As versões 008 e 009 só acrescentam colunas, tabelas e rotinas: contas existentes mantêm perfil e situação e ficam com o e-mail confirmado; sessões de prova abertas antes da 009 passam a usar todas as questões existentes até serem encerradas. A versão 014 só altera, nos registros existentes, a cor e o ícone das disciplinas. Não reaplique manualmente em banco existente: `.NET --migrate` consulta `schema_versions` e aplica somente as versões pendentes sob advisory lock.

Depois da instalação, configure LOGIN e senha do papel `educatech_app` por provisionamento seguro. O Compose faz isso na inicialização do PostgreSQL. Um banco local pode usar o comando interativo `\password educatech_app` no psql, seguido de `ALTER ROLE educatech_app LOGIN`. Não utilize a conexão de proprietário na API permanente.

## Procedures e consulta de alto volume

| Objeto                                                                              | Regra / otimização                                                                                              |
| ----------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| sp_enroll(user,course)                                                              | Exige aluno ativo e curso publicado; matrícula única; reenvio não duplica                                       |
| sp_complete_lesson(user,lesson,operation,cycle=1)                                   | Confere vínculo, sequência, liberação e ciclo; operação já processada devolve sucesso sem repetir o efeito, mesmo que a conclusão tenha sido desfeita depois |
| fn_undo_blocker(user,lesson)                                                        | Regra única do desfazer: nada concluído, certificado emitido no ciclo ou, em disciplina sequencial, atividade posterior já concluída |
| sp_undo_lesson_completion(user,lesson,operation,cycle)                              | Desfaz a conclusão do ciclo atual com idempotência por operação; registra o histórico em `lesson_completion_reversals`; `SECURITY DEFINER` |
| sp_submit_assessment(user,assessment,operation,answers,INOUT attempt)               | Correção antiga, sem sessão nem sorteio; desde a 009 a conta da aplicação não pode mais executá-la |
| sp_management_report(INOUT result,limit,offset)                                     | Retorna JSONB agregado, página limitada a 100; a API usa 50                                                     |
| fn_management_report(limit,offset)                                                  | Seleciona a página de cursos antes de agregar matrículas/progresso/notas, evitando multiplicação de linhas      |
| v_enrollment_progress                                                               | Calcula total, aulas concluídas e percentual; sem progresso editável pelo cliente                               |
| fn_management_report(user,limit,offset)                                             | Restringe ao escopo do professor antes de paginar/agregar; versão usada pela API                                |
| fn_start_assessment(user,assessment)                                                | Cria/retoma sessão única com prazo do servidor e pré-requisito; sorteia `draw_count` questões ativas (ou todas) na mesma transação |
| sp_submit_timed_assessment(user,assessment,operation,answers,session,INOUT attempt) | Corrige só as questões sorteadas na sessão (em branco valem zero); depois do prazo usa somente rascunhos salvos; preserva idempotência |
| sp_save_question(assessment,replaces,prompt,explanation,options,INOUT question)     | Cria questão ou nova versão: arquiva a anterior, mantém a posição e a imagem, grava alternativas na ordem |
| sp_archive_question(question)                                                       | Arquiva sem apagar; recusa se o banco ficar menor que `draw_count`                                              |
| sp_configure_assessment(assessment,title,time,draw,shuffle)                         | Atualiza título, duração e sorteio; recusa sorteio maior que o banco de questões ativas                         |
| fn_attempt_review(user,attempt)                                                     | Correção comentada da tentativa: questões sorteadas, alternativa escolhida, correta e explicação               |
| sp_restart_course(user,course)                                                      | Avança ciclo, encerra sessões abertas, preserva histórico                                                       |
| try_issue_certificate(user,course)                                                  | Emite snapshot imutável após conclusão e aprovação; acionada por triggers                                       |
| fn_search_key(text)                                                                 | `lower()` + `translate()` das letras acentuadas (funciona também em banco com locale C); usada nos dois lados do `LIKE ... ESCAPE '\'` da busca, com `%`, `_` e `\` escapados pela aplicação |

Exemplo da interface usada pelo Npgsql (valores sempre parametrizados na aplicação):

```sql
CALL saai.sp_enroll('UUID-ALUNO'::uuid,'UUID-CURSO'::uuid);
CALL saai.sp_complete_lesson('UUID-ALUNO'::uuid,'UUID-AULA'::uuid,'UUID-OPERACAO'::uuid);
CALL saai.sp_management_report(NULL::jsonb,50,0);
-- Uma consulta diagnóstica; execute com dados representativos, fora de horários críticos.
EXPLAIN (ANALYZE, BUFFERS) SELECT * FROM saai.fn_management_report(50,0);
```

Os UUIDs acima são marcadores e devem ser substituídos. Consultas por matrícula usam o índice único `(user_id,course_id)` e o índice inverso por curso. Histórico usa `(user_id,submitted_at DESC)`; alternativas usam FK e índice de uma única correta por questão. Relatório calcula média de **todas** as tentativas, não a melhor tentativa. Cursos sem avaliação têm nota `null`, distinguindo ausência de nota de nota zero. A paginação por OFFSET é suficiente para a base acadêmica; grandes offsets e agregações frequentes devem ser medidos antes de adotar cursor ou visão materializada.

## Triggers, integridade e auditoria

`require_enrollment` verifica o vínculo entre aula e matrícula mesmo em uma inserção SQL direta. `validate_answer_assessment` verifica se a questão pertence à avaliação da tentativa. A FK composta impede escolher alternativa de outra questão. O trigger diferido de alternativas exige de duas a seis opções e uma correta no fechamento da transação.

`touch_updated_at` automatiza timestamps. `audit_change` registra criação/alteração de usuários, cursos, matrículas e conclusões, além de novas tentativas, com actor definido via `set_config(...,true)` dentro da mesma transação. Campos de usuário são reduzidos a id, role e active na auditoria: não há senha, hash, refresh token ou e-mail nessa trilha. Tentativas, respostas e auditoria rejeitam alterações/exclusões por trigger. FKs utilizam RESTRICT para preservar o histórico; usuários são desativados logicamente.

Os triggers complementam FKs; não substituem integridade referencial declarativa. O superusuário de manutenção é uma fronteira de confiança: ele pode administrar o banco. A conta da aplicação não é superusuária e não pode desativar triggers ou truncar tabelas.

A versão 005 audita também vínculos de professores, atividades, lançamentos, avisos e eventos. Ajustes e certificados rejeitam alterações/exclusões; a conta de runtime só consulta certificados e a emissão é feita por função com `SECURITY DEFINER` e `search_path` fixo. Dados de contato/CPF não são copiados à auditoria. Arquivamento não apaga conclusões de atividades removidas da apresentação.

A versão 008 acrescenta `protect_certified_progress`: nenhuma conclusão de um ciclo com certificado emitido pode ser removida, nem por SQL direto. `email_domains` e `lesson_completion_reversals` são auditadas; o histórico de conclusões desfeitas rejeita alterações/exclusões. A conta de runtime não tem DELETE em `lesson_progress`: o desfazer passa obrigatoriamente pela procedure.

A versão 009 acrescenta: `protect_question_content` (o conteúdo da questão é imutável; só o arquivamento, sem volta), alternativas e questões sorteadas imutáveis, `require_drawn_question` (rascunho só de questão sorteada) e `enqueue_confirmation_email` (cadastro sem confirmação gera a mensagem na fila na mesma transação). Questões e avaliações passam a ser auditadas.

A versão 014 acrescenta os triggers de notificação, todos `AFTER INSERT`, `SECURITY DEFINER` e com `search_path` fixo. Nenhum notifica conta inativa ou anonimizada, e nenhum texto leva nota, frequência, CPF, e-mail ou nome de pessoa:

| Trigger (tabela)                            | Quem recebe                                                                                         | Título / rota                                         |
| ------------------------------------------- | --------------------------------------------------------------------------------------------------- | ----------------------------------------------------- |
| `tr_announcements_notify` (announcements)   | Todas as contas ativas, menos o autor                                                               | "Novo aviso: {título}" / `#avisos`                    |
| `tr_calendar_notify` (calendar_events)      | Todas as contas ativas, menos o autor                                                               | "Novo evento: {título}" / `#calendario`               |
| `tr_forum_posts_notify` (forum_posts)       | Só respostas (não a mensagem que abre o tópico): autor do tópico e quem já escreveu nele, sem repetir, menos quem respondeu; só quem ainda participa do fórum (`fn_forum_member`) | "Nova resposta em: {tópico}" / `#topico/{id}` |
| `tr_adjustments_notify` (academic_adjustments) | O aluno do lançamento                                                                            | "Nota lançada em {disciplina}" / `#desempenho`        |
| `tr_certificates_notify` (certificates)     | O aluno do certificado                                                                              | "Certificado emitido: {disciplina}" / `#certificado/{id}` |

`notifications` rejeita exclusão (`protect_history`); a conta da aplicação não insere nem altera outra coluna além de `read_at`, e só marca as notificações do próprio usuário.
