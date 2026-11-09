# AGENTS.md — EducaTech

> Instrucoes compartilhadas para todos os agentes de IA (Claude Code, Cursor, Windsurf, Copilot, Aider, etc.)

## Projeto

- **Nome:** EducaTech
- **Pitch:** Projeto acadêmico de um sistema fictício de Avaliação e Aprendizado Integrado, plataforma de ensino e educação.
- **Stack:** a definir
- **Docs:** `docs/planejamento/PRD.md` (produto), `docs/planejamento/TECH-SPEC.md` (tecnico)

---

## Regras-chave

- **Isolamento de dados:** Toda query que toca dados de usuario DEVE filtrar por tenant/org_id. Vazar dados entre tenants e o pior bug possivel neste sistema.
- **Validar nas fronteiras:** Todo input de usuario, parametros de API e dados externos validados com Zod (ou equivalente) nos pontos de entrada. Nao confie em nada externo.
- **Nunca commitar segredos:** Nenhum .env, chave de API, token ou credencial no git. Use .env.example com valores placeholder. Se um segredo for commitado acidentalmente, rotacione imediatamente.
- **Auth blindado:** Rate limit em todos os endpoints de autenticacao. Senhas com bcrypt/argon2. Sessions via cookies httpOnly secure ou JWTs com expiracao adequada.
- **LGPD/Privacidade:** Usuarios devem poder exportar e deletar seus dados pessoais. Logar acesso a dados sensiveis. Minimizar coleta.
- **Seguranca de dependencias:** Auditar antes de adicionar. Nenhum pacote com vulnerabilidades conhecidas. Rodar npm audit regularmente.
- **Prevencao de injecao:** Nunca interpolar input de usuario em queries — queries parametrizadas ou ORM apenas. Sanitizar todo conteudo gerado por usuario antes de renderizar.
- **Headers:** Configurar headers de seguranca em toda resposta: Content-Security-Policy, X-Content-Type-Options, X-Frame-Options, Strict-Transport-Security, Referrer-Policy.
- **Upload de arquivos:** Validar tipo de arquivo lendo magic bytes, nao apenas extensao. Limitar tamanho. Nunca servir uploads do usuario do mesmo dominio sem sanitizacao.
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

---

## Niveis de autonomia — Always / Ask First / Never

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

## Fase de pesquisa (obrigatoria)

Antes de escrever QUALQUER codigo:

1. Ler toda documentacao referenciada
2. Mapear quais arquivos serao criados ou modificados
3. Identificar dependencias e conflitos potenciais
4. Verificar perguntas em aberto no PRD — pergunte se alguma afeta esta tarefa
5. Apresentar um plano curto de implementacao e aguardar aprovacao

---

## Nunca faca

- Instalar dependencias sem perguntar
- Mudar a stack sem justificativa
- Adicionar features fora do escopo do PRD
- Commitar segredos ou .env
- Desabilitar testes falhando
- Usar `any` em TypeScript
- Silenciar erros com try/catch vazio

---

## Fluxo por feature

1. Schema/types
2. Logica de dominio (pura, testavel)
3. I/O (endpoint, server action, query)
4. UI (com estados loading/erro/vazio)
5. Testes (caminho feliz + caso de erro)
6. Revisar (typecheck, lint, testes)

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