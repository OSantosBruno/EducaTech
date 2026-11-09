# PRD — EducaTech

> Product Requirements Document | v1.1
> Generated on 08/11/2026
> **PRD Score: 94/100** — Ready for implementation

| Area | Score | Status |
|------|-------|--------|
| Problem | 15/15 | OK |
| Solution | 10/10 | OK |
| Goals & Metrics | 10/10 | OK |
| Scope | 10/10 | OK |
| Personas | 8/8 | OK |
| Features | 12/12 | OK |
| Journeys | 8/8 | OK |
| Technical | 4/10 | PARTIAL |
| Non-functional | 7/7 | OK |
| Risks & Assumptions | 5/5 | OK |
| Evidence | 5/5 | OK |

---

---

## Resumo Executivo

**Problema:** ESTRUTURA DA INTERFACE
**Solucao:** 1. ACESSO (login, cadastro, senha)
**Escopo:** 8 funcionalidades (4 must, 3 should, 1 could)
**Stack:** _nao definido_
**Usuarios-alvo:** 51 personas definidas
**Objetivo principal:** Permitir que cada nível de acesso consiga efetuar todas as suas funções sem encontrar uma barreira no software. 

> Este e um resumo auto-gerado. Veja as secoes abaixo para detalhes completos.

---

## 1. Visao geral

**Tipo:** Outro
**Fase:** v1 → v2 (evolucao)
**Pitch:** Projeto acadêmico de um sistema fictício de Avaliação e Aprendizado Integrado, plataforma de ensino e educação.
**Stack:** _nao definido_

---

## 2. Problema

ESTRUTURA DA INTERFACE

 - Navegação espalhada: os links ficam numa faixa abaixo do header, que repete parte do que está
   no menu lateral (drawer). Calendário, Avisos e Certificados só aparecem no drawer, então quem
   não abre o menu não encontra esses recursos.
 - Quase todas as disciplinas ficam com a mesma cor e ícone: a função courseStyle usa o último
   caractere do identificador da disciplina como número. Se ele for letra (a até f), 0 ou de 6 a
   9, o resultado cai no padrão. Só os finais 1 a 5 ganham cores diferentes.
 - Título pode sumir em disciplinas fora da primeira página: as telas de disciplina e de avaliação
   buscam a lista de cursos sem informar a página, e a API devolve 50 itens por página. Se a
   disciplina estiver em outra página, o título vira o texto genérico "Atividades da disciplina".
 - Página da disciplina longa demais: cada atividade abre dentro da própria lista, em vez de ter
   uma tela própria.
 - Emojis no lugar de ícones: não combinam com um visual tecnológico e variam conforme o sistema
   operacional.
 - Telas recriadas a cada clique: o HTML é substituído por inteiro a cada troca de rota, então
   posição de rolagem e estado da tela se perdem.
 - Mobile sem navegação de verdade: tudo fica num único arquivo (App.tsx) e o único retorno é
   "Voltar ao início", que sempre leva para a home. [inferência] O botão voltar do Android
   provavelmente fecha o app.

 FUNCIONAMENTO

 - Sem recuperação de senha: existe só um link sem função. Quem esquece a senha fica sem acesso e
   depende de um administrador.
 - Login confuso: a pessoa escolhe "Tipo de acesso" e "Cargo". Se escolher errado, o sistema faz o
   login, depois desloga e mostra erro.
 - Entrada de professores travada: professores e coordenadores precisam ser promovidos manualmente
   pelo administrador.
 - Senha exigente: são 12 caracteres ou mais, com maiúscula, minúscula, número e símbolo. Isso
   aumenta a desistência no cadastro.
 - Sessão em várias abas: em navegadores sem Web Locks, abrir mais de uma aba pode forçar novo
   login, como a própria documentação admite.
 - Avaliações no Mobile: exigem conexão. O envio automático no fim do tempo só acontece com a tela
   aberta.
 - Conclusão sem volta: marcar uma atividade como concluída não pode ser desfeito. Combinado com o
   bloqueio sequencial, um toque errado não tem como ser corrigido.

 QUANTIDADE E QUALIDADE DAS FUNCIONALIDADES

 - Aulas só em texto puro, sem vídeo, imagem, link, formatação ou anexo. Efeito: conteúdo pobre,
   parecido com um PDF.
 - Questões não podem ser editadas depois de criadas e não há sorteio. Efeito: um erro numa
   questão obriga a recriar a avaliação, e todos os alunos recebem a mesma prova.
 - Fórum e comunidade existem só como placeholder. Efeito: nenhuma interação entre alunos ou com
   professores.
 - Sem notificações (push ou e-mail). Efeito: ninguém fica sabendo de avisos, prazos ou eventos
   novos.
 - Sem busca no catálogo. Efeito: achar uma disciplina fica difícil quando o catálogo cresce.
 - O Mobile tem só início, disciplinas, perfil, sincronização e quiz. Efeito: faltam calendário,
   avisos, certificados e desempenho em relação à Web.
 - Gamificação limitada a 4 medalhas por percentual de progresso. Efeito: pouco estímulo para
   continuar.
 - [inferência] O resultado do quiz mostra só a nota, sem explicar os erros. Efeito: o aluno não
   aprende com o que errou.

 O QUE FARIA OS USUÁRIOS ABANDONAREM (DO MAIS GRAVE PARA O MENOS GRAVE)

 1. Não conseguir entrar: sem recuperação de senha, com a escolha confusa de tipo de acesso e a
    senha exigente. Quem trava aqui não volta.
 2. Conteúdo sem atrativo: aulas só em texto, sem mídia, contra concorrentes cheios de vídeo.
 3. App mobile incompleto: o aluno usa principalmente o celular e lá encontra menos recursos.
 4. Nenhum motivo para voltar: sem notificações nem comunidade, o uso depende só da iniciativa do
    aluno.
 5. Frustração com avaliações: prova sempre igual, sem explicação dos erros e com risco de perder
    o tempo quando está offline.
 6. Professores sem autonomia: dependem do administrador para ter acesso e não conseguem corrigir
    questões. Sem professores ativos, o conteúdo para de ser atualizado e os alunos vão embora em seguida.

### Contexto e quem sente
Os principais afetados com os problemas atuais são os alunos, pois terão dificuldade de aprender através da plataforma. Ainda por cima, a interface atual está pouco intuitiva e muito confusa, o que faz com que a utilização por outros usuários, como membros da instituição, também seja afetada.

### Custo de nao resolver
Estima-se a perda de 20%–35% dos usuários devido às grandes dificuldades por todo o projeto, principalmente durante a experiência de acesso, aprendizagem e permanência.

---

## 3. Solucao

1. ACESSO (login, cadastro, senha)

 Solução:
 - O nível de acesso passa a ser definido pelo domínio do e-mail, a partir de uma lista
   configurável.
 - A conta só fica ativa depois da confirmação por um link enviado ao e-mail.
 - Contas institucionais começam com o menor privilégio possível (professor sem disciplinas
   atribuídas); a promoção a coordenador ou administrador continua manual.
 - Entra a recuperação de senha por e-mail, com token de uso único.
 - A regra de composição da senha sai e fica só o tamanho mínimo, mais uma lista de senhas comuns
   ou vazadas, como recomenda o NIST.

2. NAVEGAÇÃO E VISUAL

 Solução:
 - Navegação principal visível dentro da barra do topo, com a logo à esquerda.
 - O drawer só aparece em telas estreitas e guarda apenas itens secundários.
 - Um único conjunto de tokens de design (cores, tipografia, espaçamento), compartilhado entre Web
   e Mobile.
 - Ícones vetoriais no lugar de emojis.
 - Cor da disciplina gravada no banco, em vez de derivada do identificador.

3. MOBILE

 Solução:
 - Usar uma biblioteca de navegação em pilha (expo-router ou React Navigation), que faz o botão
   voltar do Android funcionar.
 - Separar App.tsx em telas e componentes.
 - Trazer para o app as telas que faltam: atividade, calendário, avisos, certificados e
   desempenho.

4. ATIVIDADES

 Solução:
 - Cada atividade ganha uma tela própria, com endpoint dedicado, botões de anterior e próxima, e o
   botão "Marcar como feita".
 - Conteúdo com formatação (Markdown sanitizado), imagens e vídeos incorporados por link.
 - Desmarcar só é permitido enquanto não houver certificado emitido.

 5. AVALIAÇÕES

 Solução:
 - Banco de questões por avaliação, com edição por versionamento (a questão antiga é arquivada e a
   nova é criada).
 - Sorteio de N questões por sessão, gravado no banco para que a correção use exatamente o
   conjunto sorteado.
 - Feedback ao final: alternativa correta e explicação, mostrados só depois do envio.

 6. RETENÇÃO

 Solução:
 - Notificações por e-mail e push para prazos, avisos e atividades liberadas.
 - Painel inicial com "o que fazer agora".
 - Um fórum simples por disciplina, que pode ficar para uma fase posterior.

 7. MEDIÇÃO

 Solução: eventos anônimos de uso registrados no próprio PostgreSQL (funil, falhas de login, uso
 da navegação, retenção), com um painel nos relatórios que já existem.

### Por que essa abordagem
1. ACESSO (login, cadastro, senha)

Por que essa e não outra:
 - Manter os seletores de perfil na tela: confunde o usuário e não protege nada, porque o papel já
   está gravado no servidor.
 - Login institucional (SSO, Google Workspace ou Microsoft): seria o ideal, mas depende de
   integração com uma instituição real, que não existe neste projeto acadêmico.
 - Domínio sem confirmação de e-mail: qualquer pessoa poderia se cadastrar com um endereço
   institucional e virar staff. A confirmação por e-mail resolve a segurança e a recuperação de
   senha com o mesmo mecanismo de envio.

 2. NAVEGAÇÃO E VISUAL

 Por que essa e não outra:
 - A NN/g mediu que navegação visível é usada quase o dobro de vezes no desktop. Esconder tudo no
   menu lateral é a causa dos 60% de destinos pouco vistos.
 - Adotar um framework (React, Vue) na Web: aumentaria o escopo sem necessidade. O problema é a
   organização das telas, não a ferramenta.
 - Tokens compartilhados evitam o problema atual de dois temas CSS diferentes e garantem a mesma
   identidade nas duas plataformas.

 3. MOBILE

 Por que essa e não outra:
 - 60% dos brasileiros acessam a internet só pelo celular.
 - Depender só da Web responsiva: perderia a fila offline e o armazenamento seguro de sessão, que
   já funcionam no app.
 - Reescrever em Flutter ou nativo: jogaria fora código funcional sem ganho para o usuário.

 4. ATIVIDADES

Por que essa e não outra:
 - Expandir a atividade dentro da lista gera páginas longas e não deixa compartilhar o link de uma
   atividade.
 - Markdown sanitizado em vez de HTML livre: evita XSS e dispensa um editor visual complexo.
 - Vídeo por link em vez de upload: evita infraestrutura de armazenamento e streaming, que o
   projeto não tem.

 5. AVALIAÇÕES

Por que essa e não outra:
 - Editar a questão diretamente no banco alteraria a correção de tentativas antigas e quebraria o
   histórico imutável.
 - Sortear no navegador exporia as questões e permitiria trapaça; no servidor, o gabarito continua
   protegido.
 - O feedback corretivo tem efeito médio comprovado na aprendizagem (d = 0,48) e custa pouco para
   implementar.

 6. RETENÇÃO

 Por que essa e não outra:
 - Estudo da Airship mostra que, sem mensagens, só 5% dos usuários continuam ativos após 90 dias.
 - Gamificação extra (pontos, rankings) vem depois: só funciona se o aluno lembra de voltar, e
   quem lembra é a notificação.
 - O e-mail aproveita a infraestrutura de envio criada no item 1, então tem custo baixo.

 7. MEDIÇÃO

 Por que essa e não outra:
 - Hoje não há nenhum dado real; sem medição, as prioridades acima continuam sendo hipóteses.
 - Ferramentas externas (Google Analytics e similares): envolvem questões de LGPD e cookies.
   Guardar os dados no próprio banco é suficiente para este volume de uso.

---

## 4. Objetivos e Metricas

### Objetivos de produto
- Permitir que cada nível de acesso consiga efetuar todas as suas funções sem encontrar uma barreira no software. 
- Entregar uma interface limpa, moderna e intuitiva ao usuário
- Manter o sistema seguro e seguindo as regras do manual da instituição

### Metricas de sucesso
- O sistema segue todas as regras do manual da instituição

- Um usuário comum consegue criar uma conta e acessar as diferentes funcionalidades do sistema sem enfrentar uma barreira que o faça desistir de continuar utilizando o sistema.

- O uso do sistema é intuitivo, onde o usuário consegue descobrir como funciona sem precisar de um tutorial. Simples de entender.

### Como medir
- Definir baseline ANTES de comecar o desenvolvimento
- Medir em: dia do lancamento, 7 dias, 30 dias, 90 dias
- Se uma metrica estiver indo mal apos 30 dias, acionar revisao

### Framework HEART

| Dimensao | Objetivo | Sinal | Metrica |
|-----------|----------|--------|---------|
| **Happiness** | Usuarios satisfeitos | Respostas de survey, avaliacoes | NPS, CSAT |
| **Engagement** | Usuarios usam o produto ativamente | Frequencia de sessao, uso de features | DAU/MAU, acoes/sessao |
| **Adoption** | Novos usuarios fazem onboarding | Signups, conclusao do onboarding | Taxa de ativacao |
| **Retention** | Usuarios voltam | Visitas de retorno, churn | Retencao D7/D30 |
| **Task success** | Usuarios completam fluxos-chave | Taxa de conclusao, erros | Taxa de sucesso, tempo-na-tarefa |

> Preencha alvos especificos para cada dimensao com base nos objetivos de produto acima.

---

## 5. Escopo

### Dentro do escopo
Interface (Web e Mobile)
 - Novo visual da Web e do Mobile, mais moderno e tecnológico, baseado no protótipo e nos designs
   que você vai fornecer.
 - Tokens de design compartilhados entre Web e Mobile (cores, tipografia, espaçamento) e ícones
   vetoriais.
 - Navegação dentro da barra do topo, com a logo em uma das laterais.
 - Telas responsivas, adaptadas a diferentes dispositivos e resoluções.
 - Acessibilidade no sistema: contraste, navegação por teclado, compatibilidade com leitores de
   tela e recurso de LIBRAS.

 Funcionalidades que já existem e precisam continuar (Web)
 - Perfis de administrador, coordenador, professor e aluno, com controle de acesso.
 - Dados pessoais, com tratamento conforme a LGPD.
 - Disciplinas e matrícula.
 - Atividades em sequência, com retomada e reinício.
 - Quiz com cronômetro, mapa de questões e imagem.
 - Notas e frequência.
 - Medalhas.
 - Certificados com verificação pública.
 - Calendário e avisos.
 - Páginas de ajuda, privacidade e quem somos.
 - Gestão de conteúdo e de usuários, e atribuição de professores.
 - Relatórios de desempenho e exportação em CSV.

 Novas funcionalidades e as que precisam passar a funcionar (Web)
 - Tela própria para cada atividade, com o conteúdo completo.
 - Marcar atividade como feita (e desfazer, se for aprovado).
 - Avaliações com banco de questões por avaliação: criar, editar com versionamento, arquivar e
   sortear questões por sessão.
 - Nível de acesso definido pelo domínio do e-mail, sem os seletores de tipo de acesso e cargo.
 - Confirmação de e-mail no cadastro.
 - Recuperação de senha por e-mail.
 - Fórum ou comunidade funcional.

 Mobile (React Native/Expo)
 - Navegação em pilha, com o botão voltar do Android funcionando.
 - Telas: início, disciplinas, atividade, avaliação, perfil, desempenho, calendário, avisos,
   certificados, comunidade e sincronização.
 - Autenticação, sessão salva no SecureStore e integração com as mesmas APIs da Web.
 - Sincronização offline das atividades marcadas como feitas.

 Backend (.NET 8)
 - Arquitetura em camadas (Domain, Application, Infrastructure, API) com orientação a objetos:
   encapsulamento, herança, polimorfismo e abstração.
 - APIs REST com OpenAPI.
 - Segurança: JWT, refresh token, controle de acesso por perfil e rate limit.
 - Novos endpoints: atividade, banco de questões, configuração da avaliação, confirmação de
   e-mail, recuperação de senha, fórum e indicadores.
 - Política de acesso por domínio de e-mail, configurável.
 - Envio de e-mail por SMTP ou por um provedor de e-mail.

 Banco de dados (PostgreSQL)
 - Modelos conceitual (MER), lógico e físico, e script completo de criação.
 - Procedures, triggers, índices, auditoria e a conta de acesso usada pela aplicação.
 - Nova migração com:
   - banco de questões, versionamento e sorteio por sessão;
   - ajuste das procedures de início e correção das avaliações;
   - tokens de confirmação de e-mail e de recuperação de senha;
   - tabelas do fórum;
   - desfazer conclusão, se for aprovado.

 Análise de dados e machine learning
 - Coleta e agregação de progresso, notas, tentativas e frequência.
 - Técnica básica de machine learning ou análise estatística, por exemplo previsão de risco de
   abandono ou de reprovação.
 - Indicadores e relatórios na área de gestão, para apoiar decisões.

 Infraestrutura e ferramentas
 - Dockerfile e Docker Compose.
 - Pipeline de CI no GitHub Actions (build, testes, typecheck e exportação do Mobile).
 - Health check, logs com traceId e configuração por variáveis de ambiente.
 - Configuração preparada para nuvem: containers, escalabilidade e segredos.
 - Testes:
   - integração da API e do SQL;
   - navegador com Playwright;
   - fila de sincronização;
   - typecheck do Mobile.
 - Scripts de desenvolvimento local (banco PostgreSQL local, inicialização e verificação do
   repositório).

### Fora do escopo (explicitamente)
- Implantação real em nuvem ou CD automatizado em conta externa.
 - Várias instituições no mesmo sistema (multitenancy), cobrança e assinatura.
 - Usar banco NoSQL na prática.
 - Migração para SQL Server.
 - Publicação nas lojas (Play Store e App Store).
 - Telemetria de uso em produção.
 - Notificações push ou por e-mail para prazos e avisos.
 - Upload e streaming de vídeo, ou armazenamento de anexos.
 - Login institucional (SSO, Google ou Microsoft).
 - Gamificação além das medalhas atuais.
 - Dependentes, turmas e cancelamento de matrícula.
 - Reescrever o sistema em outra stack.

> **Importante para o agente:** Qualquer feature fora do escopo acima deve ser rejeitada ou registrada como sugestao de v2, nunca implementada sem aprovacao.

---

## Wireframes (Baixa Fidelidade)

> Gerados automaticamente a partir de jornadas e features. Use como ponto de partida — nao e design final.

### Login

```
┌─────────────────────────────┐
│         [Logo]              │
│                             │
│  ┌───────────────────────┐  │
│  │ Email                 │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ Password        [👁]  │  │
│  └───────────────────────┘  │
│                             │
│  [====== Login ======]      │
│                             │
│  Forgot password?           │
│  Don't have an account?     │
└─────────────────────────────┘
```

### Signup

```
┌─────────────────────────────┐
│       Create Account        │
│                             │
│  ┌───────────────────────┐  │
│  │ Full Name             │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ Email                 │  │
│  └───────────────────────┘  │
│  ┌───────────────────────┐  │
│  │ Password              │  │
│  └───────────────────────┘  │
│                             │
│  [===== Sign Up =====]      │
│                             │
│  Already have an account?   │
└─────────────────────────────┘
```

### Dashboard

```
┌──────┬──────────────────────┐
│ Nav  │  Dashboard           │
│      │                      │
│ [☰]  │ ┌────┐ ┌────┐ ┌────┐│
│      │ │KPI1│ │KPI2│ │KPI3││
│ Home │ └────┘ └────┘ └────┘│
│ List │                      │
│ Add  │ ┌──────────────────┐ │
│ ...  │ │                  │ │
│      │ │   Chart / Graph  │ │
│      │ │                  │ │
│ ──── │ └──────────────────┘ │
│ Set. │                      │
│      │ Recent Activity      │
│      │ ─────────────────    │
│      │ • Item 1    [→]      │
│      │ • Item 2    [→]      │
└──────┴──────────────────────┘
```

### List

```
┌──────┬──────────────────────┐
│ Nav  │ Items          [+New]│
│      │                      │
│      │ [Search...] [Filter] │
│      │                      │
│      │ ┌──┬────────┬──┬──┐  │
│      │ │☐ │ Name   │St│  │  │
│      │ ├──┼────────┼──┼──┤  │
│      │ │☐ │ Item 1 │✓ │→ │  │
│      │ │☐ │ Item 2 │◌ │→ │  │
│      │ │☐ │ Item 3 │✓ │→ │  │
│      │ │☐ │ Item 4 │◌ │→ │  │
│      │ └──┴────────┴──┴──┘  │
│      │                      │
│      │ ← 1 2 3 ... 10 →    │
└──────┴──────────────────────┘
```

---

## Personas

BRUNO (EU)
- Role: Desenvolvedor / Scrum Master
- Objetivo: Coordenador de desenvolvimento do projeto, gerencia as equipes para maior eficiência no desenvolvimento e distribuição de funções.
- Uso: Intenso
- Nivel tecnico: avancado

WESLEY
- Role: Desenvolvedor / Programador
- Objetivo: Responsável pela parte de banco de dados. Ele explicará essa parte à banca no dia da apresentação do projeto.
- Uso: Intenso
- Nivel tecnico: avancado

ERICK
- Role: Product Owner (PO)
- Objetivo: Dono do projeto, ele é responsável por vender a ideia de nosso sistema e apresentar o que é o produto à banca.
- Uso: Médio
- Nivel tecnico: intermediario

IVAN
- Role: Desenvolvedor / Diagramador
- Objetivo: Faz os diagramas de uso, sequencia etc do sistema. É responsável por planejar como o sistema e suas funcionalidades devem agir.
- Uso: Médio
- Nivel tecnico: intermediario

EDUARDO
- Role: Desenvolvedor / Redator
- Objetivo: Responsável pela parte escrita do projeto. Faz relatórios sobre o funcionamento e estrutura do sistema e da equipe.
- Uso: Médio
- Nivel tecnico: intermediario

LUIGI
- Role: Desenvolvedor / Programador
- Objetivo: Membro da equipe de desenvolvimento, também explicará a estrutura do código no dia de apresentação e demonstrará o funcionamento do sistema.
- Uso: Média
- Nivel tecnico: intermediario

ALUNO
- Role: Usuário: Aluno / Estudante
- Objetivo: Ser capaz de acessar a plataforma, se cadastrar e estudar através dos conteúdos fornecidos pela instituição.
- Frustracoes: Ao enfrentar problemas no cadastro ou em qualquer ponto crucial do sistema, o aluno pode desistir de aprender e utilizar a plataforma.
- Uso: Diário
- Nivel tecnico: basico

ADMINISTRADOR
- Role: Usuário: Administrador
- Objetivo: Deve ser capaz de alterar e gerenciar todos os aspectos da plataforma, como usuários, matérias, conteúdo, avisos etc. deve ser capaz de fazer tudo aquilo que os outros níveis de acesso conseguem fazer.
- Uso: Intenso
- Nivel tecnico: avancado

COORDENADOR
- Role: Usuário: Coordenador
- Objetivo: Responsável por todos os aspectos da instituição, como tutores, matérias, conteúdos, notas e faltas, relatório de alunos, etc.
- Uso: Intenso
- Nivel tecnico: intermediario

PROFESSOR
- Role: Usuário: Professor / tutor
- Objetivo: Responsável por gerenciar o conteúdo entregue aos alunos, como atividades, avaliações, matérias. também deve poder gerenciar notas e faltas, relatório de alunos etc.
- Uso: Intenso
- Nivel tecnico: intermediario

### Matriz de Permissoes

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

## Compliance & Requisitos Regulatorios

### 🇧🇷 LGPD — Lei Geral de Proteção de Dados (Brasil)
Protecao de dados pessoais no Brasil. Obrigatoria para qualquer app que coleta dados de usuarios brasileiros.

**Requisitos:**
- [ ] Consentimento explicito para coleta de dados
- [ ] Politica de privacidade acessivel
- [ ] Direito de exclusao de dados (DSAR)
- [ ] Notificacao de incidentes em 72h
- [ ] Nomeacao de DPO (encarregado)
- [ ] Minimizacao de dados — coletar apenas o necessario
- [ ] Base legal documentada para cada tratamento


---

## Evidencias de Usuario e Pesquisa

O sistema ainda não foi publicamente testado por usuários, mas ao realizar testes durante o desenvolvimento, foi possível notar:

 - Cores das disciplinas: a função courseStyle usa o último caractere do identificador (UUID, 16
   valores possíveis). 12 dos 16 valores levam ao estilo "cc", ou seja, 75% das disciplinas
   criadas ficam com a mesma cor e ícone. Cada um dos outros quatro estilos aparece em 6,25% dos casos.
 - Navegação escondida: 6 destinos (Calendário, Avisos, Certificados, Privacidade, Quem somos e  Ajuda) só existem no menu lateral (app.js linha 127). Para um aluno, isso representa 6 de 10
   destinos do menu (60%).
 - Cobertura do Mobile: o app tem 6 telas (home, courses, profile, sync, course, assessment). A
   Web tem 24 rotas, das quais 17 servem ao aluno. O Mobile cobre cerca de 35% das telas do aluno e não tem calendário, avisos, certificados nem desempenho.
 - Conteúdo das aulas: 100% das aulas são exibidas como texto puro (escape(l.content)), com 0
   suporte a vídeo, imagem, link ou anexo.
 - Recuperação de senha: 0% implementada, só um link informativo. Toda senha esquecida precisa de intervenção do administrador.
 - Política de senha: no mínimo 12 caracteres e 4 tipos obrigatórios (maiúscula, minúscula, número e símbolo). 
- Login: são 2 seletores extras (Tipo de acesso e Cargo). Um erro custa um ciclo completo (login,
   logout automático, mensagem de erro e nova tentativa).
 - Sessão: o access token dura 10 minutos. Em navegadores sem Web Locks, abrir várias abas pode exigir novo login (limitação registrada em docs/01-arquitetura.md).
 - Avaliações: 0 edições de questão são possíveis depois da criação, e 100% dos alunos recebem as mesmas questões, na mesma ordem.
 - Conclusão de atividade: 0 formas de desfazer a marcação.

---

## Jobs-to-be-Done

Aluno (job principal)
 "Quando preciso aprender o conteúdo de uma disciplina e comprovar esse aprendizado, quero estudar
 e fazer as avaliações de onde estiver, principalmente pelo celular, para avançar no curso, ter
 minha nota registrada e conseguir o certificado sem perder tempo com a ferramenta."

 Aluno (jobs relacionados)
 - "Quando abro a plataforma, quero ver na hora o que falta fazer e o que vence em breve, para não
   perder prazos."
 - "Quando termino uma atividade, quero marcá-la como feita e passar para a próxima, para sentir
   progresso."
 - "Quando erro uma questão, quero entender o porquê, para aprender e melhorar na próxima vez."
 - "Quando esqueço a senha, quero recuperá-la sozinho em minutos, para não ficar travado esperando
   alguém."

 Professor
 "Quando preparo ou corrijo uma disciplina, quero publicar conteúdo rico e manter um banco de
 questões que eu possa editar, para avaliar os alunos de forma justa e corrigir erros sem refazer
 tudo."

 Coordenação e administração
 "Quando novas pessoas entram na instituição, quero que o acesso de cada uma seja definido
 automaticamente e com segurança, para não virar um gargalo manual e não abrir brechas de
 permissão."

 Gestão institucional
 "Quando avalio o andamento dos cursos, quero indicadores de progresso, desistência e desempenho,
 para agir antes que os alunos abandonem."

---

## Analise Competitiva

Nossos concorrentes são outros grupos de alunos da mesma instituição. eles estão desenvolvendo o projeto com base no mesmo conjunto de regras e manual, e a ideia de ser uma "plataforma se ensino e aprendizagem" se mantém as mesma, sendo o diferencial de cada grupo os requisitos escolhidos e o jeito que foram implementados.

### Posicionamento competitivo
> O agente deve usar esta analise para justificar decisoes de design e features. Quando em duvida sobre uma escolha de UX, referencie como concorrentes lidam com isso e por que nossa abordagem e diferente.

---

## Mapa de Stakeholders

Além dos usuários comuns do sistema e membros da instituição, o sistema deve atender todas as expectativas do manual para ser apresentado aos professores da banca, que farão a avaliação completa do projeto.

---

## Funcionalidades (MoSCoW)

### Must have (MVP)
- Login e autenticacao
- Permissoes por papel
- Dashboards e metricas
- Dark mode

### Should have
- Notificacoes in-app
- Upload de arquivos
- Busca e filtros

### Could have
- Notificacoes por e-mail

### Criterios de aceite por feature

Cada feature Must-have so esta PRONTA quando todos os checkboxes estiverem marcados:

#### Login e autenticacao
- [ ] Testes unitarios passando
- [ ] Teste de integracao para caminho feliz
- [ ] Estados de erro tratados (loading, vazio, erro)
- [ ] Responsivo em mobile e desktop
- [ ] Acessivel (teclado + leitor de tela)

#### Permissoes por papel
- [ ] Testes unitarios passando
- [ ] Teste de integracao para caminho feliz
- [ ] Estados de erro tratados (loading, vazio, erro)
- [ ] Responsivo em mobile e desktop
- [ ] Acessivel (teclado + leitor de tela)

#### Dashboards e metricas
- [ ] Testes unitarios passando
- [ ] Teste de integracao para caminho feliz
- [ ] Estados de erro tratados (loading, vazio, erro)
- [ ] Responsivo em mobile e desktop
- [ ] Acessivel (teclado + leitor de tela)

#### Dark mode
- [ ] Testes unitarios passando
- [ ] Teste de integracao para caminho feliz
- [ ] Estados de erro tratados (loading, vazio, erro)
- [ ] Responsivo em mobile e desktop
- [ ] Acessivel (teclado + leitor de tela)

### Ordem de implementacao

Implementar features Must-have na ordem listada acima. Se uma feature depende de outra (ex: "perfil de usuario" depende de "auth"), implementar a dependencia primeiro. O agente deve propor a ordem e obter aprovacao do humano antes de comecar.

---

## Historias de Usuario

Geradas a partir das features Must-have e personas definidas:

- Como **BRUNO (EU)**, eu quero **login e autenticacao** para que eu possa atingir meu objetivo de forma eficiente.
- Como **Role**, eu quero **permissoes por papel** para que eu possa atingir meu objetivo de forma eficiente.
- Como **Objetivo**, eu quero **dashboards e metricas** para que eu possa atingir meu objetivo de forma eficiente.
- Como **BRUNO (EU)**, eu quero **dark mode** para que eu possa atingir meu objetivo de forma eficiente.

---

## Jornadas Criticas

1. Como aluno, quero concluir uma atividade e fazer a avaliação da disciplina.
   1. Entro com meu e-mail de aluno; o sistema reconhece meu perfil sozinho.
   2. Abro "Disciplinas" na barra do topo e me matriculo em uma disciplina.
   3. Clico na primeira atividade e ela abre em uma tela própria, com o conteúdo completo.
   4. Leio e clico em "Marcar como feita"; a próxima atividade é liberada.
   5. Depois de concluir as atividades exigidas, abro a avaliação.
   6. Respondo às questões sorteadas para mim dentro do tempo; as respostas são salvas enquanto
      faço a prova.
   7. Envio e vejo minha nota e meu progresso. Ao completar a disciplina com nota mínima 7 nas
      avaliações, recebo o certificado.
 2. Como professor, quero montar uma avaliação com banco de questões para a minha disciplina.
   1. Faço o cadastro com meu e-mail institucional, confirmo pelo link enviado e entro como
      professor.
   2. Abro "Gestão de conteúdo" e escolho uma disciplina vinculada a mim.
   3. Crio a avaliação, defino a duração e quantas questões cada aluno vai receber.
   4. Cadastro as questões no banco, cada uma com alternativas e uma correta.
   5. Se encontrar um erro, edito a questão; as tentativas antigas continuam corrigidas pela
      versão anterior.
   6. Depois, em "Alunos e notas", acompanho os resultados e lanço notas ou frequência com
      justificativa.
 3. Como coordenador, quero organizar os professores e comunicar os alunos.
   1. Entro e abro "Alunos e notas".
   2. Seleciono um professor e atribuo a ele as disciplinas que vai lecionar.
   3. Publico um aviso, por exemplo sobre o prazo de uma avaliação.
   4. Crio o evento correspondente no calendário.
   5. Abro "Relatórios" para ver o progresso médio e as notas por disciplina, e exporto em CSV se
      precisar.
 4. Como administrador, quero ajustar o acesso de um usuário.
   1. Entro e abro "Usuários".
   2. Localizo a pessoa na lista.
   3. Promovo a coordenador um professor que assumiu a coordenação, ou desativo a conta de quem
      saiu da instituição.
   4. Salvo; as sessões antigas dessa pessoa deixam de valer e o novo acesso vale no próximo
      login.

### Regras de validacao de jornadas
- Toda jornada DEVE ter um teste E2E correspondente
- Testar tanto o caminho feliz QUANTO o cenario principal de falha
- Se a jornada envolve pagamento, testar: sucesso, recusa, timeout, entrega de webhook

---

## Casos Extremos

Lista de casos-limite para documentar nos próximos testes, por área. Cada item traz a situação e
 o resultado esperado. Os itens marcados com (novo) dependem das funcionalidades que ainda vão ser
 implementadas.

 CADASTRO E LOGIN
 - Cadastro com e-mail fora dos domínios configurados: aceito como aluno, o menor privilégio
   (decisão de 08/11/2026, substitui a recusa prevista antes).
 - (novo) E-mail institucional ainda não confirmado tentando entrar: acesso bloqueado até a
   confirmação.
 - (novo) Link de confirmação ou de recuperação de senha expirado ou usado pela segunda vez:
   recusado.
 - (novo) Mesmo e-mail com maiúsculas diferentes ou espaços nas pontas: tratado como o mesmo
   usuário.
 - (novo) Professor promovido a coordenador pelo administrador entra de novo: o sistema mantém o perfil promovido em vez de recalcular pelo domínio.
 - Conta desativada com sessão aberta: a próxima requisição é recusada na hora.
 - Refresh token reutilizado: a família inteira de tokens é revogada.
 - Envio de "role" no corpo do cadastro: campo rejeitado, o perfil não muda.
 - Muitas tentativas de login seguidas: limitadas (rate limit), com resposta 429.

 ATIVIDADES
 - (novo) Abrir pelo link direto uma atividade ainda bloqueada: conteúdo não é exibido.
 - (novo) Abrir uma atividade arquivada ou inexistente: resposta 404 tratada na tela.
 - Marcar como feita uma atividade fora da ordem em disciplina sequencial: recusado.
 - Marcar a mesma atividade duas vezes (clique duplo ou duas abas): uma única conclusão.
 - Atividade concluída offline no app e sincronizada depois de um reinício da disciplina: operação
   do ciclo antigo recusada.
 - (novo) Desfazer "feita" depois de o certificado ser emitido: bloqueado.
 - (novo) Desfazer uma atividade quando as seguintes já foram concluídas: definir e testar a regra
   escolhida.
 - Atividade com data de liberação no futuro: aparece bloqueada com a data correta.

 AVALIAÇÕES E BANCO DE QUESTÕES
 - (novo) Avaliação configurada para sortear mais questões do que existem no banco: recusado ao
   salvar.
 - (novo) Banco com todas as questões arquivadas: a avaliação não pode ser iniciada.
 - (novo) Questão editada enquanto um aluno faz a prova: a sessão continua com a versão sorteada.
 - (novo) Nota de tentativas antigas depois de uma questão ser editada: não muda.
 - (novo) Aluno tentando responder uma questão que não foi sorteada para ele: recusado.
 - Tempo esgotado com a tela fechada: só as respostas salvas no prazo são corrigidas; as em branco
   valem zero.
 - Envio repetido com o mesmo identificador de operação: devolve a mesma tentativa, sem duplicar.
 - Mesma questão respondida duas vezes no envio: recusado.
 - Relógio do celular ou do computador adiantado ou atrasado: o prazo segue o horário do servidor.
 - Questão com 0, 2 ou mais alternativas corretas: recusada ao salvar.

 PERMISSÕES
 - Professor tentando editar disciplina ou atividade sem vínculo: recusado.
 - Professor tentando ver alunos de outras disciplinas: não aparecem.
 - Coordenador tentando mudar o perfil de usuários: recusado (exclusivo do administrador).
 - Administrador rebaixando o próprio perfil ou desativando a própria conta: definir a regra para
   não deixar o sistema sem nenhum administrador.
 - Membro da equipe tentando se matricular ou fazer uma avaliação: recusado.
 - Visitante sem login acessando uma rota interna: redirecionado para o login.

 INTERFACE
 - (novo) Tela estreita (celular no navegador): a navegação do topo vira menu sem esconder itens
   essenciais.
 - Disciplina fora da primeira página do catálogo: o título aparece corretamente (hoje cai no
   texto genérico "Atividades da disciplina").
 - Nome de usuário ou conteúdo com HTML ou scripts: exibido como texto, sem ser executado.
 - Navegação só pelo teclado e com leitor de tela nas telas novas: foco visível e rótulos
   corretos.
 - (novo) Botão voltar do Android no app: volta para a tela anterior em vez de fechar o app.

 MOBILE E SINCRONIZAÇÃO
 - Sair da conta com conclusões ainda não sincronizadas: aviso e saída bloqueada.
 - Dois usuários no mesmo aparelho: os dados e a fila de um não aparecem para o outro.
 - Conexão caindo no meio da sincronização: os itens confirmados saem da fila e os outros
   continuam nela.
 - Avaliação aberta sem conexão: mensagem clara de que a prova exige internet.

 DADOS
 - CPF repetido ou inválido no cadastro ou na edição: recusado.
 - Lançamento de nota fora de 0 a 10 ou sem justificativa: recusado.

> **Para o agente:** Cada caso extremo deve ter um teste correspondente. Se um caso nao pode ser testado automaticamente, documente o procedimento de teste manual.

---

## Referencias de Design

- interface clean e eficiente da Udemy (https://www.udemy.com/)
- o protótipo interativo do projeto (https://www.figma.com/design/q4heyTZIe15U7oceOqolss/PIM-III---Prot%C3%B3tipo-Interativo--EducaTech-?node-id=0-1&t=GuxKsTVRlH3wbkkO-1)
- modernização e sensação de tecnologia da Alura (https://www.alura.com.br/)
- sugestões de boas práticas da Laws of UX (https://lawsofux.com/?utm_source=designeer.xyz)

---

## Requisitos de Acessibilidade

Meta de conformidade com o WCAG 2.2, nível AA, na Web e no Mobile.  - Contraste mínimo de 4,5:1 no texto, incluindo o novo tema escuro ou    tecnológico.  - Navegação completa pelo teclado, com foco visível e link "Pular para o    conteúdo" (já existe).  - Rótulos e papéis acessíveis para leitores de tela (NVDA, TalkBack e    VoiceOver), mensagens de erro anunciadas e diálogos acessíveis (já existe).  - Ícones sempre acompanhados de texto ou rótulo acessível, sem depender só de    cor ou de emoji.  - Áreas de toque de pelo menos 44x44 pontos no Mobile.  - Respeitar o tamanho de fonte do sistema e a preferência por movimento    reduzido.  - Recurso de LIBRAS (requisito do PIM III): integração com o VLibras na Web ou    vídeos em LIBRAS nos conteúdos principais.  - Idioma: português do Brasil (pt-BR) como único idioma desta versão.  - Os textos da interface ficam centralizados em arquivos de tradução, para    permitir outros idiomas no futuro sem mudar o código.  - Datas, horários e números formatados com o padrão do navegador ou do    aparelho (hoje fixo em pt-BR).  - Horários guardados em UTC no servidor e exibidos no fuso do usuário (já existe).

### Checklist minimo
- [ ] Todas as imagens tem alt text significativo
- [ ] Contraste de cores atende WCAG AA (4.5:1 para texto)
- [ ] Todos os formularios tem labels associados
- [ ] Navegacao por teclado funciona para todos os elementos interativos
- [ ] Leitor de tela anuncia mudancas de conteudo dinamico
- [ ] Indicadores de foco sao visiveis e claros

---

## Dependencias Externas

Ambiente e runtime
 - SDK .NET 8, com a versão fixada em backend/global.json.
 - Node.js 24, para os scripts de desenvolvimento e os testes.
 - PostgreSQL 16 ou superior. No desenvolvimento local, o pacote
   embedded-postgres sobe o banco sozinho, sem Docker. Atenção: a versão usada
   é 18.4.0-beta.17, uma versão beta.
 - Docker e Docker Compose, opcionais, para executar em container.
 - Microsoft Edge (Windows) ou Chromium do Playwright (Linux/CI) para os testes
   de navegador.

 Backend (NuGet)
 - Microsoft.AspNetCore.Authentication.JwtBearer 8.0.30: autenticação JWT.
 - System.IdentityModel.Tokens.Jwt 8.14.0: emissão dos tokens.
 - Npgsql 8.0.9: acesso ao PostgreSQL.
 - Swashbuckle.AspNetCore 6.9.0: documentação OpenAPI, ativa só em
   desenvolvimento.
 - (novo) Biblioteca de e-mail (MailKit ou o SDK do provedor escolhido).
 - (novo) Sanitizador de Markdown e HTML (por exemplo, Markdig com
   HtmlSanitizer).
 - (novo, opcional) ML.NET, se os indicadores de risco usarem machine learning.

 Mobile (npm)
 - Expo 58, React 19.3 e React Native 0.88.
 - expo-secure-store, expo-crypto, AsyncStorage e
   react-native-safe-area-context.
 - TypeScript 6.
 - (novo) Biblioteca de navegação (expo-router ou React Navigation).
 - (novo) Ícones vetoriais (@expo/vector-icons) e fontes (expo-font).

 Ferramentas de desenvolvimento (npm)
 - @playwright/test, pg, embedded-postgres e prettier.

 Serviços de terceiros
 - GitHub e GitHub Actions: código e CI.
 - (novo) Provedor de e-mail: conta e domínio de envio.
 - (novo) VLibras: serviço público e gratuito, carregado de servidor externo.
 - (novo) YouTube ou Vimeo, apenas para conteúdo incorporado.
 - (no plano) Provedor de nuvem, sem implantação real nesta versão.

 Riscos principais
 - O beta do embedded-postgres pode quebrar o ambiente local. O ideal é fixar
   uma versão estável.
 - Se o provedor de e-mail cair, ninguém consegue confirmar cadastro nem
   recuperar a senha. É preciso uma fila de reenvio e mensagens claras ao
   usuário.
 - O VLibras e os vídeos dependem de servidores externos. Sem acesso a eles, o
   resto do sistema precisa continuar funcionando normalmente.
 - Atualizações de versão do Expo e do React Native costumam exigir migração;
   as versões precisam continuar fixadas no package.json.

### Regras de gerenciamento de dependencias
- Toda dependencia externa deve ter uma estrategia de fallback ou degradacao
- Documentar SLAs esperados e o que acontece quando a dependencia fica fora
- Fixar versoes e auditar mensalmente para atualizacoes de seguranca

---

## Premissas e Riscos

### Premissas
- O sistema roda só no laptop, sem internet, na apresentação.
 - O protótipo de referência é o .local/pim3-prototype.html, e você vai
   fornecer os designs novos.
 - Uma instituição, poucos usuários ao mesmo tempo, dados de demonstração.
 - O PIM IV prevalece; os requisitos do PIM III continuam valendo em tudo o que
   não conflita com ele.
 - A stack atual fica: .NET 8, PostgreSQL, Web sem framework e Expo.

### Riscos
- O PostgreSQL embutido em versão beta falhar no laptop.
 - O celular não alcançar o laptop na rede do local da apresentação.
 - O Expo Go não ser compatível com o Expo 58.
 - O redesign quebrar os testes de navegador ou piorar o contraste.
 - A mudança na correção das avaliações alterar notas ou travar sessões
   abertas.
 - Sem envio real de e-mail, o fluxo de confirmação de cadastro não funcionar
   offline.
 - Tipos da API desatualizados no app ou na Web depois de mudar um DTO.

### Matriz de Riscos

| Severidade | Risco | Mitigacao |
|---|---|---|
| 🟡 Medio | O PostgreSQL embutido em versão beta falhar no laptop. | A definir |
| 🟡 Medio | - O celular não alcançar o laptop na rede do local da apresentação. | A definir |
| 🟡 Medio | - O Expo Go não ser compatível com o Expo 58. | A definir |
| 🟡 Medio | - O redesign quebrar os testes de navegador ou piorar o contraste. | A definir |
| 🟡 Medio | - A mudança na correção das avaliações alterar notas ou travar sessões | A definir |
| 🟡 Medio | abertas. | A definir |
| 🟡 Medio | - Sem envio real de e-mail, o fluxo de confirmação de cadastro não funcionar | A definir |
| 🟡 Medio | offline. | A definir |
| 🟡 Medio | - Tipos da API desatualizados no app ou na Web depois de mudar um DTO. | A definir |

### Plano de resposta a riscos
- **Riscos CRITICOS:** devem ter mitigacao implementada ANTES de comecar o desenvolvimento
- **Riscos ALTOS:** devem ter mitigacao planejada durante o planning da sprint
- **Riscos MEDIOS:** monitorar, agir se a probabilidade aumentar
- Se um risco se materializar, atualizar o PRD imediatamente com a nova restricao

---

## Log de Decisoes

Decisoes arquiteturais e de produto ja tomadas:

- Redesign sobre a base atual, sem trocar de framework.
 - Navegação dentro da barra do topo, com a logo em uma das laterais.
 - Tela própria para cada atividade.
 - Banco de questões com versionamento e sorteio por sessão feito no servidor.
 - Perfil definido pelo domínio do e-mail, com confirmação, e promoção a
   coordenador ou administrador continuando manual.
 - Eventos com outbox no PostgreSQL, sem RabbitMQ ou Kafka.
 - E-mail de teste local (smtp4dev ou Mailpit) na apresentação.
 - Nuvem fica só no plano; implantação local no laptop.
 - Testes escritos primeiro nas regras críticas.

> **Para o agente:** NAO revise estas decisoes a menos que seja explicitamente solicitado. Elas foram tomadas com contexto que voce pode nao ter.

---

## Perguntas em Aberto

Estas perguntas devem ser respondidas antes ou durante a fase de desenvolvimento correspondente:

- Quais são os domínios de e-mail de aluno e os institucionais? (Respondida em 08/11/2026:
   aluno.educatech.edu.br para aluno e educatech.edu.br para professor, editáveis pelo administrador.)
 - E-mail institucional começa como professor ou como pendente até a aprovação
   do administrador? (Respondida: pendente até a aprovação no M1; no M2, professor sem
   disciplinas depois de confirmar o e-mail.)
 - O que acontece com quem se cadastra com e-mail fora dos domínios aceitos? (Respondida:
   entra como aluno.)
 - Marcar como feita pode ser desfeito? E se o certificado já tiver sido
   emitido? (Respondida: pode, enquanto não houver certificado no ciclo; em disciplina
   sequencial, só a última atividade concluída. Política de senha: mínimo de 15 caracteres
   e bloqueio de senhas comuns.)
 - Quantas questões são sorteadas por avaliação? Embaralhar alternativas?
   Haverá categorias ou dificuldade? (Respondida em 08/11/2026: o professor define N por
   avaliação, vazio = todas, e se embaralha as alternativas; sem categorias nem dificuldade.)
 - O aluno vê a resposta correta e a explicação depois de enviar a avaliação? (Respondida: sim,
   só depois do envio e só para as questões sorteadas daquela tentativa.)
 - O fórum precisa de moderação? Quem pode apagar mensagens?
 - Qual a técnica dos indicadores de risco: regra estatística simples ou
   ML.NET?
 - LIBRAS pelo VLibras (exige internet) ou por vídeos guardados no próprio
   sistema (funciona offline)?
 - Quais dados de demonstração vão ser usados na apresentação?
 - O app vai ser mostrado no celular ou no emulador?

> **Para o agente:** Se voce encontrar uma tarefa afetada por uma pergunta em aberto, PARE e pergunte ao humano antes de prosseguir. Nao faca suposicoes.

---

## Casos de Teste (gerados a partir dos criterios de aceite)

Auto-gerados — revise e adapte antes da implementacao:

| ID | Criterio | Cenario de teste | Validacao |
|----|----------|----------------|-----------|
| TC-001 | Comportamento implementado conforme o pedido, na Web e no app quando a | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao comportamento implementado conforme o pedido, na web e no app quando a | Verificar comportamento implementado conforme o pedido, na web e no app quando a |
| TC-002 | funcionalidade é do aluno. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao funcionalidade é do aluno. | Verificar funcionalidade é do aluno. |
| TC-003 | - Permissões verificadas no servidor. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - permissões verificadas no servidor. | Verificar - permissões verificadas no servidor. |
| TC-004 | - Testes da regra escritos e passando: dotnet build, npm --prefix tooling | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - testes da regra escritos e passando: dotnet build, npm --prefix tooling | Verificar - testes da regra escritos e passando: dotnet build, npm --prefix tooling |
| TC-005 | test, test:web e typecheck do app sem erros. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao test, test:web e typecheck do app sem erros. | Verificar test, test:web e typecheck do app sem erros. |
| TC-006 | - Mudanças de banco em migração nova, aplicada sem perder dados existentes. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - mudanças de banco em migração nova, aplicada sem perder dados existentes. | Verificar - mudanças de banco em migração nova, aplicada sem perder dados existentes. |
| TC-007 | - Funcionalidades do PIM III continuam funcionando. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - funcionalidades do pim iii continuam funcionando. | Verificar - funcionalidades do pim iii continuam funcionando. |
| TC-008 | - Acessibilidade conferida: teclado, foco, rótulos e contraste. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - acessibilidade conferida: teclado, foco, rótulos e contraste. | Verificar - acessibilidade conferida: teclado, foco, rótulos e contraste. |
| TC-009 | - Contrato da API atualizado na Web e no app. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - contrato da api atualizado na web e no app. | Verificar - contrato da api atualizado na web e no app. |
| TC-010 | - Sistema rodando localmente sem internet. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - sistema rodando localmente sem internet. | Verificar - sistema rodando localmente sem internet. |
| TC-011 | - Documentação técnica em docs/ atualizada. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - documentação técnica em docs/ atualizada. | Verificar - documentação técnica em docs/ atualizada. |
| TC-012 | - Nenhum segredo versionado. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - nenhum segredo versionado. | Verificar - nenhum segredo versionado. |
| TC-013 | - Limitações e pendências registradas. | Dado que o sistema esta pronto, quando o usuario realiza a acao, entao - limitações e pendências registradas. | Verificar - limitações e pendências registradas. |

> **Para o agente:** Crie pelo menos um teste automatizado por linha. Use o ID como prefixo da descricao do teste.

---

## Eventos de Analytics (sugeridos)

Rastrear estes eventos para medir sucesso do produto:

| Evento | Quando | Propriedades |
|-------|---------|-------------|
| `login_e_autenticacao_completed` | Usuario completa "Login e autenticacao" | userId, timestamp, duration |
| `permissoes_por_papel_completed` | Usuario completa "Permissoes por papel" | userId, timestamp, duration |
| `dashboards_e_metricas_completed` | Usuario completa "Dashboards e metricas" | userId, timestamp, duration |
| `dark_mode_completed` | Usuario completa "Dark mode" | userId, timestamp, duration |
| `signup_completed` | Usuario cria conta | userId, method, source |
| `error_occurred` | Erro nao tratado em producao | errorCode, path, userId |
| `page_viewed` | Usuario visualiza pagina | path, referrer, userId |

> **Para o agente:** Implementar eventos de analytics DEPOIS que a feature funcionar. Nunca deixe analytics bloquear ou quebrar o fluxo core. Use padrao fire-and-forget.

### Schema do Tracking Plan

Schema tipado de eventos para implementacao:

```typescript
interface BaseEvent {
  eventId: string       // UUID v4
  eventName: string
  timestamp: string     // ISO 8601
  userId?: string
  sessionId: string
  properties: Record<string, unknown>
}

// Login e autenticacao
interface LoginEAutenticacaoEvent extends BaseEvent {
  eventName: 'login_e_autenticacao_completed'
  properties: {
    duration_ms: number
    success: boolean
  }
}

// Permissoes por papel
interface PermissoesPorPapelEvent extends BaseEvent {
  eventName: 'permissoes_por_papel_completed'
  properties: {
    duration_ms: number
    success: boolean
  }
}

// Dashboards e metricas
interface DashboardsEMetricasEvent extends BaseEvent {
  eventName: 'dashboards_e_metricas_completed'
  properties: {
    duration_ms: number
    success: boolean
  }
}
```

---

## Plano de Lancamento

### Canais de Lancamento
- Apresentação: o laptop rodando o sistema localmente.
 - Web: navegador do laptop em http://localhost:5080.
 - App: celular conectado ao roteador do próprio celular ou emulador Android no
   laptop.
 - Repositório no GitHub: código final na branch main, com CI verde.
 - Entrega à UNIP: feita pelo líder do grupo, fora do escopo do agente.

### Checklist Pre-Lancamento
- CI verde na main e o laptop atualizado com essa versão.
 - npm.cmd --prefix tooling ci executado com internet, em casa.
 - Banco de demonstração restaurado e backup final gerado.
 - Suíte completa passando no laptop.
 - Login testado com cada perfil e fluxos da apresentação percorridos.
 - Teste com o Wi-Fi desligado.
 - App testado no celular ou emulador com o EXPO_PUBLIC_API_URL correto.
 - Servidor de e-mail de teste rodando, se a confirmação de cadastro for
   apresentada.
 - Somente as flags aprovadas no ensaio estão ligadas.
 - Atualizações do Windows pausadas e suspensão desligada.
 - Desktop preparado como reserva, com o mesmo procedimento.
 - Nenhum segredo ou dado pessoal real visível na tela.

---

## Changelog

### Notas de release
Adicionado
 - Perfil definido pelo domínio do e-mail no cadastro, com aprovação do
   administrador para contas institucionais.
 - Confirmação de e-mail e recuperação de senha, usando um servidor de e-mail
   de teste local.
 - Tela própria para cada atividade, com navegação para a anterior e a próxima.
 - Desfazer conclusão de atividade, enquanto o certificado não tiver sido
   emitido.
 - Banco de questões por avaliação, com versionamento, arquivamento e sorteio
   por sessão.
 - Tela de gestão do banco de questões para a equipe.
 - Resposta correta exibida depois do envio da avaliação.
 - Fórum por disciplina.
 - Indicadores de risco de abandono ou de reprovação no painel da equipe.
 - Recurso de LIBRAS.
 - App: navegação em pilha e telas de atividade, calendário, avisos,
   certificados e desempenho.
 - Migração 008 e novas rotas de atividade, questões, configuração de
   avaliação, e-mail, fórum e indicadores.

 Alterado
 - Novo visual na Web e no app, com tokens de design compartilhados e ícones
   vetoriais.
 - Navegação principal movida para dentro da barra do topo, com a logo à
   esquerda.
 - A correção da avaliação passa a contar só as questões sorteadas na sessão.
 - O aluno recebe apenas as questões sorteadas para ele.
 - A lista de atividades da disciplina passa a abrir a tela da atividade em vez
   de expandir o conteúdo.

 Removido
 - Seletores "Tipo de acesso" e "Cargo" da tela de login.
 - Faixa de navegação abaixo do cabeçalho.

### Breaking changes
API
 - POST /auth/register aceita e-mails de qualquer domínio (domínios desconhecidos entram
   como aluno) e deixa contas institucionais pendentes até a aprovação, respondendo 202.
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

## Glossario

| Termo | Definicao |
|------|-----------|
| **SAAI** | Sistema de Avaliação e Aprendizado Integrado, o produto da EducaTech |
| **- Disciplina (course)** | conjunto de unidades, atividades e avaliações, com |
| **- Unidade (module)** | grupo de atividades dentro de uma disciplina, com data de |
| **- Atividade (lesson)** | conteúdo de estudo; pode ser marcada como feita. |
| **- Disciplina sequencial** | só libera a próxima atividade depois de concluída a |
| **- Matrícula (enrollment)** | vínculo do aluno com a disciplina. |
| **- Ciclo de estudo (learning cycle)** | cada recomeço da disciplina abre um ciclo |
| **- Avaliação (assessment)** | prova com tempo, corrigida automaticamente no banco. |
| **- Banco de questões** | todas as questões de uma avaliação, de onde se sorteiam |
| **- Sessão de avaliação** | a prova em andamento, com prazo definido pelo servidor. |
| **- Rascunho (draft)** | resposta salva durante a prova. |
| **- Tentativa (attempt)** | prova enviada e corrigida. Não pode ser alterada. |
| **- Lançamento acadêmico** | nota de 0 a 10 e frequência registradas pela equipe, |
| **- Certificado** | emitido com 100% das atividades e nota mínima 7. Verificável |
| **- Medalhas** | Iniciante, Aprendiz (25%), Avançado (50%) e Concluído (100%). |
| **- Perfis** | Aluno, Professor, Coordenador e Administrador. Professor, |
| **- Vínculo** | professor atribuído a uma disciplina. |
| **- Arquivar** | esconder sem apagar, para preservar o histórico. |
| **- Operação (operationId)** | identificador único de uma ação, que evita duplicar |
| **- Fila offline** | conclusões feitas no app sem internet, enviadas depois. |
| **- Domínio institucional** | parte do e-mail depois do @ que identifica a equipe. |
| **API** | Application Programming Interface — como sistemas se comunicam |
| **JWT** | JSON Web Token — token de auth stateless, assinado e opcionalmente criptografado |
| **LGPD** | Lei Geral de Protecao de Dados — regulamentacao de privacidade brasileira |
| **ORM** | Object-Relational Mapping — abstracao de banco no codigo (Prisma, Drizzle) |
| **REST** | Representational State Transfer — arquitetura de API usando metodos HTTP |
| **SPA** | Single Page Application — renderizado no cliente, uma pagina HTML |

---

## Historico de Revisoes

| Versao | Data | Autor | Alteracoes |
|---------|------|-------|-----------|
| 1.0 | 08/11/2026 | Gerador de PRD | Versao inicial |