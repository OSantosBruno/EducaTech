# Implementation Plan — EducaTech

> Fases sequenciais para agentes de IA. Cada fase e de 15-30 minutos de trabalho focado.
> Complete cada fase integralmente antes de avancar para a proxima.
> Gerado a partir de PRD.md e TECH-SPEC.md

---

---

## Fase 0: Pesquisa e Validacao (15 min)

> **NAO escreva nenhum codigo nesta fase.** Leia, entenda, valide.

### Checklist
- [ ] Ler CLAUDE.md completamente — entender restricoes e convencoes
- [ ] Ler PRD.md — entender o problema, solucao e escopo
- [ ] Ler TECH-SPEC.md — entender a stack, arquitetura e modelo de dados

- [ ] Checar se alguma dependencia tem mudanca de versao major ou depreciacao
- [ ] Validar que o modelo de dados suporta todas as features listadas no PRD
- [ ] Identificar incognitas ou ambiguidades — liste-as e PERGUNTE ao humano antes de prosseguir

### Entregavel
Uma mensagem para o humano com: (1) confirmacao que leu todos os docs, (2) ordem proposta de milestones, (3) quaisquer perguntas ou preocupacoes. **Aguarde aprovacao antes da Fase 1.**

---

## Fase 1: Scaffolding (20 min)

### Objetivo
Estrutura do projeto pronta, todo o tooling configurado, servidor de dev rodando.

### Checklist
- [ ] Inicializar projeto com a stack escolhida
- [ ] Configurar TypeScript (strict: true), ESLint, Prettier
- [ ] Configurar estrutura de pastas conforme TECH-SPEC.md
- [ ] Criar .env.example com todas as variaveis necessarias
- [ ] Configurar .gitignore (node_modules, .env, dist, .next, etc.)
- [ ] Configurar conexao com banco de dados e ORM
- [ ] Instalar todas as dependencias da stack
- [ ] Verificar: `npm run dev` inicia sem erros
- [ ] Verificar: `npm run build` funciona
- [ ] Criar primeiro commit: "chore: initial project scaffolding"

### Checkpoint
`npm run dev` funciona, `npm run build` funciona, estrutura de pastas corresponde ao TECH-SPEC.md.

---

## Fase 2: Fundacao (30 min)

### Objetivo
Infraestrutura core funcionando: auth, banco, layout base, primeiro deploy.

### Checklist
- [ ] Criar schema do banco / primeira migration baseada no modelo de dados
- [ ] Criar script de seed com dados de teste realistas
- [ ] Rodar migration e seed — verificar que dados estao corretos
- [ ] Implementar autenticacao (signup, login, logout)
- [ ] Implementar protecao de rotas / middleware
- [ ] Testar: acesso nao autorizado retorna 401/403
- [ ] Criar layout base (header, sidebar/nav, area de conteudo principal)
- [ ] Implementar error boundary / tratamento global de erros
- [ ] Configurar framework de teste e escrever primeiro teste de sanidade
- [ ] Configurar deploy para Localmente, em ambientes com Windows OS. — verificar que primeiro deploy funciona
- [ ] Commit: "feat: foundation — auth, layout, db, first deploy"

### Checkpoint
Usuario consegue fazer signup, login, ver o layout base. Banco tem dados de seed. Primeiro deploy esta no ar.

---

## Fase 3: Login e autenticacao [Must] (30 min)

### Objetivo
Implementar "Login e autenticacao" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: login-e-autenticacao"

### Checkpoint
Feature "Login e autenticacao" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 4: Permissoes por papel [Must] (30 min)

### Objetivo
Implementar "Permissoes por papel" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: permissoes-por-papel"

### Checkpoint
Feature "Permissoes por papel" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 5: Dashboards e metricas [Must] (30 min)

### Objetivo
Implementar "Dashboards e metricas" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: dashboards-e-metricas"

### Checkpoint
Feature "Dashboards e metricas" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 6: Dark mode [Must] (30 min)

### Objetivo
Implementar "Dark mode" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: dark-mode"

### Checkpoint
Feature "Dark mode" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 7: Notificacoes in-app [Should] (20 min)

### Objetivo
Implementar "Notificacoes in-app" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: notificacoes-in-app"

### Checkpoint
Feature "Notificacoes in-app" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 8: Upload de arquivos [Should] (20 min)

### Objetivo
Implementar "Upload de arquivos" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: upload-de-arquivos"

### Checkpoint
Feature "Upload de arquivos" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase 9: Busca e filtros [Should] (20 min)

### Objetivo
Implementar "Busca e filtros" como fatia vertical completa.

### Checklist
- [ ] Criar/atualizar schema e rodar migration
- [ ] Implementar logica de dominio (funcoes puras, testaveis)
- [ ] Implementar endpoint de API / server action
- [ ] Implementar UI com todos os estados (loading, vazio, erro, sucesso)
- [ ] Escrever testes: unitario (dominio) + integracao (API) + componente (UI)
- [ ] Verificar: responsivo em mobile e desktop
- [ ] Verificar: acessivel (teclado + leitor de tela)
- [ ] Rodar: typecheck + linter + testes — tudo passando
- [ ] Commit: "feat: busca-e-filtros"

### Checkpoint
Feature "Busca e filtros" esta completamente funcional, testada e acessivel. Parar para revisao humana.

---

## Fase: Integracoes Externas

### Objetivo
Conectar todos os servicos externos.

### Integracoes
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

### Checklist por integracao
- [ ] Configurar credenciais via variaveis de ambiente
- [ ] Implementar service client com tratamento de erros e retries
- [ ] Escrever teste de integracao (mock em unit, real em integracao)
- [ ] Tratar todos os estados de erro (timeout, rate limit, falha de auth)
- [ ] Documentar no .env.example

---

## Fase: Migracao de Dados (30 min)

### Objetivo
Planejar e executar migracao de dados com seguranca e capacidade de rollback.

### Checklist
- [ ] Documentar diferencas entre schema atual e schema alvo
- [ ] Escrever script de migracao (forward + rollback)
- [ ] Testar migracao em copia dos dados de producao
- [ ] Estimar duracao da migracao e planejar janela de manutencao se necessario
- [ ] Fazer backup do banco de producao antes de rodar migracao
- [ ] Rodar migracao e verificar integridade dos dados
- [ ] Verificar que a aplicacao funciona corretamente com dados migrados

### Mudancas no Modelo de Dados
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

### Breaking Changes
API
 - POST /auth/register recusa e-mails fora dos domínios configurados e deixa
   contas institucionais pendentes até a aprovação.
 - Contas pendentes ou sem confirmação de e-mail não conseguem fazer login.
 - GET /assessments/{id} para o aluno devolve só as questões sorteadas na
   sessão dele.
 - POST /assessments/{id}/attempts e PUT /assessment-sessions/{id}/answers
   recusam questões que não foram sorteadas para a sessão.
 - POST /sync passa a aceitar também a operação de desfazer conclusão. Versões
   antigas do app não reconhecem essa operação.

 Banco de dados
 - A migração 008 altera as procedures fn_start_assessment e
   sp_submit_timed_assessment.
 - Sessões de avaliação abertas antes da migração passam a usar todas as
   questões até serem encerradas.
 - Questões usadas em tentativas não podem mais ser editadas diretamente:
   editar cria uma nova versão.

 Clientes
 - Versões anteriores do app não funcionam com a v1.3; é preciso usar o app
   atualizado.
 - A Web e o app precisam dos tipos de DTO atualizados (mobile/src/types.ts e
   frontend/api.js).

 Configuração
 - Novas variáveis: Institution__StaffDomains, Institution__StudentDomains e
   Email__* (servidor de e-mail).
 - É preciso um servidor de e-mail de teste local para os fluxos de confirmação
   e de recuperação de senha.

 Testes
 - Os testes de navegador que dependiam dos seletores de perfil, da faixa de
   navegação e do conteúdo expandido na lista de atividades precisam ser
   reescritos.

---

## Fase: Polish e QA (30 min)

### Objetivo
Passagem final de qualidade antes do lancamento.

### Checklist
- [ ] Rodar suite de testes completa — 100% passando
- [ ] Rodar typecheck — zero erros
- [ ] Rodar linter — zero erros e warnings
- [ ] Rodar `npm audit` — nenhuma vulnerabilidade critica/alta
- [ ] Testar todas as jornadas criticas do PRD manualmente
- [ ] Testar em mobile (responsivo)
- [ ] Testar navegacao por teclado e leitor de tela
- [ ] Checar performance: Lighthouse score > 90
- [ ] Checar todos os estados de erro: o que acontece quando a API falha? Rede cai? Token expira?
- [ ] Revisar todos os comentarios TODO/FIXME no codigo — resolver ou documentar
- [ ] Atualizar README com instrucoes de setup
- [ ] Remover console.logs e statements de debug

---

## Fase: Lancamento (15 min)

### Objetivo
Deploy em producao e verificar que tudo funciona.

### Checklist
- [ ] Mergear todas as branches de feature na main via PR
- [ ] Deploy para Localmente, em ambientes com Windows OS.
- [ ] Verificar producao: signup, login, completar jornada principal
- [ ] Verificar: nenhum erro nos logs de producao
- [ ] Tag de versao: `git tag v1.0.0 && git push --tags`
- [ ] Monitorar por 30 minutos: observar taxas de erro, tempos de resposta

### Estrategia de Rollout
- Flags configuradas no appsettings ou em variáveis de ambiente:
   - Features__NewLayout
   - Features__LessonPage
   - Features__QuestionBank
   - Features__EmailAccess
   - Features__UndoCompletion
   - Features__Forum
   - Features__RiskIndicators
 - A API informa as flags à Web e ao app em GET /features, para que as duas
   mostrem as mesmas telas.
 - Cada milestone entra desligado, é testado no laptop e depois é ligado.
 - As migrações são sempre compatíveis com a flag desligada: só acrescentam
   tabelas e colunas, nunca removem.
 - Banco de questões: avaliações antigas continuam sem sorteio (todas as
   questões) até serem configuradas.
 - Acesso por e-mail: as contas existentes mantêm o perfil atual; a regra nova
   vale só para cadastros novos.
 - Volta atrás: desligar a flag e, se necessário, restaurar o backup do banco
   feito antes de ligar.
 - Na apresentação, só ficam ligadas as flags que passaram no ensaio.
 - Depois que uma funcionalidade se estabiliza, a flag e o código antigo são
   removidos.

---

## Regras de Conclusao de Fase

Uma fase esta PRONTA somente quando:
1. Todos os itens do checklist estao marcados
2. `npm run build` funciona
3. Todos os testes passam
4. Nenhum erro de TypeScript
5. Um commit foi feito para esta fase

Se uma fase levar mais de 45 minutos:
- **Pare.** Quebre em sub-fases.
- Pergunte ao humano se o escopo deve ser reduzido.

Se encontrar uma ambiguidade ou incognita:
- **Pare.** Nao chute.
- Pergunte ao humano com contexto suficiente para resposta rapida.
- Documente a decisao quando resolvida.