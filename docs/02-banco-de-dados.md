# MER, modelo lógico e modelo físico

## Modelo conceitual (MER)

Um usuário pode possuir perfil pessoal, matrículas e tentativas de avaliação. Professores vinculam-se às disciplinas. Um curso contém módulos e avaliações; um módulo contém aulas. Uma avaliação contém questões e sessões cronometradas; questões não respondidas recebem zero. A conclusão relaciona aluno, aula e ciclo de estudo; uma conclusão desfeita sai do progresso, mas fica registrada em histórico próprio. Notas/frequências lançadas pela equipe e certificados têm histórico próprio. Domínios de e-mail definem o perfil inicial do cadastro público. Sessões de autenticação e operações de sincronização são entidades técnicas; a auditoria registra mudanças sem armazenar credenciais.

```mermaid
erDiagram
    USUARIO ||--o{ MATRICULA : realiza
    CURSO ||--o{ MATRICULA : recebe
    MATRICULA ||--o{ ALTERACAO_MATRICULA : preserva
    USUARIO ||--o{ ALTERACAO_MATRICULA : realiza
    USUARIO ||--o{ DEPENDENTE : cadastra
    CURSO ||--o{ MODULO : organiza
    MODULO ||--o{ AULA : contem
    USUARIO ||--o{ CONCLUSAO : registra
    AULA ||--o{ CONCLUSAO : recebe
    CURSO ||--o{ AVALIACAO : possui
    AVALIACAO ||--|{ QUESTAO : contem
    QUESTAO ||--|{ ALTERNATIVA : oferece
    USUARIO ||--o{ TENTATIVA : submete
    AVALIACAO ||--o{ TENTATIVA : recebe
    TENTATIVA ||--o{ RESPOSTA : registra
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
    USUARIO ||--o{ TOPICO_FORUM : cria
    CURSO ||--o{ TOPICO_FORUM : organiza
    TOPICO_FORUM ||--|{ MENSAGEM_FORUM : contem
    USUARIO ||--o{ MENSAGEM_FORUM : escreve
    MENSAGEM_FORUM ||--o{ REVISAO_FORUM : preserva
    CURSO ||--o{ TURMA : oferece
    TURMA ||--o{ VINCULO_TURMA : recebe
    USUARIO ||--o{ VINCULO_TURMA : participa
    TURMA ||--o{ ENCONTRO : organiza
    USUARIO ||--o{ ENCONTRO : registra
    ENCONTRO ||--o{ REGISTRO_PRESENCA : recebe
    USUARIO ||--o{ REGISTRO_PRESENCA : frequenta
    USUARIO ||--o{ REGISTRO_PRESENCA : lanca
    AULA ||--o{ ANEXO_ATIVIDADE : oferece
    USUARIO ||--o{ ANEXO_ATIVIDADE : publica
    ANEXO_ATIVIDADE ||--|| ARQUIVO_ANEXO : armazena
    AULA {
        string content_format
    }
    MENSAGEM_FORUM {
        string content_format
    }
    REVISAO_FORUM {
        string content_format
    }
    DOMINIO_EMAIL {
        string dominio
        string perfil_inicial
    }
```

O MER descreve as cardinalidades válidas do negócio. A criação transacional pela API impede publicar avaliações vazias e alternativas sem resposta correta. Nem toda cardinalidade mínima de coleção é traduzida em FK: uma FK garante existência do pai, não exige filhos.

Desde a versão 009, a avaliação é um **banco de questões**: cada sessão de prova sorteia um subconjunto (ou todas) e guarda o resultado em QUESTAO_SORTEADA. Editar uma questão cria uma nova versão ligada à anterior, que é arquivada; respostas antigas continuam apontando para a versão respondida. TOKEN_EMAIL (confirmação e recuperação de senha) e FILA_EMAIL (outbox) são entidades técnicas da conta.

Desde a versão 022, aulas e mensagens registram o formato explícito `plain` ou `markdown`; revisões preservam o formato anterior junto do texto. O HTML sanitizado é derivado na leitura autorizada, não armazenado como segunda fonte. A migração não converte nem reescreve os conteúdos existentes.

Desde a versão 014, cada curso tem cor e ícone de capa (listas fixas) e cada usuário recebe NOTIFICACAO interna quando sai um aviso, um evento do calendário, uma resposta em tópico do fórum de que participa, uma nota ou frequência lançada para ele ou o seu certificado. As notificações são geradas por triggers; a aplicação só as lê e marca como lidas.

## Modelo lógico e dicionário

Schema `saai`. `PK` = chave primária; `FK` = estrangeira; `UQ` = candidata única. Identificadores de negócio são UUIDs; timestamps usam `timestamptz` e os clientes recebem UTC. O PostgreSQL gera UUIDs com `gen_random_uuid()` sem extensão adicional nas versões adotadas.

| Relação              | Atributos principais e chaves                                                                                                                                          |
| -------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| users                | **id PK**, name varchar(120), **email UQ** varchar(254), password_hash text, role varchar(16), active bool, pending_approval bool, email_confirmed_at, token_version int, anonymized_at timestamptz, created_at, updated_at; CHECKs: conta pendente ou anonimizada nunca ativa |
| courses              | **id PK**, title varchar(160), description varchar(4000), published bool, color varchar(16) (violet, indigo, blue, teal, green, amber, rose ou slate; padrão violet), icon varchar(16) (book-open, code-xml, database, palette, cpu, cloud, network ou brain; padrão book-open), created_at, updated_at |
| modules              | **id PK**, **course_id FK courses**, title varchar(160), position int; **UQ(course_id,position)**                                                                      |
| lessons              | **id PK**, **module_id FK modules**, title varchar(160), content text, content_format varchar(16) ('plain' ou 'markdown', padrão 'plain'), position int; **UQ(module_id,position)**, created_at, updated_at |
| enrollments          | **id PK**, **user_id FK users**, **course_id FK courses**, enrolled_at, learning_cycle, cancelled_at opcional; **UQ(user_id,course_id)**; cancelamento e rematrícula preservam a mesma linha |
| lesson_progress      | **PK(user_id,lesson_id,learning_cycle)**, FKs users/lessons, completed_at                                                                                              |
| sync_operations      | **PK(user_id,operation_id)**, **lesson_id FK lessons**, learning_cycle, kind ('complete' ou 'undo'), processed_at                                                     |
| assessments          | **id PK**, **course_id FK courses**, title varchar(160), draw_count int (1–50, vazio = todas), shuffle_options bool, max_attempts int (1–20, padrão 3), created_at, updated_at |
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
| forum_posts          | **id PK**, **topic_id FK forum_topics**, **author_id FK users**, body varchar(4000), content_format varchar(16) ('plain' ou 'markdown', padrão 'plain'), created_at, edited_at, hidden_at, hidden_by FK users, hidden_reason; sem DELETE |
| forum_post_revisions | **id PK** identity, **post_id FK forum_posts**, body, content_format varchar(16), replaced_at; texto e formato anteriores imutáveis, inclusive ao mudar somente o formato |
| notifications        | **id PK**, **user_id FK users**, kind ('notice', 'forum_reply', 'grade', 'certificate', 'calendar' ou, desde a 025, 'account'), title varchar(160), body varchar(300), link varchar(200) (rota da Web), target_id uuid (tópico, certificado ou disciplina; null para aviso, evento e lembrete de conta), created_at, read_at; índices (user_id, created_at DESC) e parcial das não lidas por user_id; sem DELETE |
| cohorts              | **id PK**, **course_id FK courses** imutável, title varchar(160), description varchar(2000), archived, created_at, updated_at; UQ parcial (course_id, lower(trim(title))) das não arquivadas |
| cohort_members       | **id PK**, **cohort_id FK cohorts**, **user_id FK users**, joined_at, left_at opcional; UQ parcial (cohort_id,user_id) onde left_at é null; cada readmissão cria novo episódio |
| class_meetings       | **id PK**, **cohort_id FK cohorts** imutável, starts_at, title varchar(160), content varchar(4000), archived, **created_by FK users**, created_at, updated_at; sem DELETE; data não muda após chamada |
| class_attendance_records | **id PK**, **meeting_id FK class_meetings**, **user_id FK users**, present boolean, reason varchar(500), **created_by FK users**, created_at; imutável; cada correção acrescenta um registro, sem sobrescrever o anterior |
| lesson_attachments | **id PK**, **lesson_id FK lessons**, file_name varchar(180), byte_length int (1–10485760), **created_by FK users**, created_at, archived; identidade e autoria imutáveis; arquivo sem DELETE |
| lesson_attachment_files | **attachment_id PK/FK lesson_attachments**, content bytea (PDF de até 10 MiB); conteúdo imutável, sem leitura irrestrita pela conta da API |
| enrollment_changes | **id PK**, **enrollment_id FK enrollments**, kind ('cancelled' ou 'reactivated'), occurred_at, **actor_id FK users**; eventos imutáveis, apenas transições reais |
| dependents | **id PK**, **owner_id FK users**, name varchar(120), relationship varchar(80) opcional, archived, created_at, updated_at, removed_at opcional; nome pode ser null somente após remoção dos dados pessoais |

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

O modelo físico completo é o conjunto ordenado das migrações `database/001_schema.sql` a `database/025_optional_email_confirmation.sql`, incluindo tipos, CHECKs, FKs, índices, views, procedures, funções, triggers e permissões. A instalação é composta pelos seguintes arquivos:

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
15. `015_personal_data_export.sql`: cria `fn_personal_forum_revisions(user)` (`SECURITY DEFINER`, `search_path` fixo), que retorna somente revisões de mensagens do titular. A conta da API recebe apenas EXECUTE, sem SELECT irrestrito em `forum_post_revisions`. Não altera registros nem a política de retenção; o MER e as tabelas físicas permanecem os mesmos, com os relacionamentos de fórum representados acima.
16. `016_hide_removed_user_forum.sql`: o trigger `tr_users_hide_removed_forum` chama `hide_removed_user_forum` após a primeira definição de `users.anonymized_at`. Oculta tópicos e mensagens do titular na mesma transação da exclusão, preservando corpos, revisões e motivos de moderação já registrados. A função tem `SECURITY DEFINER` e `search_path` fixo; não há limpeza retroativa de contas já excluídas nem mudança nas tabelas do MER/modelo lógico.
17. `017_cohorts.sql`: cria turmas por disciplina e episódios de participação. Exige aluno ativo já matriculado, sem matricular automaticamente. As procedures `sp_cohort_create`, `sp_cohort_update`, `sp_cohort_archive`, `sp_cohort_add_member` e `sp_cohort_remove_member` revalidam o escopo da equipe no banco. Locks da turma serializam edição, arquivo e participantes; triggers preservam identidade/histórico e impedem DELETE físico. A conta de runtime recebe SELECT e EXECUTE das rotinas, não DML direto. Nenhum registro anterior é convertido ou movido.
18. `018_class_diary.sql`: cria encontros por turma e registros imutáveis de presença/ausência. Rotinas revalidam o escopo docente, turma/aula ativas, vínculo do aluno e horário realizado. Correções acrescentam registros justificados; a situação atual é o último lançamento por aluno/encontro. Sem conversão de dados e sem alterar a nota ou frequência manual preexistente.
19. `019_lesson_attachments.sql`: materiais PDF por atividade, com metadados e bytes separados. Inclusão atômica, arquivamento sem apagar o arquivo, autorização por disciplina e disponibilidade da atividade; leitura dos bytes por função autorizada. Auditoria não copia nome ou conteúdo do arquivo. Não move dados existentes.
20. `020_enrollment_cancellation.sql`: cancelamento lógico, histórico imutável de transições e reativação da mesma matrícula. Retira acesso operacional e encerra os episódios de turma, inclusive arquivada, sem alterar notas, progresso, tentativas ou certificados. Não converte matrículas anteriores nem reinicia o ciclo.
21. `021_dependents.sql`: cadastro privado de dependentes sem conta ou vínculo acadêmico. Arquivamento preserva o cadastro; a exclusão futura da conta titular remove efetivamente nome e vínculo, inclusive de dependentes arquivados, na mesma transação. Auditoria exclui esses dados pessoais; não há limpeza retroativa de contas já excluídas.
22. `022_rich_text.sql`: formato opt-in de atividades/mensagens e formato anterior das revisões. Padrão `plain` sem UPDATE de textos ou seeds. Publicação/edição do fórum valida o formato no banco; mudar corpo ou formato cria uma única revisão anterior. A leitura própria de revisões mantém o escopo e os privilégios restritos.
23. `023_question_bank_content.sql`: banco de questões objetivas dos cadernos CQA/UNIP e Enade, com 174 questões distribuídas sem repetição em três novas avaliações "Banco de questões — Parte 1/2/3" por disciplina (ADS 32, Ciência da Computação 38, Design Gráfico 28, Infraestrutura e Segurança da Informação 38, Engenharia da Computação 38). Cada questão tem gabarito único, correção comentada com a fonte e, quando essencial, figura recortada do caderno em `frontend/assets/question-*.png` com descrição acessível. A disciplina `10000000-…-04` passa de "Tecnologia da Informação" para "Infraestrutura e Segurança da Informação" (mesmo id; certificados emitidos guardam o título da emissão). Só INSERTs e esse UPDATE: questões, alternativas, avaliações, tentativas e notas existentes não mudam. Como o certificado exige nota mínima em todas as avaliações da disciplina (ou lançamento acadêmico), alunos em andamento nas disciplinas da carga inicial passam a precisar das novas avaliações; certificados já emitidos não são afetados. O comentário de cabeçalho do arquivo cita 175 questões (contagem anterior à exclusão da FG24‑Q012); o conteúdo aplicado tem 174.
24. `024_assessment_titles.sql`: renomeia as avaliações da 023 de "Banco de questões — Parte N" para "Avaliação N - AN" (decisão do responsável). Só altera o título das 15 avaliações dessa carga que ainda tenham o nome original; títulos editados pela equipe, questões, tentativas e notas não mudam, e a auditoria registra cada alteração.
25. `025_optional_email_confirmation.sql`: alunos entram sem confirmar o e-mail; a confirmação passa a ser exigida para emitir certificado (`try_issue_certificate` recriada com a mesma assinatura, acrescentando `email_confirmed_at IS NOT NULL`). `notifications.kind` aceita `'account'`; `tr_users_email_reminder` cria o lembrete "Confirme seu e-mail" (`#perfil`) para aluno novo não confirmado, e o backfill aprovado cria o mesmo lembrete para alunos existentes nunca confirmados. `tr_users_email_confirmed`, ao preencher `email_confirmed_at` (link ou redefinição de senha), marca o lembrete como lido e emite os certificados já conquistados nas matrículas ativas. Não altera contas, notas, tentativas nem certificados existentes.

Com PostgreSQL 16+ e um banco vazio já criado:

```powershell
psql -h localhost -U postgres -d educatech -f database/install.sql
```

`install.sql` é um script do cliente **psql**, com `\ir` para todos os arquivos, de 001 a 025. Para executar por driver SQL ou ferramenta gráfica em banco vazio, aplique os arquivos em ordem. Cada arquivo possui transação. As migrações 015–022 acrescentam rotinas, colunas e tabelas, sem reescrever textos existentes. A 016 afeta somente exclusões futuras; a 017 não associa matrículas anteriores automaticamente; a 018 mantém a chamada separada da frequência manual; a 019 acrescenta materiais sem converter atividades existentes; a 020 não cancela matrículas existentes; a 021 não cria dependentes nem altera contas anteriormente excluídas; a 022 mantém os conteúdos anteriores em texto puro; a 023 só acrescenta avaliações/questões e renomeia a disciplina de TI; a 024 só renomeia as avaliações da 023; a 025 só acrescenta lembretes e regras de confirmação. Não reaplique manualmente em banco existente: `.NET --migrate` consulta `schema_versions` e aplica somente as versões pendentes sob advisory lock.

Depois da instalação, configure LOGIN e senha do papel `educatech_app` por provisionamento seguro. O Compose faz isso na inicialização do PostgreSQL. Um banco local pode usar o comando interativo `\password educatech_app` no psql, seguido de `ALTER ROLE educatech_app LOGIN`. Não utilize a conexão de proprietário na API permanente.

Os PDFs ficam no PostgreSQL, não em `wwwroot` nem em serviço externo. O backup/volume existente inclui os arquivos; o tamanho do banco e dos backups cresce com os materiais (limite de 10 MiB por arquivo). Bytes não são duplicados na auditoria. O arquivamento mantém o armazenamento para preservar o histórico.

## Procedures e consulta de alto volume

| Objeto                                                                              | Regra / otimização                                                                                              |
| ----------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| sp_enroll(user,course)                                                              | Exige aluno ativo e curso publicado; matrícula única; rematrícula preserva linha/ciclo/progresso/limite e não readmite em turma |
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
| sp_configure_assessment(assessment,title,time,draw,shuffle,maxAttempts)              | Atualiza título, duração, sorteio e limite de tentativas; recusa sorteio maior que o banco                       |
| fn_attempt_review(user,attempt)                                                     | Correção comentada da tentativa: questões sorteadas, alternativa escolhida, correta e explicação               |
| sp_restart_course(user,course)                                                      | Exige matrícula ativa; avança ciclo e encerra sessões abertas, preservando histórico e limite de tentativas |
| try_issue_certificate(user,course)                                                  | Emite snapshot imutável após conclusão e aprovação; acionada por triggers                                       |
| fn_search_key(text)                                                                 | `lower()` + `translate()` das letras acentuadas (funciona também em banco com locale C); usada nos dois lados do `LIKE ... ESCAPE '\'` da busca, com `%`, `_` e `\` escapados pela aplicação |
| fn_personal_forum_revisions(user)                                                   | Só revisões de mensagens do titular; usada na exportação sem expor textos ou identificadores de outros autores |
| hide_removed_user_forum()                                                           | Trigger de exclusões futuras: oculta publicações do titular sem apagar corpos, revisões ou motivos de moderação anteriores |
| sp_cohort_create/update/archive(actor,...)                                          | Equipe autorizada na disciplina; revalidação no banco e arquivo sem exclusão física |
| sp_cohort_add_member/remove_member(actor,cohort,user)                                | Matrícula prévia obrigatória; inclusão atual idempotente, remoção encerra episódio e readmissão preserva o anterior |
| sp_diary_create/update/archive(actor,...)                                           | Registro de aula no escopo da disciplina; locks turma→aula, arquivo sem exclusão e data imutável após chamada |
| sp_diary_attendance(actor,meeting,records)                                          | Um lote JSON validado e atômico; registros justificados append-only; só participantes atuais ou correção de registro prévio |
| protect_class_meeting / require_class_attendance                                   | Triggers revalidam estado de turma/aula e horário; identidade/histórico preservados e nenhuma presença antecipada |
| sp_attachment_create / sp_attachment_archive(actor,...)                            | Publicação atômica e arquivo idempotente, com autorização e locks disciplina→atividade→anexo |
| fn_attachment_content(actor,id)                                                    | Única leitura de bytea da conta de runtime; valida escopo, matrícula/disponibilidade e arquivo antes de devolver bytes |
| protect_lesson_attachment / require_attachment_file / require_attachment_pair       | Identidade/tamanho imutáveis, bytes compatíveis e par metadados–arquivo obrigatório no fechamento da transação |
| audit_attachment_change()                                                          | Projeta somente identificadores, tamanho, estado de arquivamento e datas; exclui nome e conteúdo do PDF |
| sp_cancel_enrollment(actor,user,course)                                             | Próprio aluno ou coordenação/admin; cancelamento idempotente, encerra vínculos/sessões e preserva histórico |
| fn_active_enrollment(user,course)                                                   | Consulta única da elegibilidade ativa do aluno; usada nas fronteiras de conteúdo e escrita |
| record_enrollment_change()                                                         | Registra somente transições reais, com evento imutável; matrícula inicial é projetada de `enrolled_at` |
| fn_personal_dependents(owner)                                                      | Leitura mínima apenas de cadastros do titular ativo, sem dados removidos |
| sp_dependent_create/update/archive(owner,...)                                       | Normalização/validação e escopo proprietário no banco; arquivo idempotente e arquivado não editável |
| audit_dependent / remove_owner_dependents                                           | Auditoria sem nome/vínculo e remoção desses campos na exclusão futura da conta titular, na mesma transação |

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

O cancelamento encerra `left_at` de episódios ainda abertos, inclusive em turmas arquivadas, como consequência da matrícula cancelada. Essa exceção terminal não libera a edição normal de uma turma arquivada nem altera identidade ou data de entrada. A rematrícula não recria vínculos de turma, não avança `learning_cycle` e não renova o limite de tentativas. `v_enrollment_progress` mantém matrículas canceladas para o histórico; consumidores operacionais filtram as ativas.

Dependentes pertencem exclusivamente ao titular, inclusive quando outro usuário é administrador. Não são contas nem estudantes: não recebem matrícula, notas ou acesso ao histórico alheio. Nome e vínculo não entram na auditoria e são removidos na exclusão futura do titular; identificadores e datas técnicas permanecem.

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
| `tr_users_email_reminder` (users, 025)      | O aluno recém-cadastrado ativo sem e-mail confirmado                                                | "Confirme seu e-mail" / `#perfil`; marcado como lido por `tr_users_email_confirmed` ao confirmar |

`notifications` rejeita exclusão (`protect_history`); a conta da aplicação não insere nem altera outra coluna além de `read_at`, e só marca as notificações do próprio usuário.
