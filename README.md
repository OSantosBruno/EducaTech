# EducaTech SAAI

Sistema de Avaliação e Aprendizado Integrado desenvolvido como projeto acadêmico para o **PIM IV - Projeto Integrado Multidisciplinar** do curso de **Análise e Desenvolvimento de Sistemas - UNIP**, em continuação ao PIM III.

O EducaTech é uma plataforma de ensino da empresa fictícia EducaTech Solutions, com versão Web e aplicativo integrados à mesma API, reunindo disciplinas, avaliações, desempenho, comunicação e gestão acadêmica em um único ambiente.

---

## 1. Sobre o Projeto

O protótipo do PIM III foi evoluído para uma aplicação completa: API em .NET, banco PostgreSQL com procedures e triggers, interface Web responsiva e aplicativo Mobile. Alunos estudam por uma trilha de atividades, fazem avaliações com correção no servidor e acompanham notas, frequência e certificados; professores, coordenadores e administradores gerenciam conteúdo, turmas e indicadores.

O sistema foi pensado para unir aprendizado, desempenho, acessibilidade e privacidade (LGPD), funcionando localmente, sem depender de internet, durante a apresentação.

---

## 2. Objetivos da Plataforma

- Centralizar disciplinas e conteúdos educacionais em um único ambiente, na Web e no celular
- Aplicar avaliações online com sorteio de questões, tempo limite e correção comentada
- Acompanhar progresso, notas e frequência de cada aluno
- Apoiar a equipe com indicadores de risco de abandono ou reprovação
- Proteger os dados pessoais, com exportação e exclusão da conta pelo próprio usuário
- Entregar uma navegação simples, acessível e inclusiva

---

## 3. Recursos Principais

### Ambiente de Aprendizagem

- Catálogo de disciplinas com capa (cor e ícone) por área
- Trilha de atividades: cada atividade concluída libera a próxima
- Modo foco na atividade, com progresso da disciplina e "Concluir e ir para a próxima"
- Materiais PDF por atividade, com download autorizado na Web e no aplicativo
- Busca rápida (Ctrl+K) por disciplinas, atividades e tópicos do fórum

### Sistema de Avaliações

- Questões sorteadas por aluno e alternativas embaralhadas
- Mapa de questões, navegação entre elas e cronômetro
- Nota calculada no banco, com 3 tentativas por padrão (o professor ajusta de 1 a 20); vale a maior nota
- Correção comentada depois do envio e banco de questões com versões

### Dashboard do Usuário

- Início com "Continue de onde parou" e progresso por disciplina
- Relatório de desempenho com notas, frequência e histórico de avaliações
- Calendário, avisos e certificados com identificador verificável
- Painel da equipe com indicadores, conclusões por semana e alunos em risco

### Engajamento

- Barras de progresso e trilha visual das unidades
- Níveis de evolução (iniciante a avançado)
- Certificados de conclusão
- Notificações de avisos, respostas no fórum, notas, certificados e eventos

### Comunidade e Gestão

- Fórum por disciplina, com edição pelo autor e moderação pela equipe
- Gestão de disciplinas, unidades, atividades e avaliações
- Lançamento de notas e frequência, atribuição de professores e gestão de usuários
- Relatórios exportáveis em CSV

---

## 4. Tecnologias Utilizadas

### Front-end

- HTML
- CSS (tokens de design, tema claro e escuro)
- JavaScript (módulos, sem framework), servido pela própria API

### Mobile

- React Native 0.88 com Expo 58
- TypeScript
- React Navigation

### Back-end

- C# com .NET 8 (ASP.NET Core)
- Arquitetura em camadas: Domain, Application, Infrastructure e API
- JWT com refresh token, OpenAPI/Swagger

### Banco de Dados

- PostgreSQL 16+
- Procedures e triggers nas regras críticas, auditoria e histórico protegido
- Migrações incrementais (001 a 025)

### Design e Prototipação

- Figma (protótipo interativo do PIM III)
- Ícones Lucide e fontes Sora e DM Sans, salvos no projeto

### Testes e DevOps

- Testes de API com PostgreSQL real e testes de navegador com Playwright
- Docker e Docker Compose
- GitHub Actions (integração contínua)

---

## 5. Experiência do Usuário

A interface do EducaTech segue o novo visual "trilha de circuito", com foco em clareza, acessibilidade e consistência entre Web e aplicativo.

- Navegação intuitiva, com os mesmos fluxos do sistema anterior
- Layout limpo e hierarquia visual consistente
- Tema claro, escuro ou igual ao do sistema
- Painel de acessibilidade: tamanho do texto, alto contraste e redução de animações
- Navegação por teclado, foco visível e rótulos para leitores de tela
- Carregamento em esqueleto e responsividade para diferentes dispositivos

---

## 6. Status do Projeto

Funcional, em fase de validação e preparação da entrega acadêmica.

Etapas concluídas até o momento:

1. Planejamento (PRD, especificação técnica e plano de implementação)
2. Base técnica: camadas, banco de dados, autenticação e perfis
3. Acesso, cadastro com confirmação de e-mail (exigida do aluno só para emitir certificado) e fluxo de estudo
4. Banco de questões, tentativas e correção comentada
5. Auditoria de segurança e recursos da LGPD (exportação e exclusão da conta)
6. Fórum, indicadores de risco, novo visual e recursos de modernização na Web e no aplicativo
7. Turmas, diário eletrônico e materiais PDF com escopo de acesso e histórico
8. Paridade do aplicativo: edição cadastral, reinício e envio automático no prazo
9. Cancelamento/rematrícula preservando histórico e cadastro privado de dependentes na Web/app
10. Markdown textual sanitizado opt-in em atividades e fórum, com texto/formato preservados e exibição Web/nativa
11. Banco de questões do Enade e dos cadernos CQA/UNIP: 174 questões em três avaliações novas por disciplina, sem repetição, com figuras descritas e a disciplina de TI renomeada para Infraestrutura e Segurança da Informação

Pendências registradas: imagens/vídeos incorporados no conteúdo (adiados explicitamente até revisão das matérias), recurso de LIBRAS (formato a decidir pelo responsável, fora das etapas atuais), testes do aplicativo em aparelho, execução de Docker e CI em ambiente com Docker e o relatório acadêmico.

---

## 7. Estrutura do Projeto

```
EducaTech/
├── backend/          # API .NET: Domain, Application, Infrastructure e Api
├── database/         # Migrações SQL (001 a 025) e script completo
├── frontend/         # Web servido pela API
├── mobile/           # Aplicativo React Native / Expo
├── infra/            # Dockerfile, Compose e inicialização do PostgreSQL
├── tooling/          # Scripts de execução (scripts/) e testes de API, unidade e navegador (tests/)
├── docs/             # Guias técnicos numerados (01 a 09) e rastreabilidade ao manual
│   └── planejamento/ # PRD, especificação técnica, ADRs e plano de implementação
├── .github/workflows # Integração contínua
└── README.md
```

Instruções de execução, configuração, API e validação estão em [`docs/03-execucao-e-api.md`](docs/03-execucao-e-api.md); arquitetura, banco de dados, mobile, infraestrutura e decisões estão nos demais guias de [`docs`](docs).
