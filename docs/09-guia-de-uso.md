# Guia de uso — EducaTech SAAI (PIM IV)

Versão V1.5 (09/11/2026). Este guia substitui o `09-guia-de-uso.pdf` da V1.2.

## Sumário

1. [Visão geral e requisitos](#1-visão-geral-e-requisitos)
2. [Executar no desktop (Web + API)](#2-executar-no-desktop-web--api)
3. [E-mails de confirmação e recuperação](#3-e-mails-de-confirmação-e-recuperação)
4. [Contas e perfis](#4-contas-e-perfis)
5. [Usar a Web](#5-usar-a-web)
6. [Executar no celular (Mobile)](#6-executar-no-celular-mobile)
7. [Funções do PIM III no PIM IV](#7-funções-do-pim-iii-no-pim-iv)
8. [O que ainda falta](#8-o-que-ainda-falta)
9. [Validação e solução de problemas](#9-validação-e-solução-de-problemas)

---

## 1. Visão geral e requisitos

O EducaTech SAAI tem três partes:

- **API ASP.NET Core (.NET 8)**, que também serve o site Web em `http://localhost:5080`;
- **banco PostgreSQL**, com procedures e triggers nas regras críticas;
- **aplicativo Mobile** em React Native/Expo, que consome a mesma API em `/api/v1`.

Para rodar o sistema completo bastam o .NET SDK 8 e o Node.js 24. O PostgreSQL é baixado e iniciado automaticamente dentro do projeto, sem instalar serviço no Windows. Tudo funciona sem internet depois da primeira instalação: fontes, ícones e imagens ficam no próprio projeto.

| Ferramenta | Versão | Para quê | Necessidade |
| --- | --- | --- | --- |
| Git ou GitHub Desktop | atual | Baixar e versionar o repositório | Obrigatório |
| .NET SDK | 8.0.424 (aceita 8.0.4xx mais novo) | Compilar e executar a API | Obrigatório |
| Node.js | 24 LTS | Banco local, testes e Mobile | Obrigatório |
| Microsoft Edge ou Google Chrome | atual | Usar o Web; os testes usam o Edge no Windows | Obrigatório |
| Expo Go (celular) | compatível com Expo SDK 58 | Abrir o app no celular sem compilar | Mobile |
| Android Studio (SDK, emulador e JDK 17) | atual | Emulador Android ou build nativo | Mobile, opcional |
| Android platform-tools (`adb`) | atual | Celular Android ligado por USB | Mobile, opcional |
| Mailpit | atual | Caixa de entrada local para os e-mails do sistema | Opcional (recomendado na apresentação) |
| Docker Desktop | atual | Rodar API e banco em containers | Opcional |
| PostgreSQL | 16 ou mais novo | Banco instalado fora do projeto | Opcional |

Extensões recomendadas para o VS Code:

| Extensão | ID | Uso |
| --- | --- | --- |
| C# Dev Kit | `ms-dotnettools.csdevkit` | Projetos .NET, depuração e testes |
| C# | `ms-dotnettools.csharp` | Linguagem C# |
| Expo Tools | `expo.vscode-expo-tools` | Configuração e depuração do app Expo |
| Playwright Test for VS Code | `ms-playwright.playwright` | Rodar os testes de navegador |
| Prettier | `esbenp.prettier-vscode` | Formatação igual à do projeto |
| PostgreSQL | `ms-ossdata.vscode-pgsql` | Consultar o banco (opcional) |
| Docker | `ms-azuretools.vscode-docker` | Compose e containers (opcional) |

---

## 2. Executar no desktop (Web + API)

Um único comando compila a API, liga o banco, aplica as migrações (001 a 014) e abre o sistema em `http://localhost:5080`. No PowerShell, use `npm.cmd` em vez de `npm`, porque a política de execução do Windows costuma bloquear o `npm.ps1`.

1. Clone o repositório e abra a pasta no VS Code.
2. Na primeira vez, instale as ferramentas do projeto:

   ```powershell
   npm.cmd --prefix tooling ci
   ```

3. Inicie o ambiente de desenvolvimento e deixe o terminal aberto:

   ```powershell
   npm.cmd --prefix tooling run dev
   ```

   Espere aparecer a linha `EducaTech: http://localhost:5080`. Antes disso o servidor ainda está compilando e migrando o banco, e o navegador mostra "não foi possível acessar".

4. Abra `http://localhost:5080` no Edge ou no Chrome. A documentação interativa da API (Swagger) fica em `http://localhost:5080/swagger`.
5. Para encerrar, pressione Ctrl+C no terminal. Os dados continuam em `.local/development-db` para a próxima execução.

Na primeira execução, o comando cria `.local/development.json` com as senhas do banco, a chave JWT e a conta de administrador desta máquina. A pasta `.local` é ignorada pelo Git, então cada integrante tem credenciais próprias.

| Configuração | Padrão | Como trocar (antes do comando) |
| --- | --- | --- |
| Porta da API e do Web | 5080 | `$env:DEV_API_PORT = '5090'` |
| Porta do PostgreSQL local | 55433 | `$env:DEV_DB_PORT = '55434'` |
| Servidor de e-mail | arquivos `.eml` em `.local/mail` | `$env:Email__SmtpHost = 'localhost'` (veja a seção 3) |

O servidor de desenvolvimento só escuta em `localhost`. Por isso o site não abre por outro computador nem pelo navegador do celular na mesma rede. Há dois caminhos alternativos, descritos em [`docs/03-execucao-e-api.md`](03-execucao-e-api.md):

- **Docker Compose:** copie `infra/docker/.env.example` para `infra/docker/.env`, preencha as senhas e a chave JWT e rode `docker compose --env-file infra/docker/.env -f infra/docker/compose.yaml up --build -d`.
- **PostgreSQL instalado:** configure `ConnectionStrings__Database`, `Bootstrap__Email` e `Bootstrap__Password`, rode a API com `--migrate --bootstrap` e depois `tooling/scripts/start-local.ps1`.

---

## 3. E-mails de confirmação e recuperação

Toda conta nova precisa confirmar o e-mail antes do primeiro acesso, e "Esqueci minha senha" envia um link de recuperação. O sistema não depende de um serviço de e-mail externo:

- **Sem configuração:** cada mensagem vira um arquivo `.eml` em `.local/mail`. Abra o arquivo no navegador ou no Outlook e clique no link.
- **Com Mailpit (recomendado na apresentação):** inicie o `mailpit.exe` e defina `$env:Email__SmtpHost = 'localhost'` antes do `npm.cmd --prefix tooling run dev`. A caixa de entrada fica em `http://localhost:8025`.

Os links de confirmação e de nova senha valem por tempo limitado e só uma vez. O link de nova senha vale 30 minutos; ao trocar a senha, as sessões abertas em outros aparelhos são encerradas. Quem perdeu o link de confirmação pode pedir outro em "Reenviar link de confirmação", na tela de login.

---

## 4. Contas e perfis

O sistema tem quatro perfis: **Aluno**, **Professor**, **Coordenador** e **Administrador**. As permissões são conferidas pela API e pelo banco, por perfil e por vínculo com a disciplina.

| Perfil | Como a conta é criada | O que faz |
| --- | --- | --- |
| Administrador | A conta inicial é gerada pelo comando de desenvolvimento; dados em `.local/development.json` | Usuários e perfis, domínios de e-mail, tudo o que o coordenador faz |
| Coordenador | Um administrador promove uma conta existente | Atribuir disciplinas a professores, avisos, calendário, notas, relatórios |
| Professor | Cadastro público com e-mail de domínio institucional (`@educatech.edu.br`), confirmado por e-mail | Gerenciar as disciplinas vinculadas, banco de questões, notas e frequência dos seus alunos |
| Aluno | Cadastro público com qualquer outro e-mail, confirmado por e-mail | Matrícula, atividades, avaliações, fórum, certificados e app Mobile |

Este guia não traz senhas: credenciais nunca vão para o repositório. As senhas que apareciam no PDF da V1.2 foram trocadas em 09/11/2026. No computador onde o projeto foi desenvolvido, as contas de teste (`coordenacao@`, `professor@` e `aluno@educatech.local`) têm as senhas em `.local/development.json`, no campo `testAccounts`, e a do administrador em `adminPassword`. Para preparar contas de teste em outro computador:

1. Rode `npm.cmd --prefix tooling run dev` e entre como administrador com os dados de `.local/development.json`.
2. Na tela de acesso, em **Criar conta**, cadastre cada pessoa e confirme o e-mail (seção 3). E-mails `@educatech.edu.br` viram professor; os demais, aluno.
3. Como administrador, abra **Gestão → Usuários**, mude o perfil para Coordenador quando necessário e salve.
4. Como coordenador ou administrador, abra **Gestão → Alunos e notas** e use **Atribuir disciplinas** no professor.

Regras de acesso:

- **Senha:** de 15 a 128 caracteres, sem exigir tipos de caractere. Uma frase fácil de lembrar funciona bem. Senhas muito comuns são recusadas.
- **Domínios de e-mail:** o administrador edita a lista em **Gestão → Usuários → Domínios de e-mail**. O cadastro público nunca escolhe o perfil a partir de dados enviados pelo usuário; coordenação e administração são sempre atribuídas manualmente.
- **Limite de tentativas:** login, cadastro e recuperação aceitam até 10 tentativas por minuto em cada endereço.

---

## 5. Usar a Web

### 5.1 Navegação comum

- **Barra do topo:** logo, setas de voltar e avançar, menu principal (o grupo **Gestão** abre uma lista para a equipe), busca, sino de notificações e o atalho para **Perfil e configurações**, onde fica **Sair da conta**.
- **Telas estreitas (celular ou texto ampliado):** o menu principal passa para o botão de menu, que abre um painel lateral com todos os destinos.
- **Busca rápida:** botão da lupa, Ctrl+K ou a tecla "/". Encontra disciplinas, atividades e tópicos do fórum que você pode ver. Enter abre o primeiro resultado; Esc fecha.
- **Notificações:** o sino mostra o número de não lidas. Chegam notificações de novo aviso, resposta no fórum, nota ou frequência lançada, certificado emitido e novo evento no calendário. Clicar numa notificação abre o destino e a marca como lida; "Marcar todas como lidas" limpa a lista.
- **Rodapé:** Ajuda (perguntas frequentes), Política de privacidade, Quem somos e Acessibilidade e convivência.

### 5.2 Visitante

Sem entrar, é possível ver o catálogo de disciplinas e as páginas institucionais. O Início mostra o aviso "Você está navegando como convidado" e o desempenho fica bloqueado até o login.

### 5.3 Aluno

- **Início:** saudação com relógio, cartão "Continue de onde parou", suas disciplinas com progresso, resumo de desempenho, certificados e comunidade.
- **Disciplinas:** cada cartão tem a capa da disciplina (cor e ícone). **Acessar disciplina** faz a matrícula e abre a disciplina.
- **Disciplina:** as unidades aparecem como uma trilha. Cada atividade concluída libera a próxima; em disciplinas sequenciais, as seguintes ficam com cadeado. O botão principal continua de onde você parou, e **Reiniciar disciplina** abre um novo ciclo de estudo sem apagar notas, tentativas nem certificados.
- **Atividade (modo foco):** mostra a barra de progresso da disciplina e o conteúdo.
  - **Concluir e ir para a próxima** é o caminho principal; **Marcar como feita** conclui e fica na mesma página.
  - **Desfazer conclusão** corrige um engano. Em disciplinas sequenciais, desfaça primeiro a última concluída; depois do certificado, não é mais possível desfazer.
- **Avaliações:**
  - **Abrir avaliação** inicia a tentativa: as questões são sorteadas para você, há cronômetro e mapa de questões, e cada resposta é salva no servidor durante a prova.
  - **Enviar avaliação** pede confirmação e mostra a nota e a correção comentada.
  - São 3 tentativas por padrão (o professor ajusta de 1 a 20), e vale a maior nota.
- **Meu desempenho:** progresso médio, nota de 0 a 10, frequência lançada pela equipe, nível por disciplina e histórico de avaliações.
- **Calendário e Avisos:** eventos do mês (navegue entre meses) e comunicados da instituição.
- **Certificados:** emitidos pelo banco ao cumprir os requisitos (atividades concluídas e nota mínima 7 em cada avaliação). **Visualizar e imprimir certificado** permite imprimir ou salvar em PDF; o identificador é verificável.
- **Fórum da disciplina:** na tela da disciplina.
  - Abra tópicos e responda.
  - Edite a própria mensagem por até 15 minutos e oculte o que é seu a qualquer momento.
- **Perfil e configurações:**
  - **Meus dados:** dados pessoais opcionais (CPF, telefone, endereço) e, pela LGPD, **Baixar meus dados** (cópia em JSON) e **Excluir minha conta**. A exclusão anonimiza a conta na hora e não pode ser desfeita; notas e tentativas ficam sem identificação.
  - **Aparência e acessibilidade:** tema (igual ao sistema, claro ou escuro), tamanho do texto (padrão, grande ou maior), alto contraste e reduzir animações. As escolhas valem só neste navegador.

### 5.4 Professor

Tudo o que o aluno vê, mais as funções da equipe nas disciplinas vinculadas:

- **Gestão → Gestão de conteúdo:**
  - Criar e editar disciplinas, com cor e ícone da capa.
  - Adicionar unidades e atividades, com data de liberação opcional, e criar avaliações com questões e explicações.
  - Excluir uma atividade arquiva e preserva o histórico.
- **Gerenciar atividades** (na disciplina): editar e reordenar unidades e atividades.
- **Banco de questões** (na avaliação): ver as questões ativas com a alternativa correta, editar (cada edição cria uma nova versão; tentativas antigas não mudam), arquivar e configurar sorteio, embaralhamento, duração e tentativas.
- **Gestão → Alunos e notas:** lista dos seus alunos. **Ver / Notas** lança nota e frequência com justificativa; o lançamento fica registrado em auditoria e não apaga os anteriores.
- **Alunos em risco** (na disciplina): pontuação de risco de abandono ou reprovação, com o motivo de cada ponto. Serve para oferecer apoio, nunca para punir.
- **Fórum:** a equipe da disciplina oculta mensagens informando o motivo; nada é apagado.
- **Calendário:** **Adicionar ao calendário** cria eventos.
- **Gestão → Relatórios:**
  - Painel com alunos ativos, matrículas, progresso médio, nota média, atividades concluídas por semana (últimas 8), distribuição de risco e disciplinas que pedem atenção.
  - A tabela por disciplina exporta CSV.
  - Para o professor, os números consideram só as disciplinas vinculadas a ele.

### 5.5 Coordenador

Tudo o que o professor faz, em todas as disciplinas, mais:

- **Gestão → Alunos e notas:** alunos e professores. **Atribuir disciplinas** define quais disciplinas cada professor administra.
- **Avisos:** **Publicar aviso** envia um comunicado a todos os usuários.
- **Gestão → Relatórios:** os mesmos indicadores, considerando todas as disciplinas.

### 5.6 Administrador

Tudo o que o coordenador faz, mais **Gestão → Usuários**:

- mudar perfil e situação (ativo ou inativo) de cada conta, o que encerra as sessões dela;
- editar os domínios de e-mail que definem o perfil inicial no cadastro público.

---

## 6. Executar no celular (Mobile)

O app roda no emulador Android ou num celular Android ligado por USB. Conexão por Wi-Fi e iPhone ainda não funcionam, porque a API de desenvolvimento só aceita conexões de `localhost`. Nenhum dos caminhos abaixo foi testado nesta máquina, que não tem o Android SDK instalado.

1. Deixe o desktop rodando em um terminal (`npm.cmd --prefix tooling run dev`).
2. Em outro terminal, prepare o app:

   ```powershell
   Set-Location mobile
   Copy-Item .env.example .env
   npm.cmd ci
   ```

3. Edite `mobile/.env` com o endereço da tabela abaixo.
4. Inicie o Expo com `npm.cmd start -- --clear`. O `--clear` é necessário sempre que o `.env` mudar, porque o endereço fica gravado no pacote do app.

| Onde roda | `EXPO_PUBLIC_API_URL` em `mobile/.env` | Preparação extra |
| --- | --- | --- |
| Emulador do Android Studio | `http://10.0.2.2:5080/api/v1` | Abra o emulador antes e pressione `a` no terminal do Expo |
| Celular Android por USB | `http://localhost:5080/api/v1` | Ative a depuração USB e rode `adb reverse tcp:5080 tcp:5080` e `adb reverse tcp:8081 tcp:8081` |
| Celular por Wi-Fi ou iPhone | ainda não suportado | Exige API publicada com HTTPS ou mudança no servidor de desenvolvimento |

Com o Expo iniciado, abra o projeto no Expo Go (pressione `a` no terminal ou leia o QR Code). Se o Expo Go instalado não aceitar a versão do projeto (Expo SDK 58), gere o app nativo com `npm.cmd run android`, que exige Android Studio, Android SDK e JDK 17.

Telas do app:

- **Conta:** Entrar, Criar conta e Esqueci minha senha.
- **Estudo:** Início com "Continue de onde parou", Disciplinas com matrícula, a disciplina em trilha e a atividade em modo foco ("Concluir e ir para a próxima").
- **Avaliação:** cronômetro, rascunho salvo no servidor e correção comentada.
- **Acompanhamento:** Desempenho, Calendário, Avisos e Certificados.
- **Comunidade:** Fórum e tópicos.
- **Cabeçalho:** Busca, Notificações e o atalho para o perfil.
- **Meu aprendizado:** histórico de notas, exportar dados, excluir conta e Aparência e acessibilidade.
- **Pendências:** fila de sincronização.

Conclusões feitas sem internet ficam numa fila e são enviadas quando a conexão volta. Calendário, avisos, certificados, desempenho e a primeira página de notificações ficam em cache para leitura offline. A administração é feita só no Web.

O comando `npx expo export --platform android` apenas confere se o pacote JavaScript compila. Ele não gera APK nem substitui o teste num aparelho.

---

## 7. Funções do PIM III no PIM IV

As funções do protótipo do PIM III foram conferidas uma a uma. No protótipo, usuários, notas e progresso ficavam só na memória do navegador; no PIM IV, tudo passa pela API e pelo banco.

| Área | Função do PIM III | Como funciona no PIM IV |
| --- | --- | --- |
| Acesso | Login com Aluno ou Instituição e cargo | Login só com e-mail e senha; o perfil vem da conta. Senha com hash, sessão JWT renovada automaticamente |
| Acesso | Cadastro com confirmação de senha e máscaras de CPF, telefone e CEP | Confirmação por e-mail; perfil definido pelo domínio do e-mail; CPF opcional, validado e único; matrícula gerada pelo servidor |
| Acesso | Sair com confirmação | Em Perfil e configurações; revoga a sessão no servidor |
| Perfil | Meus dados (CPF, telefone, endereço, cidade, UF, CEP) | Editáveis e salvos no banco; exportação e exclusão da conta (LGPD) |
| Perfil | Menus diferentes por perfil | Aluno, Professor, Coordenador e Administrador, com permissões conferidas pela API |
| Início | Saudação, relógio, sugestão, continuar de onde parei, desempenho | Dados reais de matrícula; versão para visitante com desempenho bloqueado |
| Disciplinas | Cinco disciplinas com cores, ícones, progresso e medalhas | Capa com cor e ícone escolhidos de uma lista fixa; níveis de evolução; aviso para convidado |
| Aprendizagem | Unidades, atividades, cadeados e barra de conclusão | Trilha com liberação em sequência e por data, conferida no servidor; modo foco |
| Aprendizagem | Leituras de ADS (introdução e exercícios) | Texto original guardado no banco |
| Aprendizagem | Continuar e reiniciar disciplina | Reiniciar abre um novo ciclo sem apagar notas, tentativas nem certificados |
| Avaliações | Quiz com imagem, mapa, anterior e próxima, 30 minutos | Sorteio por aluno, gabarito e nota no banco, prazo e rascunhos no servidor, correção comentada |
| Desempenho | Relatório com progresso, nota e frequência | Nota de 0 a 10, frequência lançada pela equipe e histórico de avaliações |
| Gestão | Lista de usuários conforme o perfil | Professor vê seus alunos; coordenador vê alunos e professores; administrador vê todos |
| Gestão | Editar notas do aluno | Novo lançamento com justificativa, registrado em auditoria |
| Gestão | Editar, adicionar e excluir atividades e unidades | Salvo no banco; excluir arquiva e preserva o histórico |
| Gestão | Professor gerencia só disciplinas atribuídas | Atribuição pela coordenação ou administração |
| Comunicação | Calendário mensal e Adicionar ao calendário | Eventos salvos, navegação entre meses e notificação |
| Comunicação | Avisos e Enviar aviso global | Coordenação e administração publicam; todos leem e são notificados |
| Comunidade | Fórum ou comunidade | Fórum por disciplina com edição, ocultação e moderação |
| Certificados | Modal de certificado e download | Emitido pelo banco ao cumprir os requisitos, com identificador verificável, impressão ou PDF |
| Navegação | Menu lateral, setas, logo, abertura com logo | Mantidos no novo visual, com diálogos acessíveis |
| Páginas | Ajuda, Privacidade e Quem somos | Perguntas frequentes, política com LGPD e texto institucional |
| Inclusão | Recurso de LIBRAS | Pendente (seção 8) |

Além do protótipo, o PIM IV acrescentou:

- **Gestão:** relatórios gerenciais com painel e exportação CSV, banco de questões com versões e indicadores de risco.
- **Uso diário:** busca, notificações, tema escuro e painel de acessibilidade.
- **Mobile e operação:** o aplicativo Mobile com sincronização offline, Docker, CI e o plano de nuvem.

O detalhamento das adaptações está em [`docs/08-auditoria-interface-original.md`](08-auditoria-interface-original.md).

---

## 8. O que ainda falta

As etapas 4 a 9 do manual estão implementadas no código. Faltam testes em aparelho e em ambiente real, alguns requisitos do PIM III adiados com aprovação do grupo e a parte escrita.

| Pendência | Etapa do manual | O que já existe | Status |
| --- | --- | --- | --- |
| Teste em aparelho: login, modo avião, sincronização e volta da conexão | Etapa 5 — Mobile | App validado por TypeScript e exportação do pacote Android | A fazer |
| Usar o app por Wi-Fi ou iPhone (API acessível na rede ou publicada com HTTPS) | Etapa 5 — Mobile | Só emulador e celular Android por USB | A fazer |
| Gerar o app nativo Android (APK ou build de desenvolvimento) | Etapa 5 — Mobile | Pacote JavaScript exportado; Android SDK não instalado | A fazer |
| Teste com leitor de tela (NVDA no Web, TalkBack no app) | Etapa 3 — Acessibilidade | Rótulos, teclado, foco visível, contraste, texto ampliado e movimento reduzido | A fazer |
| Recurso de LIBRAS (vídeos locais) | Requisito do PIM III | Adiado com aprovação do grupo, registrado em `docs/06` | Versão futura |
| Rodar o Docker Compose e o pipeline de CI no GitHub | Etapa 8 — Nuvem e DevOps | Dockerfile, Compose, `.github/workflows/ci.yml` e plano em `docs/05-infraestrutura.md` | A fazer |
| Implantar em uma conta de nuvem real (diferencial, opcional) | Objetivos — diferencial | Plano de execução em `docs/05-infraestrutura.md` | Opcional |
| Diagrama de classes atualizado (diagramas do PIM III em Astah) | Etapas 6 e 7 — Arquitetura e Banco | Diagramas de arquitetura, sequência e MER em `docs/01` e `docs/02` | A fazer |
| Confirmar se o professor pode criar disciplinas (no PIM III não podia) | Etapa 4 — Web, estrutura administrativa | Hoje o professor cria e passa a gerenciar a disciplina | Decisão do grupo |
| Dependentes e cancelamento de matrícula | Requisitos do PRD | Fora do escopo desta versão | A fazer |
| Relatório acadêmico (20 a 30 páginas de desenvolvimento) | Entrega do PIM | Documentação técnica em `docs/` | A fazer |

Concluído desde a V1.2: recuperação de senha por e-mail, confirmação de e-mail no cadastro, fórum, indicadores de risco, exportação e exclusão de dados (LGPD), banco de questões com versões e o novo visual na Web e no app.

---

## 9. Validação e solução de problemas

Na execução de 09/11/2026 passaram 253 verificações de API, SQL e segurança, 8 cenários no navegador e 10 testes unitários (fila do Mobile e tokens de design). Rode os comandos abaixo antes de entregar ou depois de mudar o código.

| Comando | O que confere |
| --- | --- |
| `dotnet build backend/EducaTech.sln` | Compilação da API |
| `npm.cmd --prefix tooling test` | Fila de sincronização do Mobile e tokens de design |
| `npm.cmd --prefix tooling run test:web` | Banco temporário, API, SQL, segurança e navegação real no Edge |
| `npm.cmd --prefix mobile run typecheck` | Tipos TypeScript do app |
| `npm.cmd --prefix tooling run check:repository` | Arquivos que não devem ir para o GitHub |

O `test:web` cria um banco separado e não mexe nos dados de `.local/development-db`.

| Problema | Causa provável | Solução |
| --- | --- | --- |
| "npm.ps1 não pode ser carregado" | Política de execução do PowerShell | Use `npm.cmd` no lugar de `npm` |
| Navegador mostra "não foi possível acessar" | Servidor ainda iniciando, encerrado, ou acesso por outro endereço | Espere a linha `EducaTech: http://localhost:5080`; use `localhost`, não o IP da máquina |
| Tela com partes antigas (outro logo, "Sair" na barra, sem busca) | Cópia antiga guardada pelo navegador | Recarregue com Ctrl+F5; a versão atual já evita esse cache |
| Porta 5080 ou 55433 ocupada | Outra instância já está rodando | Feche o outro terminal ou defina `DEV_API_PORT` ou `DEV_DB_PORT` |
| "Confirme seu e-mail" ao entrar | Conta ainda não confirmada | Abra o link do e-mail (seção 3) ou use **Reenviar link de confirmação** |
| Não chegou o e-mail | Sem Mailpit, as mensagens viram arquivos | Procure o `.eml` mais recente em `.local/mail` |
| Login recusado após várias tentativas | Limite de 10 tentativas por minuto | Aguarde um minuto |
| Senha do administrador local esquecida | Senha gerada automaticamente | Consulte `.local/development.json` |
| App mostra "Configure EXPO_PUBLIC_API_URL" | `mobile/.env` ausente ou Expo sem limpar o cache | Crie o `.env` e rode `npm.cmd start -- --clear` |
| App não conecta à API | Endereço errado, API parada ou `adb reverse` ausente | Confira a tabela da seção 6 e se o desktop está rodando |
| Erro 400 "Bad Request" no app | Endereço fora da lista de hosts permitidos | Use `localhost`, `127.0.0.1` ou `10.0.2.2` |
| `test:web` falha ao abrir o navegador | Edge ausente (Windows) ou Chromium ausente (Linux) | Instale o Edge, ou rode `npx playwright install chromium` no Linux |
