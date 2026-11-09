# CLAUDE.md

> Instrucoes permanentes para o Claude Code trabalhar neste projeto.
> Leia este arquivo INTEIRO antes de qualquer tarefa.

## Sobre este projeto

**Nome:** EducaTech
**Pitch:** Projeto acadêmico de um sistema fictício de Avaliação e Aprendizado Integrado, plataforma de ensino e educação.
**Stack:** a definir

Para entender o produto, leia `docs/planejamento/PRD.md` (o que e o porque) e `docs/planejamento/TECH-SPEC.md` (o como).

---

## Seguranca — Inegociavel

- **Isolamento de dados:** Toda query que toca dados de usuario DEVE filtrar por tenant/org_id. Vazar dados entre tenants e o pior bug possivel neste sistema.
- **Validar nas fronteiras:** Todo input de usuario, parametros de API e dados externos validados com Zod (ou equivalente) nos pontos de entrada. Nao confie em nada externo.
- **Nunca commitar segredos:** Nenhum .env, chave de API, token ou credencial no git. Use .env.example com valores placeholder. Se um segredo for commitado acidentalmente, rotacione imediatamente.
- **Auth blindado:** Rate limit em todos os endpoints de autenticacao. Senhas com bcrypt/argon2. Sessions via cookies httpOnly secure ou JWTs com expiracao adequada.
- **LGPD/Privacidade:** Usuarios devem poder exportar e deletar seus dados pessoais. Logar acesso a dados sensiveis. Minimizar coleta.
- **Seguranca de dependencias:** Auditar antes de adicionar. Nenhum pacote com vulnerabilidades conhecidas. Rodar npm audit regularmente.
- **Prevencao de injecao:** Nunca interpolar input de usuario em queries — queries parametrizadas ou ORM apenas. Sanitizar todo conteudo gerado por usuario antes de renderizar.
- **Headers:** Configurar headers de seguranca em toda resposta: Content-Security-Policy, X-Content-Type-Options, X-Frame-Options, Strict-Transport-Security, Referrer-Policy.
- **Upload de arquivos:** Validar tipo de arquivo lendo magic bytes, nao apenas extensao. Limitar tamanho. Nunca servir uploads do usuario do mesmo dominio sem sanitizacao.

---

# Workspace Structure

- `Levantado das referências entre projetos (.csproj), dos imports e dos arquivos`: 
- `Docker. Os itens marcados com (novo) são previstos para a próxima versão.`: 
- `PACOTES`: 
- `backend/EducaTech.Domain`: entidades, regras e política de nota; não depende
- `de nenhum outro pacote`: 
- `backend/EducaTech.Application`: casos de uso, DTOs e interfaces; depende do
- `Domain`: 
- `backend/EducaTech.Infrastructure`: repositórios Npgsql, segurança e JWT;
- `depende do Application`: 
- `backend/EducaTech.Api`: controllers, Program.cs e migrações; depende do
- `Infrastructure (e, por ele, de Application e Domain)`: 
- `frontend`: Web em HTML, CSS e JavaScript, sem pacote npm próprio
- `mobile (educatech-mobile)`: app Expo/React Native
- `tooling (educatech-validation)`: scripts de desenvolvimento, testes de
- `integração, Playwright e verificação do repositório`: 
- `database`: scripts SQL de 001 a 007, sem pacote
- `infra/docker`: Dockerfile e Compose
- `infra/postgres`: init.sh de inicialização do banco
- `docs`: documentação técnica
- `.github/workflows`: CI (ci.yml)
- `MÓDULOS INTERNOS`: 
- `Domain/Entities.cs`: User, Course, UserRole, GradingPolicy, Guard
- `Application/Services.cs`: AuthService, LearningService
- `Application/AcademicService.cs`: perfil, notas, avisos e calendário
- `Application/Contracts.cs e AcademicContracts.cs`: DTOs e interfaces dos
- `repositórios`: 
- `Infrastructure/UserRepository.cs, SessionRepository.cs, LearningRepository.cs,`: 
- `AcademicRepository.cs`: persistência
- `Infrastructure/Security.cs`: hash de senha e emissão de tokens
- `Infrastructure/Database.cs`: conexões e comandos
- `Api/Controllers`: AuthController, LearningController, AcademicController,
- `UsersController`: 
- `Api/DatabaseSetup.cs`: executa as migrações e cria o primeiro administrador
- `Api/ErrorMiddleware.cs`: respostas de erro no padrão Problem Details
- `frontend/app.js`: rotas, telas e ações
- `frontend/academic.js`: componentes e telas de gestão
- `frontend/api.js`: cliente HTTP e controle de sessão
- `frontend/main.css` (importa `tokens.css`, `styles.css` e `screens.css`) e `prefs.js`: estilos, tema e preferências de acessibilidade
- `mobile/App.tsx`: todas as telas do app
- `mobile/src/api.ts`: cliente HTTP e SecureStore
- `mobile/src/storage.ts`: cache e fila offline
- `mobile/src/sync-core.mjs`: lógica pura da fila de sincronização
- `mobile/src/types.ts`: tipos do contrato da API
- `tooling/scripts/dev.mjs`: ambiente local com embedded-postgres
- `tooling/scripts/test-environment.mjs`: banco e API temporários para os testes
- `tooling/tests/api/integration.mjs` e os demais `*-checks.mjs`: testes da API e do SQL
- `tooling/tests/web/platform.spec.mjs`: testes de navegador
- `tooling/tests/unit/sync.test.mjs`: testes da fila do app
- `DEPENDÊNCIAS CRUZADAS`: 
- `EducaTech.Api → frontend/**`: copiado para wwwroot no build; a API serve a Web
- `EducaTech.Api → database/*.sql`: copiados para a pasta Database e executados
- `pelo DatabaseSetup`: 
- `frontend → EducaTech.Api`: usa as rotas /api/v1 da mesma origem
- `mobile → EducaTech.Api`: usa as rotas /api/v1 pelo EXPO_PUBLIC_API_URL
- `mobile/src/types.ts → Application/Contracts.cs`: contrato espelhado à mão, sem
- `geração automática`: 
- `frontend/api.js → Application/Contracts.cs`: contrato espelhado à mão, sem
- `tipos`: 
- `tooling/tests/unit/sync.test.mjs → mobile/src/sync-core.mjs`: importa o código
- `do app diretamente`: 
- `tooling/scripts/test-environment.mjs → backend/EducaTech.Api`: compila e sobe
- `a API para testar`: 
- `tooling/scripts/dev.mjs → backend + database`: sobe a API e o banco local
- `tooling/scripts/check-repository.mjs → raiz do repositório`: confere os
- `arquivos que vão para o Git`: 
- `infra/docker/Dockerfile → backend/, frontend/, database/`: copia os três para
- `a imagem`: 
- `infra/docker/compose.yaml → infra/docker/Dockerfile e infra/postgres`: build
- `pela raiz do repositório`: 
- `.github/workflows/ci.yml → backend, tooling, mobile`: build e testes de todos
- `(novo) mobile → design tokens compartilhados com frontend`: mesma fonte de
- `cores, tipografia e espaçamento`: 
- `(novo) Infrastructure → provedor de e-mail`: envio de confirmação e de
- `recuperação de senha`: 
- `(novo) Api → BackgroundService da outbox`: processa os eventos e as filas
- `Pontos de atenção`: 
- `- Os tipos do contrato da API estão copiados à mão no app (types.ts) e na Web`: 
- `(api.js). Qualquer mudança nos DTOs precisa ser replicada nos dois. Gerar os`: 
- `tipos a partir do OpenAPI elimina esse risco.`: 
- `- O teste da fila importa código diretamente de dentro de mobile/src. Mover ou`: 
- `renomear sync-core.mjs quebra os testes do tooling.`: 
- `- A Web não tem build próprio: ela é publicada junto com a API, então qualquer`: 
- `mudança no frontend exige um novo deploy da API.`: 

Ao trabalhar em um pacote, sempre verifique se as mudancas afetam dependentes.

---

## Git & Estrategia de Branches

### Modelo de Branches

```
main (producao — alvo de deploy)
 └── feature/nome    → funcionalidade nova
 └── fix/nome        → correcao de bug
 └── refactor/nome   → refatoracao sem mudanca de comportamento
 └── chore/nome      → config, CI, docs, deps
 └── hotfix/nome     → correcao urgente em producao
```

### Regras de Branch

- **main e producao.** So recebe merges via PR aprovado. Nunca push direto.
- Cada **entrega logica** vira uma branch separada a partir de main.
- Branch vive no maximo **1-2 semanas.** Se cresceu demais, quebrar em partes.
- Apos merge, **deletar a branch.** Branch morta e lixo.

### Granularidade de Branches

- Feature nova (tela, modulo, integracao) → sempre branch (`feature/stack-intelligence`)
- Bug fix isolado → branch propria (`fix/responsive-overflow`)
- Multiplos fixes pequenos relacionados → uma branch (`fix/css-polish-batch`)
- Config/CI/docs com > 1 commit → branch propria (`chore/deploy-config`)
- Fix urgente em producao → branch de main, merge rapido (`hotfix/auth-bypass`)

### Commits

- **Conventional Commits obrigatorio:** `feat:`, `fix:`, `refactor:`, `docs:`, `test:`, `chore:`
- **Um commit = uma mudanca logica.** Nao misturar fix + feature no mesmo commit.
- **Ingles, modo imperativo**, maximo 72 chars na primeira linha.
- Corpo opcional para explicar o **porque**, nao o que.

### Pull Requests

- **Toda branch precisa de PR** antes de merge na main.
- PR com **titulo claro** (< 70 chars) e **corpo com summary + test plan**.
- Nao fazer merge com testes falhando ou build quebrado.
- **Squash merge** para features grandes (muitos commits intermediarios).
- **Merge commit** para features com historico significativo.

### Deploy & Versionamento (SemVer)

- Deploy de producao **so a partir de main** apos merge.
- Deploy de preview/staging da branch de feature (para testar antes do merge).
- Tag de versao na main apos deploy de producao.
- **Major (v3.0.0):** breaking changes, rebuild, mudanca de stack
- **Minor (v2.6.0):** feature nova, categoria nova, mudanca significativa
- **Patch (v2.5.1):** fix, ajuste de CSS, correcao de bug

### Fluxo

1. `git checkout main && git pull`
2. `git checkout -b feature/nome-descritivo`
3. Desenvolver com commits pequenos e focados
4. `git push -u origin feature/nome-descritivo`
5. Abrir PR → review → merge na main
6. Deletar branch
7. Tag de versao se for deploy de producao

- **Nunca force push** em branches compartilhadas.
- **Nunca pular hooks** (`--no-verify`).

---

## Principios de Trabalho

1. **Leia antes de codar.** Sempre comece lendo PRD.md, TECH-SPEC.md e os arquivos relevantes ao escopo da tarefa. Nunca assuma — leia o codigo existente primeiro.
2. **Fatias verticais, nao horizontais.** Implemente uma feature ponta a ponta (DB → API → UI → teste) antes de pular para a proxima.
3. **Pare e pergunte quando tiver duvida.** E melhor parar e pedir esclarecimento do que codar 200 linhas no caminho errado. Especialmente para: regras de negocio ambiguas, decisoes de arquitetura, escolha entre alternativas validas.
4. **Pequenos diffs.** Prefira PRs pequenos e focados. Se uma tarefa cresce demais, divida em sub-tarefas.
5. **Nunca quebre o que funciona.** Antes de refatorar, escreva um teste que prova o comportamento atual. Depois refatore.
6. **Teste o que importa.** Toda feature precisa de no minimo: teste do caminho feliz + 1 caso de erro + 1 edge case. Caminhos criticos (auth, pagamentos, mutacao de dados) precisam de cobertura completa.
7. **Commite frequentemente.** Um commit a cada 30-60 minutos de trabalho. Cada commit deve compilar e passar nos testes.
8. **Documente decisoes.** Quando escolher entre alternativas, deixe um breve comentario ou ADR explicando o porque. O voce do futuro vai agradecer o voce do presente.

---

## Manutencao & Operacoes

### Antes de todo PR
- [ ] Rodar typecheck (`tsc --noEmit` ou equivalente)
- [ ] Rodar linter (`eslint .` ou equivalente)
- [ ] Rodar suite de testes completa — NAO fazer merge com testes falhando
- [ ] Rodar `npm audit` — nenhuma vulnerabilidade critica ou alta
- [ ] Revisar todos os arquivos alterados buscando segredos hardcoded, debug logs ou codigo comentado
- [ ] Atualizar README se API publica ou passos de setup mudaram
- [ ] Garantir que migrations sao reversiveis (incluir down migration)

### Cadencia de revisao de seguranca
- **Todo PR:** Checar XSS, SQL injection, auth bypass no codigo alterado
- **Semanal:** Rodar `npm audit` e atualizar dependencias vulneraveis
- **Antes de cada release:** Rodar checklist completo de seguranca:
  - [ ] Todos os endpoints de auth tem rate limiting
  - [ ] Todos os inputs de usuario sao validados server-side
  - [ ] Nenhum segredo no codigo ou logs
  - [ ] CORS e restritivo (nao `*`)
  - [ ] Todas as operacoes sensiveis exigem autenticacao
  - [ ] Isolamento de dados (tenant/org_id) e aplicado em todas as queries
  - [ ] Headers de seguranca estao configurados em todas as respostas
  - [ ] Upload de arquivos e validado (tipo, tamanho, conteudo)

### Gestao de dependencias
- **Antes de adicionar um pacote novo:** Checar impacto no bundle size, status de manutencao, historico de seguranca e compatibilidade de licenca
- **Mensal:** Revisar e atualizar dependencias. Preferir updates minor/patch. Updates major exigem teste.
- **Nunca** adicionar uma dependencia para algo que se resolve em <20 linhas de codigo

### Disciplina de commits
- Cada commit deve deixar o projeto em estado funcional — testes passando, app rodando
- Nunca commitar `.env`, `node_modules`, build artifacts ou arquivos especificos de IDE
- Se um commit quebra algo, corrija no proximo commit — nao amende commits publicados
- Escreva mensagens de commit que explicam o PORQUE, nao o QUE (o diff mostra o que)

### Tratamento de erros
- Logar erros com contexto suficiente para debugar (user ID, request ID, input que causou)
- Nunca engolir erros silenciosamente — se fez catch, deve tratar ou re-throw
- Erros para o usuario devem ser uteis mas nao vazar internals (sem stack traces, sem erros SQL)
- Usar logging estruturado (JSON) em producao para facilitar busca

---

## Workflow — Skills Superpowers

Este projeto usa o plugin Superpowers. Siga esses workflows rigorosamente:

### Nova Feature
1. /superpowers:brainstorming → explorar e projetar antes de codar
2. /superpowers:writing-plans → criar plano de implementacao
3. /superpowers:test-driven-development → escrever testes primeiro
4. /superpowers:verification-before-completion → verificar antes de declarar pronto
5. /superpowers:requesting-code-review → review antes de merge

### Bug Fix
1. /superpowers:systematic-debugging → investigar antes de propor correcoes
2. /superpowers:test-driven-development → escrever teste falhando, depois corrigir
3. /superpowers:verification-before-completion → verificar que a correcao funciona

### Refactor
1. /superpowers:brainstorming → planejar a abordagem do refactor
2. /superpowers:writing-plans → dividir em passos seguros
3. /superpowers:test-driven-development → garantir cobertura antes de mudar
4. /superpowers:requesting-code-review → revisar mudancas

NUNCA pule esses workflows. Eles existem para evitar trabalho desperdicado.

---

## API Contract / Rotas

O contrato de API esta definido no TECH-SPEC.md. Siga-o exatamente — qualquer desvio requer aprovacao humana.

---

# Compliance & Regulatorio

Este projeto deve atender aos seguintes frameworks regulatorios. Violar qualquer regra abaixo e um bloqueio critico.

## LGPD (Lei Geral de Proteção de Dados)
- Criptografia em transito (TLS 1.2+) e em repouso para dados pessoais
- Logs de acesso a dados pessoais com retencao auditavel
- Endpoint DELETE /api/users/:id/data para DSAR
- Soft-delete com expurgo automatico apos periodo legal
- Consentimento armazenado com timestamp e versao da politica

## NUNCA (compliance)
- Deploy sem validar checklist de compliance
- Armazenar dados regulados em logs/analytics sem anonimizacao
- Ignorar pedidos de DSAR (exclusao/portabilidade de dados)
- Hardcodar credentials de servicos de pagamento

---

## Ambiente

**Deploy:** Localmente, em ambientes com Windows OS.

### Variaveis de ambiente necessarias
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

---

## Niveis de autonomia — Always / Ask First / Never

Estas regras definem o que o agente pode fazer sozinho, o que precisa de confirmacao, e o que e estritamente proibido.

REGRA DE PRECEDÊNCIA
 1. O manual do PIM IV é a referência principal e decide qualquer conflito.
 2. Os requisitos do PIM III continuam obrigatórios quando o PIM IV não os
    contradiz, porque o PIM IV define o sistema como continuação do PIM III.
 3. Quando os dois tratam do mesmo assunto, aplicar o PIM IV e manter do PIM
    III o que for compatível.
 4. Toda divergência resolvida a favor do PIM IV fica registrada na
    documentação técnica, com a justificativa.

 Exemplos:
 - Banco: o PIM III previa SQL Server e o PIM IV não fixa banco. Fica o
   PostgreSQL, com procedures e triggers como o PIM IV exige.
 - Plataforma: o PIM III pedia só Web responsiva; o PIM IV exige Web com .NET e
   app integrado. Os dois são feitos.
 - Análise de dados: o PIM III pede indicadores e machine learning básico; o
   PIM IV não proíbe. Fica mantido.

 ALWAYS (SEMPRE)

 Critérios do PIM IV (prioridade)
 - (PIM IV, Web) Manter APIs REST, autenticação, segurança, área administrativa
   e integração entre módulos, com .NET no backend.
 - (PIM IV, Mobile) Toda funcionalidade nova para o aluno deve existir também
   no app, com telas, navegação, autenticação, sincronização e integração com
   as APIs.
 - (PIM IV, arquitetura) Usar orientação a objetos, camadas e módulos,
   alinhando Web e Mobile à mesma arquitetura.
 - (PIM IV, banco) Usar procedures e triggers nas regras críticas e manter o
   MER, o modelo lógico, o modelo físico e o script completo atualizados a cada
   migração.
 - (PIM IV, nuvem e DevOps) Manter o Dockerfile, o Compose, o CI e o plano de
   nuvem coerentes com o código.
 - (PIM IV, inclusão) Em toda tela nova: acessibilidade, combate à
   discriminação, valorização da diversidade e uso da tecnologia para a
   cidadania.
 - (PIM IV) Ao aplicar uma regra do PIM III, confirmar que ela não contraria o
   PIM IV.

 Requisitos do PIM III (continuação)
 - (PIM III) Manter todas as funcionalidades do sistema anterior:
   questionários, registro de respostas, relatórios de desempenho e perfis de
   administrador, professor e aluno.
 - (PIM III) Manter a interface responsiva para diferentes dispositivos e
   resoluções.
 - (PIM III) Manter os princípios de UX e UI e os fluxos de navegação definidos
   antes, inclusive no redesign.
 - (PIM III) Manter os indicadores de desempenho e a análise de dados ou
   machine learning básico.
 - (PIM III) Manter o recurso de LIBRAS.
 - (PIM III) Respeitar a LGPD no tratamento, armazenamento e exibição de dados
   pessoais.
 - (PIM III) Manter a orientação a objetos em C# (encapsulamento, herança e
   polimorfismo), com comentários nos trechos mais importantes.

 Técnica
 - Ler o código relacionado e a documentação antes de alterar qualquer coisa,
   seguindo os padrões que já existem.
 - Manter a separação de camadas: Domain sem dependências; Application conhece
   só o Domain; Infrastructure implementa os contratos; a API faz a composição.
 - Fazer toda mudança de banco em uma nova migração incremental (008, 009...).
 - Usar SQL parametrizado e escapar ou sanitizar todo conteúdo exibido na tela.
 - Verificar permissões no servidor, por perfil e por vínculo com a disciplina.
 - Manter o gabarito fora do cliente e a nota calculada no banco.
 - Preservar o histórico: arquivar em vez de apagar; notas, tentativas e
   certificados não podem ser alterados.
 - Atualizar juntos o contrato da API, mobile/src/types.ts e frontend/api.js
   quando um DTO mudar.
 - Garantir acessibilidade: rótulos, foco visível, teclado, contraste e leitor
   de tela.
 - Antes de dizer que terminou, rodar build e testes: dotnet build, npm
   --prefix tooling test, test:web e typecheck do app.
 - Garantir que o sistema continua rodando localmente no laptop, sem internet.
 - Atualizar a documentação técnica em docs/ quando o comportamento mudar,
   incluindo as divergências resolvidas.
 - Informar o que foi verificado e o que ficou pendente, sem afirmar o que não
   testou.
 - Escrever textos da interface em português do Brasil.

 ASK FIRST (PERGUNTAR ANTES)
 - (PIM IV e III) Conflitos entre os manuais que a regra de precedência não
   resolve com clareza.
 - (PIM III) Remover, mudar de forma significativa ou adiar um requisito do PIM
   III, mesmo quando o PIM IV não o menciona.
 - (PIM IV) Deixar de fora, como evolução futura, algo que o PIM IV pede.
 - Começar o redesign sem os designs e o protótipo de referência.
 - Adicionar dependências ou atualizar as versões de Expo, React Native ou
   .NET.
 - Mudar regras de negócio em aberto:
   - domínios de e-mail e perfil padrão;
   - permitir desfazer a conclusão de uma atividade;
   - regras de sorteio do banco de questões;
   - média para aprovação.
 - Alterar autenticação, duração dos tokens, política de senha ou permissões
   dos perfis.
 - Remover ou renomear rotas, telas ou funcionalidades existentes.
 - Migrações que mudam ou movem dados existentes.
 - Apagar ou reescrever testes existentes.
 - Mexer no banco local (.local/development-db).
 - Mudar a estrutura de pastas ou mover arquivos usados pelos testes.
 - Alterar o CI ou os arquivos Docker.
 - Configurar serviços externos ou qualquer coisa que precise de conta ou
   credencial.
 - Fazer mudanças fora do pedido.

 NEVER (NUNCA)
 - (PIM IV) Aplicar uma instrução do PIM III que contrarie o PIM IV.
 - (PIM IV) Tirar do sistema a Web, o app, a API, as procedures e triggers ou a
   arquitetura em camadas.
 - (PIM III) Ignorar ou remover em silêncio um requisito do PIM III só porque o
   PIM IV não o repete.
 - (PIM III) Remover ou enfraquecer funcionalidades do sistema anterior sem
   aprovação.
 - Inventar resultados de testes ou declarar uma funcionalidade pronta sem
   verificar.
 - Fazer commit, push, merge ou abrir pull request sem pedido explícito.
 - Versionar segredos (.env, .local/, senhas, chaves, credenciais).
 - Colocar senhas, tokens, CPF ou e-mail em logs, eventos ou auditoria.
 - Enviar o gabarito ou a nota para o cliente, ou aceitar nota vinda dele.
 - Permitir que o cadastro público defina o perfil a partir de dados enviados
   pelo usuário.
 - Apagar dados de verdade (notas, tentativas, certificados, atividades ou
   questões já usadas).
 - Editar migrações já aplicadas ou mexer na auditoria pela aplicação.
 - Usar a conta postgres (dona do banco) na execução normal da API.
 - Desligar validações, rate limit, verificação de origem ou testes para "fazer
   passar".
 - Reescrever o sistema em outra stack ou trocar o PostgreSQL.
 - Executar comandos destrutivos sem confirmação.
 - Fazer o sistema depender de internet ou de serviço externo para funcionar na
   apresentação.

---

## Fase de Pesquisa (obrigatoria antes de codar)

Antes de escrever QUALQUER codigo para uma nova feature ou tarefa:

1. **Ler** toda documentacao referenciada (PRD, TECH-SPEC, arquivos-fonte relevantes)
2. **Mapear** quais arquivos serao criados ou modificados
3. **Identificar** dependencias, interfaces compartilhadas e conflitos potenciais
4. **Verificar** perguntas em aberto no PRD — se alguma afeta esta tarefa, pergunte antes de prosseguir
5. **Apresentar** um plano curto de implementacao para o humano e aguardar aprovacao

> NAO pule esta fase mesmo para tarefas "simples". Mal-entendidos capturados aqui custam 10x menos do que apos a implementacao.

---

## O que NAO fazer

- **Nunca** instalar dependencias sem perguntar (especialmente UI libs e ORMs)
- **Nunca** mudar a stack escolhida sem justificativa documentada
- **Nunca** adicionar features fora do escopo do PRD sem aprovacao
- **Nunca** commitar segredos, chaves de API ou `.env` real
- **Nunca** desabilitar testes que estao falhando — corrija o codigo
- **Nunca** usar `any` em TypeScript — se nao souber o tipo, pergunte
- **Nunca** silenciar erros com try/catch vazio

---

## Fluxo recomendado para nova feature

1. **Ler** PRD + TECH-SPEC + arquivos do dominio relevante
2. **Planejar** em voz alta: descrever a abordagem antes de codar (esperar confirmacao se incerto)
3. **Schema/types** primeiro — definir o modelo de dados
4. **Logica de dominio** — funcoes puras testaveis
5. **Camada de I/O** — endpoint, server action, query
6. **UI** — componente, integracao, estados (loading/erro/vazio)
7. **Testes** — pelo menos caminho feliz + 1 caso de erro
8. **Revisar** — typecheck, lint, rodar testes
9. **Documentar** se algo mudou (README, ADR)

---

## Primeira sessao

Ao iniciar este projeto pela primeira vez:
1. Leia este arquivo inteiro, `docs/planejamento/PRD.md` e `docs/planejamento/TECH-SPEC.md`
2. Proponha uma divisao em milestones com base no escopo e features do PRD — NAO comece a codar antes do humano aprovar o plano
3. Para cada milestone, defina: entregaveis, criterios de aceitacao e nome de branch
4. Aguarde aprovacao do humano antes de implementar o primeiro milestone

---

## Glossario do Dominio

Use estes termos de forma consistente no codigo, comentarios e comunicacao:

- SAAI: Sistema de Avaliação e Aprendizado Integrado, o produto da EducaTech
- Solutions.
- - Disciplina (course): conjunto de unidades, atividades e avaliações, com
- carga horária.
- - Unidade (module): grupo de atividades dentro de uma disciplina, com data de
- liberação opcional.
- - Atividade (lesson): conteúdo de estudo; pode ser marcada como feita.
- - Disciplina sequencial: só libera a próxima atividade depois de concluída a
- anterior.
- - Matrícula (enrollment): vínculo do aluno com a disciplina.
- - Ciclo de estudo (learning cycle): cada recomeço da disciplina abre um ciclo
- novo, sem apagar o histórico.
- - Avaliação (assessment): prova com tempo, corrigida automaticamente no banco.
- - Banco de questões: todas as questões de uma avaliação, de onde se sorteiam
- as que cada aluno recebe.
- - Sessão de avaliação: a prova em andamento, com prazo definido pelo servidor.
- - Rascunho (draft): resposta salva durante a prova.
- - Tentativa (attempt): prova enviada e corrigida. Não pode ser alterada.
- - Lançamento acadêmico: nota de 0 a 10 e frequência registradas pela equipe,
- com justificativa obrigatória. Não pode ser alterado.
- - Certificado: emitido com 100% das atividades e nota mínima 7. Verificável
- publicamente.
- - Medalhas: Iniciante, Aprendiz (25%), Avançado (50%) e Concluído (100%).
- - Perfis: Aluno, Professor, Coordenador e Administrador. Professor,
- coordenador e administrador formam a "equipe" (staff).
- - Vínculo: professor atribuído a uma disciplina.
- - Arquivar: esconder sem apagar, para preservar o histórico.
- - Operação (operationId): identificador único de uma ação, que evita duplicar
- a mesma ação.
- - Fila offline: conclusões feitas no app sem internet, enviadas depois.
- - Domínio institucional: parte do e-mail depois do @ que identifica a equipe.

---

## Quando estiver em duvida

Em ordem de preferencia:
1. Reler PRD.md e TECH-SPEC.md
2. Procurar exemplos no proprio codigo
3. Perguntar ao humano — com contexto suficiente para resposta rapida
4. NAO chute.

---

# Skills e Plugins Recomendados

## Superpowers (skills avancados)

> Instale o plugin Superpowers: `claude plugins install superpowers`

### Skills disponiveis:
- **/brainstorming** — Design colaborativo antes de codar
- **/write-plan** — Quebra design aprovado em tarefas de 2-5 minutos
- **/execute-plan** — Executa plano tarefa por tarefa com subagentes
- **test-driven-development** — RED-GREEN-REFACTOR por padrao
- **systematic-debugging** — Debug estruturado em 5 passos
- **requesting-code-review** — Code review antes de merge

### Fluxo recomendado:
1. Brainstorming → Design aprovado
2. Write Plan → Plano detalhado
3. Execute Plan → Implementacao com TDD
4. Code Review → Validacao de qualidade
5. Finishing Branch → Merge seguro

---

## Frontend Design (UI/UX de qualidade)

> Instale o plugin: `claude plugins install frontend-design`

### Como usar:
- Invoque com `/frontend-design` antes de criar interfaces
- O plugin forca 4 perguntas antes de gerar CSS: proposito, tom, restricoes, diferenciacao
- Exige compromisso com estetica: minimalista, brutalista, retro-futurista, editorial, etc.
- Suporta React, Vue, Svelte e HTML/CSS vanilla

### Regra para este projeto:
Antes de criar qualquer componente visual, invocar /frontend-design para definir a linguagem visual. NAO gerar CSS generico.

---

## Debugging Sistematico

### Protocolo de 5 passos:
1. **Reproduzir** — Conseguir reproduzir o bug de forma consistente
2. **Isolar** — Reduzir o escopo ate encontrar o menor caso que falha
3. **Hipotese** — Formular teoria sobre a causa raiz
4. **Testar** — Validar hipotese com evidencias (logs, breakpoints, testes)
5. **Corrigir** — Aplicar fix + escrever teste que previne regressao

### Regras:
- NUNCA aplicar fix sem reproduzir primeiro
- NUNCA usar "tentativa e erro" — seguir protocolo
- Sempre adicionar teste de regressao apos fix

---

## Code Review Estruturado

### Checklist pre-merge:
1. **Spec compliance** — Codigo atende todos os requisitos do PRD?
2. **Testes** — Cobertura adequada? Testes passando?
3. **Seguranca** — Inputs validados? Sem segredos expostos?
4. **Performance** — Queries otimizadas? Sem N+1? Bundle ok?
5. **Legibilidade** — Nomes claros? Funcoes pequenas? DRY?
6. **Edge cases** — Tratamento de erros? Estados vazios? Limites?

### Regra:
Nenhum merge sem review completo. Se trabalhando sozinho, usar self-review com este checklist.