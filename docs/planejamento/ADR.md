# ADR — EducaTech

> Architecture Decision Records. Cada um registra uma decisao tecnica significativa, o contexto por tras dela e consequencias.

---

## ADR-001: Target de deploy

**Status:** Accepted

**Context:**
A aplicacao precisa de um ambiente de hospedagem que equilibre custo, escalabilidade e experiencia do desenvolvedor.

**Decision:**
Deploy em Localmente, em ambientes com Windows OS..

**Consequences:**
- Pipeline CI/CD deve mirar em Localmente, em ambientes com Windows OS.
- Variaveis de ambiente gerenciadas via config da plataforma
- Caracteristicas de performance ligadas as restricoes da plataforma

---

## ADR-002: Requisitos de seguranca

**Status:** Accepted

**Context:**
A aplicacao lida com dados de usuarios e deve atender padroes de seguranca.

**Decision:**
Implementar as seguintes medidas de seguranca:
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

**Consequences:**
- Tempo adicional de desenvolvimento para implementacao de seguranca
- Auditorias de seguranca regulares necessarias
- Todos os inputs devem ser validados e sanitizados

---

## ADR-003: Integracoes externas

**Status:** Accepted

**Context:**
A aplicacao precisa se comunicar com servicos externos.

**Decision:**
Integrar com:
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

**Consequences:**
- Downtime de servicos externos afeta nossa aplicacao
- Versionamento de API e rate limits devem ser tratados
- Estrategias de fallback necessarias para integracoes criticas

---

## ADR-004: Niveis de autonomia do agente IA

**Status:** Accepted

**Context:**
Agentes de IA precisam de limites claros para evitar mudancas nao intencionais.

**Decision:**
Definir niveis de autonomia:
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

**Consequences:**
- Agentes vao perguntar antes de tocar em areas protegidas
- Algumas operacoes podem ser mais lentas por necessidade de aprovacao
- Reduz risco de breaking changes nao intencionais

---

## ADR-005: Redesign sobre a base atual, sem trocar de framework.

**Status:** Accepted

**Context:**
Registrado durante o planejamento do projeto.

**Decision:**
Redesign sobre a base atual, sem trocar de framework.
Navegação dentro da barra do topo, com a logo em uma das laterais.
Tela própria para cada atividade.
Banco de questões com versionamento e sorteio por sessão feito no servidor.
Perfil definido pelo domínio do e-mail, com confirmação, e promoção a
coordenador ou administrador continuando manual.
Eventos com outbox no PostgreSQL, sem RabbitMQ ou Kafka.
E-mail de teste local (smtp4dev ou Mailpit) na apresentação.
Nuvem fica só no plano; implantação local no laptop.
Testes escritos primeiro nas regras críticas.

**Consequences:**
- Ver decision log para itens de acompanhamento