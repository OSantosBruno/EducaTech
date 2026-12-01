-- Banco de questões (PIM IV): 175 questões objetivas dos cadernos CQA/UNIP e Enade, distribuídas sem
-- repetição em três novas avaliações por disciplina (plano aprovado). Evolução aditiva: questões,
-- alternativas, avaliações, tentativas e notas existentes não são alteradas. A disciplina de TI passa a
-- se chamar Infraestrutura e Segurança da Informação (mesmo id; certificados emitidos guardam o título antigo).
BEGIN;
SET LOCAL search_path = saai, public;

UPDATE courses SET title = 'Infraestrutura e Segurança da Informação'
WHERE id = '10000000-0000-0000-0000-000000000004' AND title = 'Tecnologia da Informação';
DO $$ BEGIN IF NOT EXISTS (SELECT 1 FROM saai.courses WHERE id = '10000000-0000-0000-0000-000000000004' AND title = 'Infraestrutura e Segurança da Informação') THEN RAISE EXCEPTION 'Disciplina 10000000-...-04 não encontrada para renomear.'; END IF; END $$;

INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000001', '10000000-0000-0000-0000-000000000001', 'Banco de questões — Parte 1');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000001', '40000000-0000-0000-0023-000000000001', 'O Rational Unified Process (RUP) é um processo de engenharia de software cujo objetivo é assegurar a produção de software de alta qualidade, satisfazendo as necessidades dos usuários no prazo e nos custos previstos. O RUP contém uma estrutura que pode ser adaptada e estendida, pois é formado por duas estruturas principais, denominadas dimensões, que representam os aspectos dinâmicos e estáticos do processo. O aspecto dinâmico é expresso em ciclos, fases, iterações e marcos. O estático, por sua vez, contém as disciplinas, os fluxos, os artefatos e os trabalhadores.

Com base na iteração do RUP, julgue as asserções e a relação proposta entre elas.

I. A cada iteração das fases do RUP, geram-se ou não artefatos de software

PORQUE

II. Os artefatos produzidos dependem da ênfase que é dada a cada disciplina.

Assinale a opção correta.', 1, 'A asserção I é falsa: a cada iteração do RUP geram-se vários artefatos, que não são opcionais, mas mandatórios — os artefatos são atualizados a cada iteração, como um software "em crescimento". A asserção II é verdadeira: cada artefato é escolhido em função da ênfase ou do peso de cada disciplina; projetos de curta duração não geram tantos artefatos quanto projetos de vários anos, e a quantidade pode variar conforme o ciclo de vida empregado (incremental, evolutivo, liberação incremental ou design principal). Portanto, a primeira asserção é falsa e a segunda é verdadeira (alternativa D).

Fonte: Questão 16 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000001', '50000000-0000-0000-0023-000000000001', 'As duas asserções são proposições verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000002', '50000000-0000-0000-0023-000000000001', 'As duas asserções são proposições verdadeiras, e a segunda não justifica a primeira.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000003', '50000000-0000-0000-0023-000000000001', 'A primeira asserção é uma proposição verdadeira, e a segunda, uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000004', '50000000-0000-0000-0023-000000000001', 'A primeira asserção é uma proposição falsa, e a segunda, uma proposição verdadeira.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000005', '50000000-0000-0000-0023-000000000001', 'As duas asserções são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000002', '40000000-0000-0000-0023-000000000001', 'Os alunos de uma disciplina deveriam escolher um sistema de média complexidade, contendo no mínimo 100 funcionalidades, para ser modelado em UML e codificado em uma linguagem orientada a objetos. Um dos grupos de alunos estabeleceu a seguinte estratégia para identificação e seleção do sistema.

I. Cada integrante do grupo deveria criar um nickname (apelido) em um software de chat.
II. O grupo deveria se reunir em um horário predeterminado.
III. Durante o chat, os seguintes procedimentos deveriam ser realizados:
- cada integrante deveria sugerir um ou mais sistemas e justificar sua escolha, e não poderia criticar as ideias dos outros;
- à medida que as ideias fossem digitadas, o líder deveria copiá-las para um editor de texto e controlar o tempo de sugestão;
- quando o limite de tempo fosse atingido, o líder disponibilizaria todas as sugestões para serem analisadas pelo grupo;
- as 5 melhores ideias seriam selecionadas e colocadas em votação para a escolha da melhor ideia, segundo critérios predefinidos.

Nessa situação, a estratégia utilizada pelo grupo de alunos é uma adaptação da técnica de levantamento e elicitação de requisitos denominada', 2, 'A estratégia é uma adaptação do brainstorming, técnica para gerar muitas ideias sobre um tópico em curto período, sem críticas ou justificativas durante a geração e com avaliação apenas ao final. As características que a identificam: uso de nicknames (os participantes podem ficar anônimos), proibição de críticas às ideias dos outros, registro das ideias para análise posterior, análise somente ao final da reunião e votação das 5 melhores ideias segundo critérios predefinidos. Não é JAD, pois a reunião é online, sem os recursos visuais e presenciais de uma reunião JAD; não é PIECES, que serve para resolver problemas operacionais; não é FAST, pois não há gap de entendimento a ser preenchido nesse momento inicial; e não é entrevista, pois não há perguntas e respostas.

Fonte: Questão 17 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000006', '50000000-0000-0000-0023-000000000002', 'joint application design.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000007', '50000000-0000-0000-0023-000000000002', 'PIECES (perfomance informação/dados economia controle eficiência e serviços).', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000008', '50000000-0000-0000-0023-000000000002', 'facilitaded application specification techniques.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000009', '50000000-0000-0000-0023-000000000002', 'entrevista.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000010', '50000000-0000-0000-0023-000000000002', 'brainstorming.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000003', '40000000-0000-0000-0023-000000000001', 'Durante as eleições o eleitor deve comparecer à sua seção e zona, munido de um documento válido. Ao chegar ao local, apresenta o documento ao mesário, que verifica se o eleitor está apto a votar. Caso afirmativo, o mesário informa ao sistema o número do título de eleitor. O sistema valida o título e habilita o voto eletrônico para o eleitor. O eleitor informa os números de seus candidatos, podendo anular ou confirmar seu voto. Ao final do dia, termina o processo eleitoral da seção, o mesário finaliza o sistema, que gera os dados em tela ou em papel do resultado da urna, listando os votos para cada candidato. A totalização das urnas ocorre em um processo distinto em que o resultado final da eleição é apresentado à população.

Partindo dessa descrição, assinale a opção correta que corresponde à modelagem conceitual, utilizando diagrama de caso de uso com UML.', 3, 'Ao informar o número do candidato, o eleitor pode anular ou confirmar o voto; como são ações opcionais que complementam o caso de uso, a associação <<extends>> é a adequada (alternativa D). As demais estão incorretas: Verificar o documento do eleitor não é caso de uso, pois nada acontece no sistema nessa ação; População não é ator, pois não interage com o sistema da seção (Mesário e Eleitor são atores); Informar Título e Validar Título são passos do caso de uso Habilitar o Voto Eletrônico, e não casos de uso separados; e <<implements>> refere-se a classes que implementam interfaces — casos de uso são realizados, não implementados.

Fonte: Questão 25 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000011', '50000000-0000-0000-0023-000000000003', 'Verificar o Documento do eleitor e Habilitar o Voto Eletrônico são casos de uso.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000012', '50000000-0000-0000-0023-000000000003', 'No processo eleitoral da seção, os atores são: Eleitor, Mesário e População.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000013', '50000000-0000-0000-0023-000000000003', 'O caso de uso Informar Título tem uma associação do tipo <<extends>> com o caso de uso Validar Título.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000014', '50000000-0000-0000-0023-000000000003', 'O caso de uso Informar Número Candidato tem uma associação do tipo <<extends>> com os casos de uso Anular Voto e Confirmar Voto.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000015', '50000000-0000-0000-0023-000000000003', 'Gerar Dados em Tela e Gerar Dados em Papel têm uma associação do tipo <<implements>> com o caso de uso Gerar Dados.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000004', '40000000-0000-0000-0023-000000000001', 'O plano de negócios, mais do que um documento de elaboração das ações de implementação de um novo empreendimento, serve como documento que estabelece o relacionamento entre empreendedores e investidores. O conhecimento de características dos atores envolvidos nessa relação interfere diretamente na elaboração do plano de negócios. Considerando os papéis do empreendedor, do investidor e de conceitos de fatores envolvidos na elaboração do plano de negócios, assinale a opção correta.', 4, 'A alternativa D está correta: pessoas, oportunidades, contexto e possibilidades de riscos e recompensas são fatores que devem ser considerados, pois o negócio precisa ser avaliado em várias dimensões para evitar erros graves que o inviabilizem. A está errada porque a criação do negócio visa o longo prazo e a permanência da empresa. B erra porque as projeções financeiras devem abranger vários períodos, ficam menos precisas quanto mais distante o prazo e não garantem sucesso. C erra porque o empreendedor assume riscos inerentes ao negócio, mas não os procura nem transfere todos para si. E erra porque não existe fórmula de sucesso preestabelecida; cada negócio deve ser analisado como um evento singular.

Fonte: Questão 31 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000016', '50000000-0000-0000-0023-000000000004', 'O verdadeiro empreendedor cria um negócio diante de uma oportunidade e procura, o mais breve possível, vendê-lo para um grupo de investidores.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000017', '50000000-0000-0000-0023-000000000004', 'Investidores inteligentes consideram, ao analisar onde investir, que projeções financeiras mês a mês para um período maior que um ano constituem um dos fatores que garantem o sucesso de um novo empreendimento.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000018', '50000000-0000-0000-0023-000000000004', 'O empreendedor é uma pessoa à procura de riscos, que diante de uma nova oportunidade de empreendimento transfere todos os riscos para si.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000019', '50000000-0000-0000-0023-000000000004', 'As pessoas, as oportunidades, o contexto e as possibilidades de riscos e recompensas são quatro fatores fundamentais, que devem ser considerados para o sucesso de um novo empreendimento.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000020', '50000000-0000-0000-0023-000000000004', 'Um plano de negócios deve ser criado seguindo uma fórmula de sucesso preestabelecida apresentada em livros da área de administração e implementada em aplicativos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000005', '40000000-0000-0000-0023-000000000001', 'Uma livraria usa um sistema informatizado para realizar vendas pela Internet. Optou-se por um sistema gerenciador de banco de dados, no qual aplicaram-se regras de corretude e integridade. Cada cliente se cadastra, faz login no sistema e escolhe títulos. Os livros são colocados em um carrinho de compras até que o cliente confirme ou descarte o pedido. As tabelas do sistema são: clientes, livros, carrinho, vendas. Dois clientes acessam o sítio no mesmo horário e escolhem alguns livros. O estado do sistema nesse instante é representado na tabela seguir.

A livraria possui um único exemplar do livro Estatística básica. O computador usado por Alice sofre uma pane de energia antes que ela confirme o pedido. No mesmo instante também ocorre uma pane de energia no computador da loja. Em seguida, o computador de Alice e o computador da loja voltam a ter energia e a funcionar. Ela volta ao sistema e retoma seu carrinho de compras intacto. Com relação a essa situação, julgue os itens seguintes.

I. A consistência de uma tabela do banco de dados foi violada temporariamente, para disponibilizar dois exemplares do livro Estatística básica.

II. Como o pedido de Alice continuou válido apesar da interrupção, o sistema gerenciador de banco de dados não emprega atomicidade.

III. Todas as transações devem ser fechadas depois do retorno da energia, para que os clientes possam recuperar seus carrinhos de compras. Assinale a opção correta.', 5, 'Nenhum item está certo: incluir livros no carrinho não confirma a venda nem abre necessariamente uma transação. A recuperação do carrinho não viola atomicidade.

Fonte: Questão 35 – Enade 2008.', '/assets/question-t03-q01.png', 'Tabela de livros por cliente: Benjamim tem Cálculo I, Estatística básica e Inglês intermediário; Alice tem Estatística básica e História geral.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000021', '50000000-0000-0000-0023-000000000005', 'Apenas um item está certo.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000022', '50000000-0000-0000-0023-000000000005', 'Apenas os itens I e II estão certos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000023', '50000000-0000-0000-0023-000000000005', 'Apenas os itens I e III estão certos.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000024', '50000000-0000-0000-0023-000000000005', 'Apenas os itens II e III estão certos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000025', '50000000-0000-0000-0023-000000000005', 'Nenhum item está certo.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000006', '40000000-0000-0000-0023-000000000001', 'Após realizar uma análise de mercado em busca de soluções para aprimorar o seu negócio, uma empresa adquiriu um sistema de ERP (enterprise resource planning) contendo um conjunto de módulos que integra todos os departamentos existentes. Após um ano de utilização, houve uma mudança na legislação e, para atender as novas exigências, foi necessária uma manutenção no sistema ERP. Considerando essa situação hipotética, é correto afirmar que a empresa irá realizar uma manutenção', 6, 'A adequação do ERP à mudança da legislação é manutenção adaptativa.

Fonte: Questão 36 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000026', '50000000-0000-0000-0023-000000000006', 'corretiva.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000027', '50000000-0000-0000-0023-000000000006', 'adaptativa.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000028', '50000000-0000-0000-0023-000000000006', 'aperfeiçoadora.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000029', '50000000-0000-0000-0023-000000000006', 'preventiva.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000030', '50000000-0000-0000-0023-000000000006', 'perfectiva.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000007', '40000000-0000-0000-0023-000000000001', 'Com relação à forma como o RUP trata a análise de requisitos, assinale a opção correta.', 7, 'No RUP, a maior concentração de trabalho de análise de requisitos ocorre na elaboração.

Fonte: Questão 23 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000031', '50000000-0000-0000-0023-000000000007', 'A análise de requisitos ocorre na fase de construção, quando são descritos todos os casos de uso, e em seguida modelados por meio de diagramas de casos de uso UML.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000032', '50000000-0000-0000-0023-000000000007', 'A análise de requisitos ocorre na fase de elaboração, em que são feitas entrevistas com usuários e definição do escopo do projeto.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000033', '50000000-0000-0000-0023-000000000007', 'A maior parte da análise de requisitos ocorre durante a fase de elaboração.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000034', '50000000-0000-0000-0023-000000000007', 'Por se tratar de um processo iterativo e evolutivo, a análise de requisitos ocorre na fase de construção juntamente com a programação, o que permite que os requisitos sejam revistos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000035', '50000000-0000-0000-0023-000000000007', 'A análise de requisitos deve acontecer antes da programação e testes do sistema, não podendo sofrer alterações a partir do momento que estejam definidos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000008', '40000000-0000-0000-0023-000000000001', 'Leia a figura a seguir.

A figura acima mostra um diagrama de', 8, 'O material identifica o fluxo de controle de ações sequenciais e paralelas como diagrama de atividades.

Fonte: Questão 24 – Enade 2008.', '/assets/question-t03-q09.png', 'Diagrama em colunas Banco de dados, Urna eletrônica e Eleitor. Do início (círculo preenchido): Solicita número do candidato, Informa número, Valida número (com o objeto Candidato), Solicita confirmação, Informa confirmação e Registra voto (com o objeto Voto). Uma barra divide o fluxo em paralelo: Armazena voto e Exibe tela de fim de votação; outra barra os une, seguida de Emite sinal sonoro e do círculo final.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000036', '50000000-0000-0000-0023-000000000008', 'comunicação, pois modela o comportamento do sistema e ilustra as interações entre atores e objetos.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000037', '50000000-0000-0000-0023-000000000008', 'estados, pois apresenta os possíveis estados do objeto Urna eletrônica, além dos eventos que dão início à transição de um estado para outro.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000038', '50000000-0000-0000-0023-000000000008', 'estados, pois, a partir de um estado inicial, descreve a sequência de possíveis estados que todos os objetos podem assumir.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000039', '50000000-0000-0000-0023-000000000008', 'atividades, pois as ações ilustram a forma como o ator Eleitor interage com os objetos em um caso de uso.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000040', '50000000-0000-0000-0023-000000000008', 'atividades, pois modela o fluxo de controle de um processo composto por ações sequenciais e paralelas partindo de um estado inicial.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000009', '40000000-0000-0000-0023-000000000001', 'O levantamento de requisitos é uma etapa fundamental do projeto de sistemas. Dependendo da situação encontrada, uma ou mais técnicas podem ser utilizadas para a elicitação dos requisitos. A respeito dessas técnicas, avalie as afirmativas.

I. Workshop de requisitos consiste na realização de reuniões estruturadas e delimitadas entre os analistas de requisitos do projeto e representantes do cliente.

II. Cenário consiste na observação das ações do funcionário na realização de uma determinada tarefa, para verificar os passos necessários para sua conclusão.

III. As entrevistas são realizadas com os stakeholders e podem ser abertas ou fechadas.

IV. A prototipagem é uma versão inicial do sistema, baseado em requisitos levantados em outros sistemas da organização. É correto apenas o que se afirma em', 9, 'Workshop e entrevistas estão corretamente descritos; cenário não é etnografia, e prototipagem baseia-se nas necessidades do cliente.

Fonte: Questão 11 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000041', '50000000-0000-0000-0023-000000000009', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000042', '50000000-0000-0000-0023-000000000009', 'I e III.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000043', '50000000-0000-0000-0023-000000000009', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000044', '50000000-0000-0000-0023-000000000009', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000045', '50000000-0000-0000-0023-000000000009', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000010', '40000000-0000-0000-0023-000000000001', 'O conjunto de casos de uso representa as possíveis interações que serão representadas nos requisitos do sistema. A figura a seguir desenvolve um exemplo de biblioteca e mostra outros casos de uso (use-cases) nesse ambiente.

Figura 1. SOMMERVILLE,

I. Engenharia de software. 6. ed. São Paulo.

Fonte. MAKRON BOOKS (2003).

Com relação ao tema, avalie as asserções e a relação proposta entre elas.

I. A figura também ilustra os pontos essenciais da notação de casos de uso. Os agentes no processo são representados por bonecos e cada tipo de interação é representada por uma elipse com um nome

PORQUE

II. A UML é um padrão para a modelagem orientada a objetos e, assim, os casos de uso e a obtenção de requisitos com base em casos de uso são cada vez mais utilizados para obter requisitos.

Acerca dessas asserções, assinale a opção correta.', 10, 'As duas asserções são verdadeiras, mas a adoção da UML não justifica a notação gráfica mencionada na primeira.

Fonte: Questão 11 - Enade 2011.', '/assets/question-t04-q02.png', 'Bonecos Usuário da biblioteca, Pessoal da biblioteca e Fornecedor ligados a elipses: Usuário da biblioteca troca informações com Serviços de Empréstimo e aponta para Administração de usuário; Pessoal da biblioteca aponta para Administração de usuário e Serviços do catálogo; Fornecedor aponta para Serviços do catálogo.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000046', '50000000-0000-0000-0023-000000000010', 'As duas asserções são proposições verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000047', '50000000-0000-0000-0023-000000000010', 'As duas asserções são proposições verdadeiras, e a segunda não justifica a primeira.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000048', '50000000-0000-0000-0023-000000000010', 'A primeira asserção é uma proposição verdadeira, e a segunda é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000049', '50000000-0000-0000-0023-000000000010', 'A primeira asserção é uma proposição falsa, e a segunda é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000050', '50000000-0000-0000-0023-000000000010', 'As duas asserções são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000011', '40000000-0000-0000-0023-000000000001', 'Avalie as afirmativas sobre a UML (Linguagem de Modelagem Unificada).

I. A UML é uma metodologia para o desenvolvimento de software orientado a objetos, uma vez que fornece um conjunto de representações gráficas e sua semântica para a modelagem de software.

II. O diagrama de casos de uso procura, por meio de uma linguagem simples, demonstrar o comportamento externo do sistema. Esse diagrama apresenta o sistema sob a perspectiva do usuário, e é dentre todos da UML, o mais abstrato, flexível e informal.

III. Um relacionamento de extensão de um caso de uso “A” para um caso de uso “B” significa que toda vez que “A” for executado ele incorporará o comportamento definido em “B”.

IV. Os diagramas de comportamento da UML demonstram como ocorrem as trocas de mensagens entre os objetos do sistema para se atingir um determinado objetivo. É correto apenas o que se afirma em', 11, 'O material considera corretas II e IV. UML é linguagem, não metodologia; extensão não é obrigatória.

Fonte: Questão 12 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000051', '50000000-0000-0000-0023-000000000011', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000052', '50000000-0000-0000-0023-000000000011', 'II e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000053', '50000000-0000-0000-0023-000000000011', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000054', '50000000-0000-0000-0023-000000000011', 'I, II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000055', '50000000-0000-0000-0023-000000000011', 'II, III e IV.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000002', '10000000-0000-0000-0000-000000000001', 'Banco de questões — Parte 2');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000012', '40000000-0000-0000-0023-000000000002', 'O diagrama de atividades é um dos diagramas disponíveis na UML (Linguagem de Modelagem Unificada) para a modelagem de aspectos dinâmicos de sistemas.

Com relação ao diagrama de atividades apresentado, avalie as afirmativas.

I. A atividade 05 será executada se a atividade 03 ou a atividade 04 for concluída.

II. A ramificação sequencial existente após a atividade 02 significa que, caso o fluxo seja [não], é necessário que sejam executadas novamente as atividades 01 e 02.

III. As atividades 03 e 04 vão ter início ao mesmo tempo, entretanto, não significa que terminarão ao mesmo tempo.

IV. Caso o fluxo da ramificação sequencial existente após a atividade 02 tenha o fluxo [sim], a atividade 02 não será mais executada. É correto apenas o que afirma em', 1, 'III e IV são corretas. As atividades 03 e 04 iniciam em paralelo e precisam ambas terminar; o ramo não repete apenas a atividade 02.

Fonte: Questão 14 – Enade 2011.', '/assets/question-t04-q04.png', 'Círculo inicial ligado à Atividade 01 e depois à Atividade 02. Um losango após a Atividade 02 tem ramo não de volta à Atividade 02 e ramo sim para uma barra horizontal. Da barra saem duas setas, uma para Atividade 03 e outra para Atividade 04. Ambas chegam a uma segunda barra horizontal; dela sai uma seta para Atividade 05, seguida de um círculo final.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000056', '50000000-0000-0000-0023-000000000012', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000057', '50000000-0000-0000-0023-000000000012', 'II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000058', '50000000-0000-0000-0023-000000000012', 'III e IV.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000059', '50000000-0000-0000-0023-000000000012', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000060', '50000000-0000-0000-0023-000000000012', 'I, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000013', '40000000-0000-0000-0023-000000000002', 'Pedro foi contratado como desenvolvedor de software de uma empresa. Em seu primeiro dia de trabalho ele se deparou com o DER (Diagrama Entidade-Relacionamento), que representa os dados de um sistema de controle de malotes. Foi solicitado a Pedro relatório para o sistema contendo os seguintes dados: o nome de todos os funcionários que enviaram os malotes, o código dos malotes enviados, a descrição de seus conteúdos e a situação dos malotes. Para a geração do relatório, Pedro tem que fazer uma consulta utilizando o comando SELECT da linguagem SQL.

Conhecidos o modelo conceitual de dados e os dados necessários para a tarefa de Pedro, o comando SELECT que ele deve executar para realizar a consulta e produzir o relatório corretamente é', 2, 'A consulta D realiza junções internas com as tabelas e qualifica corretamente as colunas de ligação.

Fonte: Questão 22 - Enade 2011.', '/assets/question-t04-q06.png', 'Modelo com FUNCIONARIOS (Matricula INTEGER PK, Nome VARCHAR(50), Data_Nascimento DATE), MALOTES (Codigo_Malote INTEGER PK, Codigo_Conteudo INTEGER PFK, Matricula INTEGER FK, Origem, Destino, Data_Envio, Data_Conferencia, Situacao_Malote CHAR(1)) e CONTEUDOS (Codigo_Conteudo INTEGER PK, Descricao VARCHR(50)). Cada malote liga-se a um funcionário e a um conteúdo; funcionário e conteúdo têm zero ou vários malotes.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000061', '50000000-0000-0000-0023-000000000013', 'SELECT NOME,CODIGO_MALOTE,DESCRICAO,SITUACAO_MALOTE FROM MALOTES INNER JOIN CONTEUDOS ON (CODIGO_CONTEUDO = CODIGO_CONTEUDO) INNER JOIN FUNCIONARIOS ON (MATRICULA = MATRICULA);', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000062', '50000000-0000-0000-0023-000000000013', 'SELECT NOME, CODIGO_MALOTE, DESCRICAO, SITUACAO_MALOTE FROM MALOTES, CONTEUDOS, FUNCIONARIOS WHERE (CODIGO_CONTEUDO = CODIGO_CONTEUDO) AND (MATRICULA = MATRICULA);', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000063', '50000000-0000-0000-0023-000000000013', 'SELECT NOME,CODIGO_MALOTE,DESCRICAO,SITUACAO_MALOTE FROM MALOTES INNER JOIN CONTEUDOS INNER JOIN FUNCIONARIOS 

ON(MALOTES.CODIGO_CONTEUDO = CONTEUDOS.CODIGO_CONTEUDO) ON(MALOTES.MATRICULA = FUNCIONARIOS.MATRICULA);', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000064', '50000000-0000-0000-0023-000000000013', 'SELECT NOME, CODIGO_MALOTE, DESCRICAO,SITUACAO_MALOTE FROM MALOTES INNER JOIN CONTEUDOS ON (MALOTES.CODIGO_CONTEUDO = CONTEUDOS.CODIGO_CONTEUDO) INNER JOIN FUNCIONARIOS ON(MALOTES.MATRICULA = FUNCIONARIOS.MATRICULA);', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000065', '50000000-0000-0000-0023-000000000013', 'SELECT NOME, CODIGO_MALOTE, DESCRICAO, SITUACAO_MALOTE FROM MALOTES, CONTEUDOS, FUNCIONARIOS INNER JOIN WHERE (MALOTES.CODIGO_CONTEUDO = CONTEUDOS.CODIGO_CONTEUDO) AND (MALOTES.MATRICULA = FUNCIONARIOS.MATRICULA);', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000014', '40000000-0000-0000-0023-000000000002', 'Considere o diagrama de entidades e relacionamentos a seguir, onde as chaves primárias de cada entidade se encontram na parte superior dos retângulos. As entidades fortes são representadas por retângulos e as entidades fracas são representadas por retângulos com cantos arredondados. O diagrama atende às seguintes restrições

I. entre Ent1 e Ent2, tem-se um relacionamento muitos para muitos;

II. entre as Entidades Ent2 e Ent3, tem-se um relacionamento de um para nenhum, um ou muitos;

III. entre Ent1 e Ent5, tem-se um relacionamento de zero ou um para zero, um ou muitos; e

IV. entre Ent3 e Ent4, tem-se um relacionamento de muitos para muitos.
Aplicando a terceira forma normal ao modelo, qual será o total de colunas que deve ser criado para representar as chaves estrangeiras?', 3, 'O mapeamento apresentado pelo material totaliza nove colunas de chaves estrangeiras: três em Ent6, duas em Ent7, três em Ent8 e uma em Ent3.

Fonte: Questão 23 - Enade 2011.', '/assets/question-t04-q07.png', 'Ent1, retângulo: chaves cent11 e cent12; atributos aent11 e aent12. Ent2, retângulo: chave cent21; atributos aent21, aent22 e aent23. Ent3, retângulo arredondado: chave cent31; atributos aent31 e aent32. Ent4, retângulo: chave cent41; atributos aent41, aent42 e aent43. Ent5, retângulo: chave cent51; atributo aent51. Ligações Ent1–Ent2, Ent2–Ent3, Ent1–Ent5 e Ent3–Ent4, com cardinalidades declaradas no enunciado.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000066', '50000000-0000-0000-0023-000000000014', '3.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000067', '50000000-0000-0000-0023-000000000014', '5.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000068', '50000000-0000-0000-0023-000000000014', '7.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000069', '50000000-0000-0000-0023-000000000014', '8.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000070', '50000000-0000-0000-0023-000000000014', '9.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000015', '40000000-0000-0000-0023-000000000002', 'Leia o texto a seguir. Várias técnicas relacionadas à programação extrema (XP) são diretamente ligadas ao código, incluindo a refatoração, programação em pares e integração contínua. A programação em pares é a prática preferida dos desenvolvedores XP trabalhando em pares em um computador. SCOTT, K. O Processo Unificado Explicado. Porto Alegre: Artmed, 2002. BECK, K. Programação Extrema (XP) Explicada. Porto Alegre: Artmed, 2000.

A programação em pares auxilia no desenvolvimento de código de melhor qualidade quando os pares', 4, 'A elaboração conjunta dos padrões e sua utilização adequada reduzem problemas individuais na codificação.

Fonte: Questão 10 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000071', '50000000-0000-0000-0023-000000000015', 'elaboram e utilizam padrões de codificação conjuntamente, os quais, quando utilizados corretamente e apropriadamente, reduzem problemas individuais.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000072', '50000000-0000-0000-0023-000000000015', 'estão acostumados ao desenvolvimento e à propriedade coletiva, limitando-se a fazer pequenas mudanças na ocorrência de erros em tempo de execução.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000073', '50000000-0000-0000-0023-000000000015', 'minimizam os riscos de insucesso no projeto através da utilização de ferramentas para a geração automática de testes funcionais e protótipos de interface.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000074', '50000000-0000-0000-0023-000000000015', 'escrevem testes em separado e discutem os resultados posteriormente, o que dá a eles a chance de se sintonizarem antes de começarem a implementação.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000075', '50000000-0000-0000-0023-000000000015', 'trabalham em projetos complexos onde a codificação seja desenvolvida de forma conjunta, minimizando erros e agregando valor onde quer que o sistema necessite.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000016', '40000000-0000-0000-0023-000000000002', 'A linguagem gráfica EPC/ARIS é utilizada para modelar processos de negócios. Para isso, utiliza diversos recursos para descrever, representar ou indicar, por exemplo, atividades, funções, processos e fluxos. Nesse contexto, avalie as afirmativas a seguir.

I. A ligação entre dois processos é indicada por um conector.

II. A descrição de um processo deve iniciar e terminar em um evento.

III. As funções, ou atividades, são representadas por um retângulo com bordas arredondadas. É correto apenas o que se afirma em', 5, 'Em EPC, o processo inicia e termina em eventos, e as funções são representadas por retângulos de bordas arredondadas.

Fonte: Questão 13 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000076', '50000000-0000-0000-0023-000000000016', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000077', '50000000-0000-0000-0023-000000000016', 'II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000078', '50000000-0000-0000-0023-000000000016', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000079', '50000000-0000-0000-0023-000000000016', 'I e II.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000080', '50000000-0000-0000-0023-000000000016', 'II e III.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000017', '40000000-0000-0000-0023-000000000002', 'Leia o texto a seguir. Os processos de negócio aumentam o entendimento de “o que precisa ser feito” e de “como precisa ser feito” dentro de uma organização. BALDAM, R. 2009, 2. ed.

Sabendo disso, a fase da gestão de processos de negócio que evita a estagnação dos processos organizacionais é', 6, 'A otimização promove melhorias contínuas, remove gargalos e evita a estagnação dos processos.

Fonte: Questão 17 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000081', '50000000-0000-0000-0023-000000000017', 'a fase de gerenciamento.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000082', '50000000-0000-0000-0023-000000000017', 'a fase de planejamento.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000083', '50000000-0000-0000-0023-000000000017', 'a fase de monitoração.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000084', '50000000-0000-0000-0023-000000000017', 'a fase de modelagem.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000085', '50000000-0000-0000-0023-000000000017', 'a fase de otimização.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000018', '40000000-0000-0000-0023-000000000002', 'Leia o texto a seguir. A Norma ISO/IEC FDIS 14764 (2006) estabelece definições de vários tipos de manutenção e fornece um guia para gerenciar o processo de manutenção, que pode ser aplicado no planejamento, execução e controle, revisão e avaliação, e fechamento do processo de manutenção. Segundo essa Norma, solicitações de modificação são classificadas como corretiva, preventiva, adaptativa ou perfectiva. Os detalhes de como implementar ou realizar as atividades e tarefas de manutenção não são especificadas pela Norma, sendo de responsabilidade do mantenedor. ISO/IEC FDIS 14764. Software Engineering – Software Life Cycle Processes-Maintenance. 2006. Considerando os tipos de manutenção e as atividades de implementação do processo, avalie as afirmativas.

I. O mantenedor deve desenvolver, documentar e executar planos e procedimentos para realizar as atividades e tarefas do processo de manutenção.

II. O mantenedor deve alterar a configuração do sistema para corrigir erros identificados pelos usuários usando a manutenção perfectiva.

III. O mantenedor deve estabelecer procedimentos para receber, registrar e rastrear solicitações de modificação/registro de problemas dos usuários, e também prover realimentação para os usuários.

IV. O mantenedor deve documentar a estratégia a ser usada para melhorar a manutebilidade futura do sistema, usando a manutenção corretiva. É correto apenas o que se afirma em', 7, 'I e III descrevem responsabilidades do mantenedor; correção de erros é manutenção corretiva, e melhoria da manutenibilidade não se enquadra no item IV.

Fonte: Questão 18 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000086', '50000000-0000-0000-0023-000000000018', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000087', '50000000-0000-0000-0023-000000000018', 'II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000088', '50000000-0000-0000-0023-000000000018', 'I e III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000089', '50000000-0000-0000-0023-000000000018', 'II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000090', '50000000-0000-0000-0023-000000000018', 'III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000019', '40000000-0000-0000-0023-000000000002', 'Leia o texto a seguir. Padrões de criação (creational patterns) abstraem a forma como objetos são criados, tornando o sistema independente de como os objetos são criados, compostos e representados. Um padrão de criação de classe usa a herança para variar a classe que é instanciada, enquanto que um padrão de criação de objeto delegará a instanciação para outro objeto. Há dois temas recorrentes nesses padrões. Primeiro, todos encapsulam conhecimento sobre quais classes concretas são usadas pelo sistema. Segundo, ocultam o modo como essas classes são criadas e montadas. Tudo que o sistema sabe no geral sobre os objetos é que suas classes são definidas por classes abstratas. Os padrões de criação são classificados em Abstract Factory, Builder, Factory Method, Prototype e Singleton. GAMMA, E. et al. Design Patterns: Elements of Reusable Object-Oriented Software. Reading, MA: Addison-Wesley, 1994 (com adaptações).

O padrão Abstract Factory é usado quando', 8, 'Abstract Factory permite independência da criação, composição e representação dos produtos.

Fonte: Questão 20 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000091', '50000000-0000-0000-0023-000000000019', 'o sistema deve ser independente da maneira como seus produtos são criados, relacionados e representados.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000092', '50000000-0000-0000-0023-000000000019', 'o algoritmo de criação de um objeto deve ser independente das suas partes e da maneira como ele é montado.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000093', '50000000-0000-0000-0023-000000000019', 'houver uma única instância de uma classe e esta for acessada a partir de um ponto de acesso conhecido.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000094', '50000000-0000-0000-0023-000000000019', 'classes delegam responsabilidade a alguma das subclasses e deseja-se localizar qual é a subclasse acessada.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000095', '50000000-0000-0000-0023-000000000019', 'as classes utilizadas para instanciação são especificadas em tempo de execução ou carregadas dinamicamente.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000020', '40000000-0000-0000-0023-000000000002', 'Leia o texto a seguir. Conforme definido pelo Corpo de Conhecimento para Gerenciamento de Projeto de Software PMBOK, um dos artefatos de maior importância dentro do planejamento de um projeto de software é a Estrutura Analítica do Projeto (EAP). PMI. Um guia do conhecimento em gerenciamento de projetos. Guia PMBOK. 4. ed. EUA: Project Management Institute,

2008.
A EAP apresentada na figura a seguir mapeia o processo de produção de um software de uma empresa e os pacotes de trabalho que fazem parte desse projeto de software. Percebe- se que as atividades de "codificação" e "teste" não possuem pacotes de trabalho. A empresa Alfa optou por terceirizá-las para uma parceria em uma operação de outsourcing.

Analisando-se o EAP da empresa, conclui-se que as atividades de "codificação" e "teste"', 9, 'A EAP deve abranger todo o escopo do projeto, inclusive atividades terceirizadas que continuam sob responsabilidade da empresa.

Fonte: Questão 9 – Enade 2014.', '/assets/question-t06-q01.png', 'Hierarquia: 1 Software de Controle Acadêmico contém 1.1 Levantamento de Requisitos, 1.2 Projeto de Software, 1.3 Codificação, 1.4 Teste e 1.5 Implantação. Levantamento de Requisitos, Projeto de Software e Implantação possuem, cada um, dois subpacotes: Pacote de inserção de dados e Pacote de relatórios. Codificação e Teste não apresentam subpacotes.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000096', '50000000-0000-0000-0023-000000000020', 'devem ser inseridas no planejamento do projeto, uma vez que a empresa é a responsável pela implantação do software (a terceirização foi uma opção da própria empresa).', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000097', '50000000-0000-0000-0023-000000000020', 'devem ser inseridas no planejamento do projeto porque é obrigatório que um processo de software tenha as atividades de "codificação" e "teste" dentro de seu conjunto de atividades.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000098', '50000000-0000-0000-0023-000000000020', 'não devem ser inseridas no planejamento do projeto, porque, como elas foram terceirizadas, não é necessário realizar o controle de qualidade dessas atividades.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000099', '50000000-0000-0000-0023-000000000020', 'não devem ser inseridas no planejamento do projeto porque, como elas foram terceirizadas, não é necessário realizar o controle de produção-tempo, esforço e custo-dessas atividades.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000100', '50000000-0000-0000-0023-000000000020', 'não devem ser inseridas no planejamento do projeto, porque em um processo de software não é obrigatório que as atividades de "codificação" e "teste" estejam dentro de seu conjunto de atividades.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000021', '40000000-0000-0000-0023-000000000002', 'O modelo lógico de dados fornece uma visão da maneira como os dados serão armazenados. A figura a seguir representa o modelo lógico de um ambiente observado em um escritório contábil.

Em relação ao modelo, avalie as afirmativas.

I. A entidade Declaração Imposto de Renda é uma entidade fraca.

II. O relacionamento entre Contribuinte e Malha Fina é do tipo N:M (muitos para muitos).

III. O atributo CPF da entidade Contribuinte tem a função de chave estrangeira na entidade Declaração Imposto de Renda e no relacionamento Contribuinte_MalhaFina.

IV. A entidade Malha Fina não possui chave primária somente chave estrangeira.
V. O relacionamento Contribuinte_MalhaFina é um relacionamento ternário. É correto apenas o que se afirma em:', 10, 'I, II e III são corretas: declaração é entidade fraca, há relação muitos para muitos e CPF funciona como chave estrangeira.

Fonte: Questão 21 – Enade 2014.', '/assets/question-t06-q08.png', 'Contribuinte: CPF INT (chave), nome, endereco, telefone. Declaração Imposto de Renda: Contribuinte_CPF INT, ano exercicio DATE (chave), ano base, valor, restituicao ou pagamento. Contribuinte_Malha Fina: Malha Fina_Identificador INT, Contribuinte_CPF INT, valor, quantidade de prestacoes. Malha fina: Identificador INT (chave), ano exercicio. Ligações um para muitos: Contribuinte–Declaração, Contribuinte–Contribuinte_Malha Fina e Malha fina–Contribuinte_Malha Fina.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000101', '50000000-0000-0000-0023-000000000021', 'I, II e III.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000102', '50000000-0000-0000-0023-000000000021', 'I, II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000103', '50000000-0000-0000-0023-000000000021', 'I, IV e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000104', '50000000-0000-0000-0023-000000000021', 'II, III e V.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000105', '50000000-0000-0000-0023-000000000021', 'III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000022', '40000000-0000-0000-0023-000000000002', 'A engenharia de software considera diversos aspectos para a garantia da qualidade. Os requisitos funcionais definem como um sistema deverá se comportar em relação as suas funcionalidades básicas, já os requisitos não funcionais avaliam outros aspectos do software. São exemplos de requisitos não funcionais a serem considerados em um software', 11, 'Usabilidade, segurança, desempenho e confiabilidade são exemplos de requisitos não funcionais.

Fonte: Questão 25 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000106', '50000000-0000-0000-0023-000000000022', 'segurança, desempenho, estresse e sistema.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000107', '50000000-0000-0000-0023-000000000022', 'usabilidade, segurança, aceitação e confiabilidade.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000108', '50000000-0000-0000-0023-000000000022', 'usabilidade, segurança, desempenho e confiabilidade', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000109', '50000000-0000-0000-0023-000000000022', 'segurança, aceitação, testabilidade e confidencialidade.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000110', '50000000-0000-0000-0023-000000000022', 'usabilidade, confidencialidade, aceitação e confiabilidade.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000003', '10000000-0000-0000-0000-000000000001', 'Banco de questões — Parte 3');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000023', '40000000-0000-0000-0023-000000000003', 'Leia o texto a seguir. Casos de uso podem ser organizados agrupando-os em pacotes do mesmo modo como são organizadas as classes. Também podem ser organizados pela especificação de relacionamentos de generalização, inclusão e extensão, existentes entre eles. JACOBSON, I.; BOOCH, G.; RUMBAUGH, J. UML-Guia do Usuário. Campus, 2006 (com adaptações). Considerando os relacionamentos existentes entre os casos de uso, avalie as afirmativas a seguir.

I. Para casos de uso, a generalização significa que o caso de uso filho herda o comportamento e o significado do caso de uso pai e no caso de uso filho deverá acrescentar ou sobrescrever o comportamento de seu pai.

II. Um relacionamento de inclusão entre casos de uso significa que o caso de uso base incorpora explicitamente o comportamento de outro caso de uso em uma localização especificada. O caso de uso base poderá permanecer isolado, mas, sob certas condições, seu comportamento poderá ser incluído pelo comportamento de outro caso de uso.
III. Um relacionamento estendido entre casos de uso significa que o caso de uso base incorpora implicitamente o comportamento de outro caso de uso em um local especificado indiretamente pelo caso de uso estendido. O caso de uso estendido nunca permanece isolado, mas é apenas instanciado como parte de alguma base maior que o estende.

IV. Um relacionamento estendido é utilizado para a modelagem de parte de um caso de uso que o usuário poderá considerar como um comportamento opcional do sistema e para a modelagem de um subfluxo separado, que é executado somente sob determinadas condições. É correto apenas o que se afirma em', 1, 'I e IV são corretas: generalização transmite comportamento e significado; extensão modela comportamento opcional condicionado.

Fonte: Questão 17 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000111', '50000000-0000-0000-0023-000000000023', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000112', '50000000-0000-0000-0023-000000000023', 'I e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000113', '50000000-0000-0000-0023-000000000023', 'II e III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000114', '50000000-0000-0000-0023-000000000023', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000115', '50000000-0000-0000-0023-000000000023', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000024', '40000000-0000-0000-0023-000000000003', 'Leia o texto a seguir. JOÃO GRILO: - Isso é coisa de seca. Acaba nisso, essa fome: ninguém pode ter menino e haja cavalo no mundo. A comida é mais barata e é coisa que se pode vender. Mas seu cavalo, como foi? CHICÓ: - Foi uma velha que me vendeu barato, porque ia se mudar, mas recomendou todo cuidado, porque o cavalo era bento. E só podia ser mesmo, porque cavalo bom como aquele eu nunca tinha visto. SUASSUNA, A. Auto da compadecida. Rio de Janeiro: Agir, 2000 (com adaptações).

A seguir apresenta-se um modelo de dados elaborado a partir do diálogo entre Chicó e João Grilo.

Com base no diálogo e no diagrama apresentados, avalie as afirmativas.

I. O Chicó e a velha poderão ser cadastrados na entidade pessoa.
II. O Chicó e a velha poderão ter mais que um cavalo cadastrado.
III. O atributo rg da entidade pessoa pode ter a função de chave primária nessa entidade.
IV. O cavalo deverá ter no mínimo uma pessoa e uma pessoa poderá ser cadastrada sem a necessidade de ter um cavalo. É correto apenas o que se afirma em', 2, 'I e IV são corretas: o modelo permite pessoa sem cavalo e um único cavalo por pessoa; codigo, não rg, é o identificador indicado.

Fonte: Questão 34 – Enade 2017.', '/assets/question-t11-q04.png', 'Entidade pessoa com atributos codigo, rg, nome e cpf; codigo tem círculo preenchido, os demais têm círculos vazios. Entidade cavalo com codigo, raca e eBento?; codigo tem círculo preenchido. O relacionamento possui conecta pessoa a cavalo: (1,1) está escrito no lado de pessoa e (0,1) no lado de cavalo.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000116', '50000000-0000-0000-0023-000000000024', 'I e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000117', '50000000-0000-0000-0023-000000000024', 'I e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000118', '50000000-0000-0000-0023-000000000024', 'II e III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000119', '50000000-0000-0000-0023-000000000024', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000120', '50000000-0000-0000-0023-000000000024', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000025', '40000000-0000-0000-0023-000000000003', 'O diagrama a seguir, em notação BPMN (Business Process Management Notation), representa graficamente o processo de aquisição de matéria-prima de uma indústria, no qual se apresenta o fluxo de trabalho entre seus setores e fornecedores. Destaca-se que, para atender normas de responsabilidade socioambiental, a indústria trabalha somente com fornecedores homologados, ou seja, que cumprem requisitos técnicos e legais.

Com base nessa situação e no processo representado, avalie as afirmativas.

I. O abastecimento do estoque e a autorização do pagamento ao fornecedor dependem da aprovação resultante da conferência do material entregue no depósito.
II. Somente depois de se distribuir a matéria-prima ao setor requisitante é que a autorização do pagamento será realizada.
III. No diagrama, são representados cinco momentos de decisão que, conforme seu resultado, estabelecem caminhos diferentes de prosseguimento do fluxo de atividades.
IV. A nota fiscal será recebida pelo depósito junto com a matéria-prima e será repassada ao financeiro somente depois da aprovação dessa matéria-prima.

V. O processo seria otimizado se fosse criado e mantido um cadastro de fornecedores homologados para se evitar a repetição das tarefas a cada requisição; com isso, somente novos fornecedores exigiriam a execução de atividades de homologação. É correto apenas o que se afirma em', 3, 'I, IV e V são corretas: estoque e pagamento dependem da conferência; a nota segue ao financeiro após aprovação; um cadastro de homologados evita repetir atividades.

Fonte: Questão 18 – Enade 2017.', '/assets/question-t12-q05.png', 'BPMN, faixas Produção, Fornecedor, Compras, Depósito e Financeiro. Compras recebe a requisição e analisa certidões; decisão X: não homologado volta às certidões. Homologado: cotação; decisão X: reprovada volta à cotação, aprovada pede envio. Fornecedor envia material e nota fiscal ao Depósito, que confere; decisão X: rejeitada pede reenvio. Aprovada: gateway + divide em paralelo abastecer estoque e distribuir à Produção; autorizar pagamento e enviar nota ao Financeiro; outro + une os fluxos.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000121', '50000000-0000-0000-0023-000000000025', 'I, II e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000122', '50000000-0000-0000-0023-000000000025', 'I, III e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000123', '50000000-0000-0000-0023-000000000025', 'I, IV e V.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000124', '50000000-0000-0000-0023-000000000025', 'II, III e V.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000125', '50000000-0000-0000-0023-000000000025', 'II, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000026', '40000000-0000-0000-0023-000000000003', 'Leia o texto a seguir. A engenharia de requisitos é uma área que inclui quatro subprocessos relacionados de alto nível. Esses subprocessos são: 1) avaliação se o sistema será útil para a empresa (estudo de viabilidade); 2) obtenção de requisitos (elicitação de requisitos); 3) conversão desses requisitos em alguma forma padrão (especificação); 4) verificação se os requisitos realmente definem o sistema que o cliente deseja (validação). SOMMERVILLE, 
I. Engenharia de Software. São Paulo: Pearson Addison-Wesley, 2017 (com adaptações).

Uma equipe de Tecnologia da Informação (TI) de uma empresa de consultoria desenvolverá um software de Suporte Técnico para uma grande empresa fornecedora de equipamentos eletrônicos. O estudo de viabilidade do software já foi realizado e aprovado. A equipe de Tecnologia da Informação seguirá os três subprocessos seguintes de alto nível de engenharia de requisitos descritos no texto de Sommerville, ou seja, os subprocessos de elicitação de requisitos, especificação e validação. Para esses três subprocessos, quais são os artefatos que podem ser utilizados por essa equipe de Tecnologia da Informação?', 4, 'Entrevista, casos de uso funcionais e prototipação correspondem, respectivamente, à elicitação, especificação e validação.

Fonte: Questão 18 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000126', '50000000-0000-0000-0023-000000000026', 'Documento de entrevista com usuários; modelo de caso de uso para os requisitos funcionais; prototipação de telas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000127', '50000000-0000-0000-0023-000000000026', 'Documento de estudo de viabilidade; modelo de caso de uso para os requisitos funcionais; prototipação de telas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000128', '50000000-0000-0000-0023-000000000026', 'Matriz de rastreabilidade; modelo de caso de uso para os requisitos não-funcionais; prototipação de telas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000129', '50000000-0000-0000-0023-000000000026', 'Documento de entrevista com usuários; modelo de caso de uso para os requisitos não-funcionais; matriz de rastreabilidade.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000130', '50000000-0000-0000-0023-000000000026', 'Documento de estudo de viabilidade; modelo de caso de uso para os requisitos funcionais; matriz de rastreabilidade.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000027', '40000000-0000-0000-0023-000000000003', 'Leia o texto a seguir. No decorrer de um projeto de desenvolvimento de software, é compreensível que mudanças venham a ocorrer, sejam por novos entendimentos dos atores envolvidos ou até mesmo de novas demandas apresentadas pelos clientes. Nessa perspectiva, a Gestão de Configuração de Software estabelece um conjunto de atividades para gerenciar alterações por todo o ciclo de vida de um software. PRESSMAN, R. S. Engenharia de Software: uma abordagem profissional. 8. ed. Porto Alegre: Artmed Editora S.A. e McGraw-Hill Education, 2016 (com adaptações).

Com base no texto, assinale a opção correta acerca das atividades de gestão de configuração de software.', 5, 'As cinco tarefas SCM são identificação, controle de versão, controle de alterações, auditoria de configuração e relatório de status.

Fonte: Questão 21 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000131', '50000000-0000-0000-0023-000000000027', 'Identificação de itens na configuração de software, gerenciamento de alterações, validação de versões e controle de qualidade.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000132', '50000000-0000-0000-0023-000000000027', 'Identificação de objetos na configuração de software, controle de versão, controle de alterações, auditoria de configuração e relatório de status.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000133', '50000000-0000-0000-0023-000000000027', 'Gerência de projeto, gerência de configuração de software, ciclo de vida do projeto, processo de software e evolução das configurações.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000134', '50000000-0000-0000-0023-000000000027', 'Construção de modelo de requisitos, métricas para modelo de projeto, métricas de controle de versão e relatório de manutenção.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000135', '50000000-0000-0000-0023-000000000027', 'Identificação de alterações, controle de versão, mapeamento de alteração e notificação da alteração aos envolvidos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000028', '40000000-0000-0000-0023-000000000003', 'Um ponto importante para fábricas de software é a garantia de que seus produtos e/ou serviços acompanhem as diversas mudanças ocasionadas pelo mundo corporativo. As restrições de orçamento ou cronograma, reestruturação do negócio, modificações de regras de negócio ou novas necessidades do cliente, geram mudanças inevitáveis. Nesse cenário, a utilização de um processo de Gerência de Configuração de Software (GCS) que contemple características necessárias para gerenciar e controlar a evolução de um software, por meio do controle formal de versão e solicitação de mudanças, é extremamente importante. Sobre o processo de Gerência de Configuração de Software (GCS), avalie as afirmativas.

I. O controle de versão possibilita o compartilhamento de dados e a edição colaborativa, permitindo a gestão de diferentes ramos de desenvolvimento e possibilitando a existência de diferentes versões de forma simultânea. 
II. A auditoria de configuração é uma atividade de garantia de qualidade do sistema que tem por objetivo assegurar que a qualidade do software seja mantida quando feitas alterações requisitadas. 
III. O relatório de status de configuração possui informações sobre o GCS, tendo por objetivo manter o cliente informado sobre as alterações, e deve ser gerado ao final do processo. 
IV. A GCS proporciona um conjunto de atividades de acompanhamento e controle de mudanças que é iniciado logo depois que o software for fornecido ao cliente e colocado em operação. É correto apenas o que se afirma em', 6, 'I e II estão corretas. O relatório de status acompanha as mudanças e a GCS atua ao longo do ciclo de vida.

Fonte: Questão 22 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000136', '50000000-0000-0000-0023-000000000028', 'I e II.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000137', '50000000-0000-0000-0023-000000000028', 'II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000138', '50000000-0000-0000-0023-000000000028', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000139', '50000000-0000-0000-0023-000000000028', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000140', '50000000-0000-0000-0023-000000000028', 'I, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000029', '40000000-0000-0000-0023-000000000003', 'Um projeto de integração de um ERP com um CRM não implementou todos os serviços esperados e há falhas nos serviços já implementados. Uma auditoria avaliou a situação e identificou que há desentendimentos entre os membros da equipe; os membros da qualidade não compreendem o que deve ser avaliado; demandas de novos solicitantes aparecem constantemente; e o patrocinador demora muito a responder às solicitações da equipe. Tudo isso fez com que o projeto ficasse bastante atrasado e com orçamento excedido. Considerando o cenário descrito, o gerente de projeto deve priorizar o gerenciamento de', 7, 'Os problemas de interação entre os envolvidos demandam priorizar o gerenciamento das partes interessadas.

Fonte: Questão 14 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000141', '50000000-0000-0000-0023-000000000029', 'custo.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000142', '50000000-0000-0000-0023-000000000029', 'tempo.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000143', '50000000-0000-0000-0023-000000000029', 'escopo.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000144', '50000000-0000-0000-0023-000000000029', 'qualidade.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000145', '50000000-0000-0000-0023-000000000029', 'partes interessadas.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000030', '40000000-0000-0000-0023-000000000003', 'Leia o texto a seguir. Um modelo de negócios descreve a lógica de criação, entrega e captura de valor por parte de uma organização. A ferramenta de geração de modelo de negócios Canvas, desenvolvida por Osterwalder, tem sido uma das mais utilizadas, principalmente entre as startups. O Canvas é dividido em nove componentes básicos, que cobrem as quatro áreas principais de um negócio: clientes, oferta, infraestrutura e viabilidade financeira. Os componentes são os seguintes: 1) segmentos de clientes; 2) proposta de valor; 3) canais; 4) relacionamento com cliente; 5) fontes de receita; 6) recursos principais; 7) atividades-chave; 8) parcerias principais; e 9) estrutura de custo. OSTERWALDER, A.; PIGNEUR, Y. Business Model Generation-Inovação em Modelos de Negócios: um manual para visionários, inovadores e revolucionários. Rio de Janeiro: Alta Books, 2011 (com adaptações).

Neste contexto, conclui-se que as startups', 8, 'O Canvas auxilia a validação da ideia de negócio e pode apoiar a elaboração posterior do plano de negócios.

Fonte: Questão 32 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000146', '50000000-0000-0000-0023-000000000030', 'financeiras desenvolvem primeiro o plano de negócios, para em seguida partir para o Canvas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000147', '50000000-0000-0000-0023-000000000030', 'de big data utilizam o Canvas para a modelagem da validação da ideia de negócio, ou seja, do problema a ser resolvido.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000148', '50000000-0000-0000-0023-000000000030', 'de educação dispensam a utilização do Canvas, ou seja, os modelos de negócios deste segmento já nascem validados.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000149', '50000000-0000-0000-0023-000000000030', 'de logística utilizam o plano de negócios em vez do Canvas, ou seja, elas nascem a partir de um produto mínimo viável (MVP).', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000150', '50000000-0000-0000-0023-000000000030', 'de impacto social podem desconsiderar o componente 1 (segmentos de clientes), pois possuem somente um segmento.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000031', '40000000-0000-0000-0023-000000000003', 'Um dos fatores essenciais para o sucesso de um Processo de Software é a habilidade de capturar e gerenciar as mudanças e as oportunidades de negócio. Muitas vezes, as oportunidades de negócio são perdidas em função do tempo requerido para efetivar mudanças nos sistemas de software ou em função de defeitos nesse sistema. Basicamente, o software é o Produto do Processo de Software. Assim, identificar o grau de desenvolvimento do processo de software de uma empresa é o passo inicial para o seu melhoramento. O Modelo de Maturidade da Capacidade (CMMi) descreve práticas, processos e atividades de gestão, guiando o melhoramento do Processo de Software para atingir o mais elevado nível de maturidade da capacidade. Considerando os diversos aspectos do processo de desenvolvimento de um produto ou sistema de software, avalie as afirmativas.

I. A maturidade implica o crescimento da capacidade e indica tanto a efetividade do Processo de Software quanto o grau de consistência com que este é aplicado nos diferentes projetos desenvolvidos pela organização. 
II. A maturidade do Processo de Software implica melhorias contínuas do processo com base em etapas evolutivas que se caracterizam pela capacidade de inovação e absorção de novas tecnologias. 
III. A maturidade do Processo de Software implica a sua institucionalização por meio de políticas e padrões organizacionais levando a uma cultura corporativa de métodos, práticas e procedimentos com efetividade plenamente reconhecida. 
IV. Cada nível do CMMi implica a satisfação de um conjunto de metas de processo que estabilizam um componente importante do Processo de Software e representa o seu estágio de maturidade da capacidade. É correto apenas o que se afirma em', 9, 'O material considera corretas I, III e IV: maturidade, institucionalização e satisfação das metas dos níveis.

Fonte: Questão 33 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000151', '50000000-0000-0000-0023-000000000031', 'III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000152', '50000000-0000-0000-0023-000000000031', 'I e II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000153', '50000000-0000-0000-0023-000000000031', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000154', '50000000-0000-0000-0023-000000000031', 'I, III e IV.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000155', '50000000-0000-0000-0023-000000000031', 'I, II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000032', '40000000-0000-0000-0023-000000000003', 'Uma ONG decidiu construir um hospital de campanha para tratamento de pacientes diagnosticados com covid-19. Para auxiliar na gerência hospitalar, a ONG contratou alguns programadores voluntários para desenvolver um Sistema de Suporte à Decisão para Gestão Hospitalar. Esse sistema irá auxiliar no registro de todos os procedimentos diários realizados no paciente que dá entrada no hospital, desde sua internação até a saída, seja essa saída por recebimento de alta, por transferência ou por óbito. O sistema foi todo desenvolvido em Java de acordo com o Paradigma Orientado a Objetos. Durante o curto processo de análise, devido à urgência, foram construídos diversos diagramas em UML (Unified Modeling Language). Um desses diagramas relaciona a interação entre os objetos do sistema, o Diagrama de Sequência. Esse diagrama é apresentado a seguir.

Considerando o Diagrama de Sequência apresentado, assinale a opção correta.', 10, 'O material aceita substituir a mensagem 6 por <<create>>, associando-a à criação do objeto Leito.

Fonte: Questão 16 – Enade 2021 (com adaptações).', '/assets/question-t15-q09.png', 'Diagrama de sequência com Paciente, Registro, Leito, UTI, Profissional e Intervencao: 1 registraPaciente(); 2 retorna o número do paciente; 3 consultaLeitos(); 4 consultaUTI() cria a UTI; 5 UTI gerada; 6 leito gerado; 7 realizaIntervencao() ao Profissional; num laço, 8 realizaIntervencao() cria a Intervencao e 9 intervenção realizada; 10 retorno ao Paciente; 11 liberaPaciente() (automensagem); 12 libera leito. Ao final, Paciente, Registro, Leito e UTI são destruídos.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000156', '50000000-0000-0000-0023-000000000032', 'Leito é uma subclasse de UTI.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000157', '50000000-0000-0000-0023-000000000032', 'O método registraPaciente() é implementado por Paciente.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000158', '50000000-0000-0000-0023-000000000032', 'Todos os objetos foram criados no instante de execução do Caso de Uso representado.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000159', '50000000-0000-0000-0023-000000000032', 'O diagrama apresenta um erro ao não representar as mensagens de retorno depois da destruição dos objetos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000160', '50000000-0000-0000-0023-000000000032', 'A mensagem 6 pode ser substituída pelo estereótipo <<create>> sem causar prejuízo à interpretação correta do Diagrama de Sequência representado.', true, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000004', '10000000-0000-0000-0000-000000000002', 'Banco de questões — Parte 1');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000033', '40000000-0000-0000-0023-000000000004', 'Leia o algoritmo a seguir.

1  Algoritmo ENADE2008
2  variaveis
3    V[0..4] <- {2,0,4,3,1}:inteiro
4    I,J,A : inteiro
5  inicio
6    para I <- 0 ate 3 passo 1 faca
7      para J <- 0 ate 3-I passo 1 faca
8        se (V[J] > V[J+1] ) entao
9          A <- V[J]
10         V[J] <- V[J+1]
11         V[J+1] <- A
12       fim se
13       escreva V[0],V[1],V[2],V[3],V[4]
14     fim para
15   fim para
16 fim algoritmo

Com relação ao algoritmo acima, que manipula um vetor de inteiros, julgue os itens abaixo.

I. Quando as variáveis I e J valerem, respectivamente, 0 e 1, a linha 13 apresentará a sequência de valores 0,2,4,3,1.
II. Quando as variáveis I e J valerem, respectivamente, 1 e 0, a linha 13 apresentará a sequência de valores 0,2,3,1,4.
III. Quando as variáveis I e J valerem, respectivamente, 1 e 2, a linha 13 apresentará a sequência de valores 0,2,1,3,4.

Assinale a opção correta.', 1, 'O algoritmo compara V[J] com V[J+1] e, quando V[J] é maior, troca os dois valores usando A como depósito temporário. Partindo de [2,0,4,3,1]: com I=0 e J=0 há troca e o vetor fica [0,2,4,3,1]; com I=0 e J=1 não há troca (2 < 4), e a linha 13 escreve 0,2,4,3,1 — item I correto. Com I=0, J=2 e J=3 ocorrem trocas, gerando [0,2,3,4,1] e [0,2,3,1,4]; com I=1 e J=0 não há troca, e a linha 13 escreve 0,2,3,1,4 — item II correto. Com I=1 e J=1 não há troca; com I=1 e J=2 troca-se 3 com 1, e a linha 13 escreve 0,2,1,3,4 — item III correto. Todos os itens estão certos (alternativa E).

Fonte: Questão 20 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000161', '50000000-0000-0000-0023-000000000033', 'Apenas um item está certo.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000162', '50000000-0000-0000-0023-000000000033', 'Apenas os itens I e II estão certos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000163', '50000000-0000-0000-0023-000000000033', 'Apenas os itens I e III estão certos.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000164', '50000000-0000-0000-0023-000000000033', 'Apenas os itens II e III estão certos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000165', '50000000-0000-0000-0023-000000000033', 'Todos os itens estão certos.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000034', '40000000-0000-0000-0023-000000000004', 'Leia o algoritmo a seguir.

1  Algoritmo ENADE2008
2   variaveis
3     varA, varB, varC: inteiro
4     varF : real
5     varS : literal
6     varL : logico
7   inicio
8     varS <- "1000"
9     varA <- 4
10    varF <- 3.5
11    varC <- 0
12    varL <- VERDADEIRO
13    se((varC < varA) E varL OU (varS > varC)) entao
14       varB <- varF/varA
15     senao
16       varB <- varA/varC
17     fim se
18 fim algoritmo

O código acima', 2, 'O código apresenta três erros. Na linha 13, a expressão relacional é inválida: varS é literal e não pode ser comparada com varC, que é inteira (a estrutura condicional em si está correta). Na linha 14, há atribuição de tipo inválido: varB é inteira e recebe varF/varA = 3.5/4 = 0,875, valor real. Na linha 16, ocorre divisão por zero, pois varC vale 0 (varB <- 4/0). Por isso a alternativa B é a correta; C erra ao apontar a estrutura condicional, D omite a divisão por zero e E ignora os demais erros.

Fonte: Questão 21 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000166', '50000000-0000-0000-0023-000000000034', 'não apresenta erros de nenhum tipo.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000167', '50000000-0000-0000-0023-000000000034', 'apresenta erros de atribuição de tipo inválido, divisão por zero e expressão relacional inválida.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000168', '50000000-0000-0000-0023-000000000034', 'apresenta erros de atribuição de tipo inválido, divisão por zero e estrutura condicional.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000169', '50000000-0000-0000-0023-000000000034', 'apresenta erros de estrutura condicional e expressão relacional inválida.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000170', '50000000-0000-0000-0023-000000000034', 'apresenta somente erro de divisão por zero.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000035', '40000000-0000-0000-0023-000000000004', 'Os termos da sequência de Fibonacci são definidos por:

Fibonacci(0) = 0
Fibonacci(1) = 1
Fibonacci(n) = Fibonacci(n-1) + Fibonacci(n-2)

Uma solução recursiva para o cálculo do i-ésimo termo da seqüência é dada pela função a seguir.

1 funcao fibonacci(inteiro longo n)
2   se((n=0) OU (n=1)) entao
3     retorne n
4   senao
5     retorne fibonacci(n-1) + fibonacci(n-2)
6   fim se
7 fim

Acerca da execução recursiva dessa função, assinale a opção incorreta.

Nota editorial: como no original, a alternativa B cita a “linha 4”; a soma das chamadas recursivas a que ela se refere está na linha 5.', 3, 'A questão pede a afirmação incorreta, que é a C: o método recursivo não é o mais eficiente; ele se torna cada vez mais ineficiente com o aumento de n, pois cada chamada consome pilha (parâmetros, variáveis locais e endereço de retorno) e, dependendo de n, pode esgotar a memória. As demais afirmações são verdadeiras: o número de chamadas cresce com n (A); fibonacci(n-1) é executada recursivamente e só depois se chama fibonacci(n-2) (B); as condições de parada são n=0 ou n=1 (D); e, para n grande, há explosão de chamadas e estouro de pilha, sendo uma solução iterativa muito mais eficiente (E).

Fonte: Questão 27 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000171', '50000000-0000-0000-0023-000000000035', 'À medida que o valor de n cresce, há um aumento no número de chamadas recursivas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000172', '50000000-0000-0000-0023-000000000035', 'Na linha 4, a ordem de execução é calcular o valor para fibonacci(n-1) e somente depois calcular o valor para fibonacci(n-2).', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000173', '50000000-0000-0000-0023-000000000035', 'O método recursivo é o mais eficiente para o cálculo do i-ésimo termo da seqüência de Fibonacci, pois realiza duas chamadas por passo da recursão, cada uma mais simples do que a chamada original.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000174', '50000000-0000-0000-0023-000000000035', 'As condições de parada da recursão são: o valor de n é 0 ou o valor de n é 1.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000175', '50000000-0000-0000-0023-000000000035', 'O uso da recursão para o problema da série de Fibonacci não é indicado, pois ele gera rapidamente uma explosão de chamadas do método.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000036', '40000000-0000-0000-0023-000000000004', 'Leia o diagrama a seguir.

A figura acima mostra 3 conjuntos — A, B e C — em que cada conjunto é representado, no diagrama de Venn, por um círculo no plano. Com relação aos conjuntos A, B e C, julgue os seguintes itens.

I. A ∪ B = ∅
II. A – (B ∩ C) = (A – B) ∩ (A – C)
III. A ∩ (B ∪ C) = (A ∩ B) ∪ (A ∩ C)
IV. A ∩ A = ∅

Assinale a opção correta.', 4, 'Numerando as regiões do diagrama (A = {1, 2, 4, 5}, B = {2, 3, 5, 6}, C = {4, 5, 6, 7}): o item I é incorreto, pois A ∪ B só seria vazio se A e B fossem vazios. O item II é incorreto: A – (B ∩ C) = {1, 2, 4} – {5, 6} = {1, 2, 4}, enquanto (A – B) ∩ (A – C) = {1, 4} ∩ {1, 2} = {1}. O item III é correto: A ∩ (B ∪ C) = {2, 4, 5} e (A ∩ B) ∪ (A ∩ C) = {2, 5} ∪ {4, 5} = {2, 4, 5}. O item IV é incorreto, pois A ∩ A = A. Portanto, apenas um item está certo (alternativa A).

Fonte: Questão 28 – Enade 2008.', '/assets/question-t02-q04.png', 'Diagrama de Venn com três círculos rotulados A, B e C: A e B lado a lado na parte superior, C abaixo, sobrepondo-se aos dois; há regiões de interseção entre cada par e uma região comum aos três.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000176', '50000000-0000-0000-0023-000000000036', 'Apenas um item está certo.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000177', '50000000-0000-0000-0023-000000000036', 'Apenas os itens I e II estão certos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000178', '50000000-0000-0000-0023-000000000036', 'Apenas os itens II e III estão certos.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000179', '50000000-0000-0000-0023-000000000036', 'Apenas os itens III e IV estão certos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000180', '50000000-0000-0000-0023-000000000036', 'Apenas os itens II, III e IV estão certos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000037', '40000000-0000-0000-0023-000000000004', 'Considere a sentença a seguir.

Se Maria for ao aniversário, João irá e ficará feliz, mas Maria ficará infeliz, ou, se João não for ao aniversário, Maria irá e ficará feliz, mas João ficará infeliz.

Considere as seguintes proposições:
P: João vai ao aniversário;
Q: Maria vai ao aniversário;
R: João feliz; e
S: Maria feliz.

Assinale a opção que contém fórmula de lógica proposicional com uma representação válida para a sentença proposta. Quanto à notação dos operadores, considere: junção = Λ; disjunção = V; negação = ¬; implica = →.

Nota editorial: as alternativas usam ∧ para a conjunção (junção) e ∨ para a disjunção, com o mesmo significado de Λ e V citados acima.', 5, 'A alternativa C traduz exatamente a sentença: ((Maria vai implica (João vai E João feliz)) implica Maria não feliz) OU ((João não vai implica (Maria vai E Maria feliz)) implica João não feliz). A alternativa A deixa João feliz no segundo caso; B e D começam com ¬Q (Maria não vai), embora nas duas situações da sentença Maria vá ao aniversário; e E deixa Maria feliz no primeiro caso e João feliz no segundo, contrariando o enunciado.

Fonte: Questão 29 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000181', '50000000-0000-0000-0023-000000000037', '((Q → (P ∧ R)) → ¬S) ∨ ((¬P → (Q ∧ S)) → R)', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000182', '50000000-0000-0000-0023-000000000037', '((¬Q → (P ∧ R)) → S) ∨ ((P → (Q ∧ S)) → ¬R)', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000183', '50000000-0000-0000-0023-000000000037', '((Q → (P ∧ R)) → ¬S) ∨ ((¬P → (Q ∧ S)) → ¬R)', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000184', '50000000-0000-0000-0023-000000000037', '((¬Q → (P ∧ R)) → ¬S) ∨ ((¬P → (Q ∧ S)) → ¬R)', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000185', '50000000-0000-0000-0023-000000000037', '((Q → (P ∧ R)) → S) ∨ ((¬P → (Q ∧ S)) → R)', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000038', '40000000-0000-0000-0023-000000000004', 'Um mercado que comercializa alimentos hortifrutigranjeiros faz compras diárias de diversas fazendas e enfrenta prejuízos decorrentes da falta de controle relacionada ao prazo de validade de seus produtos. Para resolver esse problema, o proprietário resolve investir em informatização, que proporcionará o controle do prazo de validade a partir da data da compra do produto. A modelagem de dados proposta pelo profissional contratado apresenta três tabelas, ilustradas a seguir, sendo que o atributo Código nas tabelas Produto e Fazenda são unívocos.

Tabela Produto: Código | Tipo de Produto | Descrição
Tabela Estoque: Produto | Fazenda | Data da compra | Validade do Produto | Quantidade
Tabela Fazenda: Código | Nome | Endereço | Telefone

A partir das informações acima, é correto concluir que', 6, 'A modelagem resolve o relacionamento muitos-para-muitos entre Produto e Fazenda com a tabela associativa Estoque, o que gera dois relacionamentos um-para-muitos: Produto–Estoque e Fazenda–Estoque. Assim, a alternativa A está correta. B erra porque o campo Produto de Estoque corresponde a Código de Produto e deve fazer parte da chave; C erra porque Fazenda é apenas parte da chave primária; D erra porque Código em Produto identifica o produto, e não a fazenda; E erra porque a chave de Estoque precisa ser {produto, fazenda, data da compra}, para permitir registrar compras em dias diferentes e controlar a validade.

Fonte: Questão 34 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000186', '50000000-0000-0000-0023-000000000038', 'o relacionamento entre as tabelas Produto e Estoque é do tipo um-para-muitos.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000187', '50000000-0000-0000-0023-000000000038', 'o campo Produto na tabela Estoque não pode fazer parte da chave nesta tabela e corresponde ao campo Descrição na tabela Produto.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000188', '50000000-0000-0000-0023-000000000038', 'o campo Fazenda na tabela Estoque deverá ser a chave primária nesta tabela e corresponde ao campo Código na tabela Fazenda.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000189', '50000000-0000-0000-0023-000000000038', 'o campo Código é chave primária na tabela Produto e identifica a fazenda fornecedora do produto.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000190', '50000000-0000-0000-0023-000000000038', 'a tupla {produto, fazenda} deverá ser usada como a chave primária da tabela Estoque.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000039', '40000000-0000-0000-0023-000000000004', 'Leia o algoritmo a seguir.

1 funcao busca(V[0..9] : inteiro, K : inteiro): inteiro
2 variaveis
3   C, F, K, M : inteiro
4 inicio
5   F ← 9
6   [________________________]
7   enquanto((V[M] <> K) ou (F > C))
8     [________________________]
9     se(K < V[M]) entao
10      F ← M - 1;
11    senao
12      [________________________]
13  fim enquanto
14  se(V[M] <> K) entao
15    retorne(0)
16  senao
17    retorne(M)
18  fim se
19 fim

O algoritmo representado pelo pseudocódigo acima está incompleto, pois faltam 3 linhas de código. A função busca desse algoritmo recebe um vetor ordenado de forma crescente e um valor a ser pesquisado. A partir disso, essa função verificará se o número armazenado no ponto mediano do vetor é o número procurado. Se for o número procurado, retornará o índice da posição do elemento no vetor e encerrará a busca. Se não for, a função segmentará o vetor em duas partes a partir do ponto mediano, escolherá o segmento no qual o valor procurado está inserido, e o processo se repetirá. A partir dessas informações, assinale a opção que contém os comandos que completam, respectivamente, as linhas 6, 8 e 12 do algoritmo.

Nota editorial: o pseudocódigo é reproduzido como no original (Enade 2008), em que a condição da linha 7 usa “ou”. A questão avalia apenas os comandos que completam as linhas 6, 8 e 12; considere que a busca termina ao encontrar K, como descrito no enunciado.', 7, 'O material indica A: inicialização de C em 0, cálculo da mediana na linha 8 e incremento de C na linha 12.

Fonte: Questão 22 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000191', '50000000-0000-0000-0023-000000000039', 'C ← 0
M ← (C + F)/2
C ← M + 1', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000192', '50000000-0000-0000-0023-000000000039', 'C ← 1
M ← (C + F)/2
C ← M - 1', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000193', '50000000-0000-0000-0023-000000000039', 'C ← 0
C ← M + 1
M ← (C + F)/2', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000194', '50000000-0000-0000-0023-000000000039', 'C ← 1
C ← M + 1
M ← (C + F)/2', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000195', '50000000-0000-0000-0023-000000000039', 'C ← 1
M ← (C + F)/2
C ← M + 1', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000040', '40000000-0000-0000-0023-000000000004', 'Com relação ao valor lógico, avalie as afirmativas.

I. ¬(p ∧ ¬q)
II. p → (q → p)
III. (p ∨ ¬q) → ¬p
IV. (p ∧ q) ∨ (¬p ∧ ¬q)

É tautologia apenas o que se afirma em', 8, 'Somente p → (q → p) é verdadeira para todas as combinações dos valores lógicos.

Fonte: Questão 19 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000196', '50000000-0000-0000-0023-000000000040', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000197', '50000000-0000-0000-0023-000000000040', 'II.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000198', '50000000-0000-0000-0023-000000000040', 'I e III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000199', '50000000-0000-0000-0023-000000000040', 'II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000200', '50000000-0000-0000-0023-000000000040', 'III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000041', '40000000-0000-0000-0023-000000000004', 'A pilha é uma estrutura de dados que permite a inserção/remoção de itens dinamicamente seguindo a norma de último a entrar, primeiro a sair. Suponha que para uma estrutura de dados, tipo pilha, são definidos os comandos:

- PUSH (p, n): Empilha um número “n” em uma estrutura de dados do tipo pilha “p”;
-
POP (p): Desempilha o elemento no topo da pilha. Considere que, em uma estrutura de dados tipo pilha “p”, inicialmente vazia, sejam executados os seguintes comandos
PUSH (p, 10)
PUSH (p, 5)
PUSH (p, 3)
PUSH (p, 40)
POP (p)
PUSH (p, 11)
PUSH (p, 4)
PUSH (p, 7)
POP (p)
POP (p) Após a execução dos comandos, o elemento no topo da pilha “p” e a soma dos elementos armazenados na pilha “p” são, respectivamente,', 9, 'A pilha termina com 10, 5, 3 e 11: topo 11 e soma 29.

Fonte: Questão 29 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000201', '50000000-0000-0000-0023-000000000041', '11 e 29.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000202', '50000000-0000-0000-0023-000000000041', '11 e 80.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000203', '50000000-0000-0000-0023-000000000041', '4 e 80.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000204', '50000000-0000-0000-0023-000000000041', '7 e 29.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000205', '50000000-0000-0000-0023-000000000041', '7 e 40.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000042', '40000000-0000-0000-0023-000000000004', 'Para fins estatísticos, uma empresa precisa armazenar os trajetos que seus representantes comerciais percorrem entre pontos de venda. É importante que para cada local visitado sejam armazenadas, além da informação do próprio local, o local de origem do representante (ponto de venda anterior), o local de destino (ponto de venda posterior), as distâncias percorridas e os tempos de viagem. Esse procedimento permite que estes trajetos possam ser analisados, de forma rápida, do local de origem ao local de destino, bem como no sentido inverso, do local de destino (final do trajeto) ao local de origem (início do trajeto). O analista responsável pelo sistema, que utilizará os dados armazenados e produzirá os relatórios estatísticos, projetou o seguinte esboço de uma classe que representa um ponto de venda:

public class Local {
private String nome_estabelecimento;
private String endereco;
private Local origem;
private Local destino;
private float distancia_origem;
private float tempo_origem;
}
A respeito do esboço da classe, avalie as afirmativas.

I. O esboço acima representa uma lista duplamente encadeada.

II. A utilização de um nó de uma estrutura de dados do tipo árvore de busca multivias de grau três seria a solução ideal para o problema porque providenciaria a economia de recursos de memória e de disco.

III. A utilização de uma árvore de pesquisa binária para a solução do problema é normal, desde que o atributo de ordenação da árvore seja distancia_origem. É correto o que se afirma em', 10, 'As referências origem e destino para objetos Local permitem percorrer uma lista duplamente encadeada em ambos os sentidos.

Fonte: Questão 14 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000206', '50000000-0000-0000-0023-000000000042', 'I, apenas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000207', '50000000-0000-0000-0023-000000000042', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000208', '50000000-0000-0000-0023-000000000042', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000209', '50000000-0000-0000-0023-000000000042', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000210', '50000000-0000-0000-0023-000000000042', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000043', '40000000-0000-0000-0023-000000000004', 'Leia o texto a seguir. Uma função é denominada recursiva quando ela é chamada novamente dentro de seu corpo. Implementações recursivas tendem a ser menos eficientes, porém facilitam a codificação e seu entendimento. CELES, W.; CERQUEIRA, R.; RANGEL, J. L. Introdução a estrutura de dados. Rio de Janeiro, 2004 (com adaptações).

Considere a função recursiva f(), a qual foi escrita em linguagem C:

1 int f( int v[], int n){
2 if(n == 0)
3 return 0;
4 else{
5 int s;
6 s = f(v, n-1);
7 if( v[n-1] > 0 ) s = s + v[n-1];
8 return s;
9 }
10 }
Suponha que a função f() é acionada com os seguintes parâmetros de entrada: f({2,-4,7,0,-1,4},6); Nesse caso, o valor de retorno da função f() será', 11, 'A função soma apenas os valores positivos: 2 + 7 + 4 = 13.

Fonte: Questão 16 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000211', '50000000-0000-0000-0023-000000000043', '8.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000212', '50000000-0000-0000-0023-000000000043', '10.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000213', '50000000-0000-0000-0023-000000000043', '13.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000214', '50000000-0000-0000-0023-000000000043', '15.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000215', '50000000-0000-0000-0023-000000000043', '18.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000044', '40000000-0000-0000-0023-000000000004', 'Existem várias maneiras de se percorrer uma árvore binária. A função a seguir, escrita em pseudocódigo, percorre uma árvore na ordem esquerda-raiz-direita, conhecida por varredura e-r-d recursiva. A função erd() recebe por parâmetro a raiz r de uma árvore e faz uso de seus elementos esq, dir e cont, que representam, respectivamente, ponteiros para uma subárvore à esquerda de r, uma subárvore à direita de r e o conteúdo de r.

função erd( árvore r)
{
se( r != NULO )
{
erd( r->esq);
escreva(r->conteúdo);
erd(r->dir);
}
}
Considere a árvore binária a seguir.

A sequência correta de exibição do conteúdo da árvore utilizando a função erd() é:', 12, 'O percurso esquerda-raiz-direita produz 0, 3, 1, 5, 7, 8, 2.

Fonte: Questão 20 – Enade 2014.', '/assets/question-t06-q06.png', 'Árvore com raiz 5. Filho esquerdo 3 e filho direito 8. O nó 3 tem filho esquerdo 0 e direito 1; o nó 8 tem filho esquerdo 7 e direito 2.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000216', '50000000-0000-0000-0023-000000000044', '5,3,8,0,1,7,2.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000217', '50000000-0000-0000-0023-000000000044', '0,1,7,2,3,8,5.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000218', '50000000-0000-0000-0023-000000000044', '0,3,5,1,7,8,2.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000219', '50000000-0000-0000-0023-000000000044', '0,3,1,5,7,8,2.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000220', '50000000-0000-0000-0023-000000000044', '2,7,8,5,0,3,1.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000045', '40000000-0000-0000-0023-000000000004', 'O modelo de entidade relacionamento apresentado, representa, de forma sucinta, uma solução para persistência de dados de uma biblioteca. Considerando que um livro está emprestado quando possuir um registro vinculado a ele na tabela "Empréstimo", e essa tupla não possuir valor na coluna "data_dev", o comando SQL que deve ser utilizado para listar os títulos dos livros disponíveis para empréstimo é:', 13, 'EXCEPT retira dos títulos existentes aqueles com empréstimos cuja data de devolução é nula.

Fonte: Questão 11 – Enade 2014.', '/assets/question-t06-q07.png', 'Modelo da biblioteca: Livro tem liv_cod int [PK], titulo varchar e autor_cod int [FK]; Autor tem aut_cod int [PK] e nome varchar. Empréstimo tem emp_cod int [PK], data_emp date, data_dev date, aluno_mat int [FK] e livro_cod int [FK]. Aluno tem matricula int [PK], nome varchar e data_nasc date. Autor associa-se a zero ou vários livros; Livro e Aluno associam-se, cada um, a zero ou vários empréstimos.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000221', '50000000-0000-0000-0023-000000000045', 'select titulo from livro except select l.titulo from emprestimo e inner join livro l on e.livro_cod = l.liv_cod where e.data_dev is null', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000222', '50000000-0000-0000-0023-000000000045', 'select titulo from livro union select l.titulo from emprestimo e inner join livro l on e.livro_cod = l.liv_cod where e.data_dev is null', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000223', '50000000-0000-0000-0023-000000000045', 'select titulo from livro except select l.titulo from emprestimo e inner join livro l on e.livro_cod = l.liv_cod where e.data_dev is not null', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000224', '50000000-0000-0000-0023-000000000045', 'select titulo from livro union select l.titulo from emprestimo e left join livro l on e.livro_cod = l.liv_cod where e.data_dev is null', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000225', '50000000-0000-0000-0023-000000000045', 'select titulo from livro except select l.titulo from emprestimo e right join livro l on e.livro_cod = l.liv_cod where e.data_dev is not null', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000005', '10000000-0000-0000-0000-000000000002', 'Banco de questões — Parte 2');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000046', '40000000-0000-0000-0023-000000000005', 'Leia o texto a seguir. O modelo relacional representa o banco de dados como uma coleção de relações (tabelas). Na terminologia formal do modelo relacional, uma linha é chamada de "tupla", o título da coluna é denominado "atributo" e a tabela é chamada de "relação". O tipo de dado que descreve os tipos de valores que podem aparecer em cada coluna é denominado "domínio". Um banco de dados relacional pode impor vários tipos de restrições nos dados armazenados. ELMASRI, R. NAVATHE, S. B. Sistema de Banco de Dados: Fundamentos e Aplicações. Rio de Janeiro: LTC, 2002.

Restrições que permitem controlar situações como, por exemplo, "o salário de um empregado não deve exceder o salário do supervisor do empregado" e utilizam mecanismos chamados triggers (gatilhos) na sua implementação, são do tipo', 1, 'A condição salarial é uma regra de negócio e constitui uma restrição de integridade semântica.

Fonte: Questão 22 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000226', '50000000-0000-0000-0023-000000000046', 'restrições de domínio.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000227', '50000000-0000-0000-0023-000000000046', 'restrições de unicidade.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000228', '50000000-0000-0000-0023-000000000046', 'restrições de integridade referencial.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000229', '50000000-0000-0000-0023-000000000046', 'restrições de integridade da entidade.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000230', '50000000-0000-0000-0023-000000000046', 'restrições de integridade semântica.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000047', '40000000-0000-0000-0023-000000000005', 'José discutindo futebol com João declarou que se o time X venceu o último jogo, então o time Y é campeão. João depois de algumas horas descobriu que a declaração era falsa. Em consequência, teve certeza de que é verdade que', 2, 'Uma condicional é falsa somente quando seu antecedente é verdadeiro e seu consequente é falso.

Fonte: Questão 35 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000231', '50000000-0000-0000-0023-000000000047', 'o time X não venceu o último jogo e o time Y é campeão.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000232', '50000000-0000-0000-0023-000000000047', 'o time X venceu o último jogo e o time Y não é campeão.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000233', '50000000-0000-0000-0023-000000000047', 'ou o time X não venceu o último jogo ou o time Y é campeão.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000234', '50000000-0000-0000-0023-000000000047', 'o time X não venceu o último jogo e o time Y não é campeão.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000235', '50000000-0000-0000-0023-000000000047', 'se o time Y não é campeão, então o time X não venceu o último jogo.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000048', '40000000-0000-0000-0023-000000000005', 'Em uma pesquisa de satisfação com notas de 0 a 10, sendo 0 muito insatisfeito e 10 muito satisfeito, uma empresa construiu uma tabela, mostrada a seguir, com o resumo das notas atribuídas pelos seus clientes aos serviços recebidos.

NOTA | QUANTIDADE DE CLIENTES
0 | 0
1 | 0
2 | 0
3 | 1
4 | 2
5 | 2
6 | 2
7 | 2
8 | 2
9 | 1
10 | 0

Considerando essa situação e as informações apresentadas, avalie as afirmativas.

I. A média das notas dos clientes é igual a 6,0.
II. A mediana das notas dos clientes é igual a 6,0.
III. A variância populacional é menor do que 3,0.
IV. O conjunto de dados é amodal.
V. Um cliente que atribuiu nota 3,0 encontra-se no 1º quartil.

É correto apenas o que se afirma em', 3, 'A média e a mediana são 6,0; a variância é 19/6, superior a 3, e o conjunto é multimodal. A nota 3 está no primeiro quartil.

Fonte: Questão 9 – Enade 2017 (com adaptações).', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000236', '50000000-0000-0000-0023-000000000048', 'I, II e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000237', '50000000-0000-0000-0023-000000000048', 'I, II e V.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000238', '50000000-0000-0000-0023-000000000048', 'I, III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000239', '50000000-0000-0000-0023-000000000048', 'II, IV e V.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000240', '50000000-0000-0000-0023-000000000048', 'III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000049', '40000000-0000-0000-0023-000000000005', 'O fragmento de código C++, a seguir, contém a implementação da inserção de um nó em uma árvore binária.

...
struct noArvore {
    int dado;
    noArvore *esquerda;
    noArvore *direita;
};
noArvore *insere(noArvore *arvore, int valor) {
    if (arvore == NULL) {
        arvore = new noArvore;
        arvore->esquerda = NULL;
        arvore->direita = NULL;
        arvore->dado = valor;
    } else if(valor < arvore->dado) {
        arvore->esquerda = insere (arvore->esquerda, valor);
    } else {
        arvore->direita = insere (arvore->direita, valor);
    }
    return(arvore);
}
...

Com base no exposto, assinale a opção que apresenta o fragmento de programa para imprimir os valores contidos nos nós, percorrendo a árvore em pré-ordem.', 4, 'O percurso em pré-ordem processa o nó atual, depois a subárvore esquerda e por fim a direita, verificando antes se o ponteiro é nulo.

Fonte: Questão 25 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000241', '50000000-0000-0000-0023-000000000049', 'void preorder(noArvore *raiz) {
    if (raiz != NULL) {
        cout << raiz->dado << " ";
        preorder(raiz->esquerda);
        preorder(raiz->direita);
    }
}', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000242', '50000000-0000-0000-0023-000000000049', 'void preorder(noArvore *raiz) {
    if (raiz != NULL) {
        preorder(raiz->direita);
        preorder(raiz->esquerda);
        cout << raiz->dado << " ";
    }
}', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000243', '50000000-0000-0000-0023-000000000049', 'void preorder(noArvore *raiz) {
    if (raiz != NULL) {
        preorder(raiz->esquerda);
        cout << raiz->dado << " ";
        preorder(raiz->direita);
    }
}', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000244', '50000000-0000-0000-0023-000000000049', 'void preorder(noArvore *raiz) {
    if (raiz != NULL) {
        preorder(raiz->esquerda);
        preorder(raiz->direita);
        cout << raiz->dado << " ";
    }
}', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000245', '50000000-0000-0000-0023-000000000049', 'void preorder(noArvore *raiz) {
    if (raiz != NULL) {
        preorder(raiz->direita);
        cout << raiz->dado << " ";
        preorder(raiz->esquerda);
    }
}', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000050', '40000000-0000-0000-0023-000000000005', 'Uma pesquisa está sendo realizada para identificar a renda média de um grupo de profissionais, em função de algumas variáveis de interesse. As variáveis utilizadas são "possui ensino superior", "possui pós-graduação" e "possui pelo menos 5 anos de experiência em sua área de atuação". Os conjuntos de pessoas representados por essas variáveis são denotados A, B e C, respectivamente. Dado que as variáveis não são mutuamente exclusivas, uma pessoa pode pertencer a mais de um conjunto. As expressões a seguir representam subconjuntos para os quais se deseja obter a renda médias das pessoas a eles pertencentes, tarefa que será realizada posteriormente.

Expressão 1: x ∈ A ∧ x ∉ (B ∪ C)
Expressão 2: x ∈ A − (B ∪ C)
Expressão 3: x ∈ A ∧ x ∈ B ∧ x ∈ C

Considere que, em função das expressões dadas, o seguinte programa em linguagem de programação C foi escrito, para que posteriormente se realize os cálculos desejados. Considere, ainda, que A, B e C são estruturas de dados apropriadamente definidas e que contém as pessoas exatamente como especificado. A função contem opera sobre elas e devolve um valor booleano, indicando se a pessoa apontada por p existe ou não na estrutura especificada.

void determina_renda (pessoa *p) {
/* condição 1 */
if (contem (A, p) && !contem (B, p) && !contem (C, p)) {
//renda será determinada posteriormente
}
/* condição 2 */
else if (contem (A, p) || contem (B, p) || contem (C, p)) {
//renda será determinada posteriormente
}
}
Com base nessa situação e nas informações apresentadas, assinale a opção correta.', 5, 'A condição 1 e as expressões 1 e 2 selecionam quem pertence a A, mas não pertence a B nem a C.

Fonte: Questão 29 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000246', '50000000-0000-0000-0023-000000000050', 'A condição 2 do programa é equivalente à expressão 3.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000247', '50000000-0000-0000-0023-000000000050', 'Pessoas com pós-graduação pertencem ao conjunto definido pela expressão 2.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000248', '50000000-0000-0000-0023-000000000050', 'A condição 1 do programa é verdadeira para todas as pessoas com ensino superior.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000249', '50000000-0000-0000-0023-000000000050', 'A condição 1 do programa e as expressões 1 e 2, que representam o mesmo subconjunto, são equivalentes.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000250', '50000000-0000-0000-0023-000000000050', 'A condição 2 do programa define o conjunto de pessoas que tem ensino superior, pós-graduação e pelo menos cinco anos de experiência em sua área de atuação.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000051', '40000000-0000-0000-0023-000000000005', 'Um cliente solicitou a uma empresa a criação de um banco de dados para armazenar o resultado de uma eleição presidencial, com dados sobre os partidos políticos, os candidatos e a votação obtida por cada candidato em cada unidade da federação. O seguinte diagrama de Entidade-Relacionamento foi elaborado como representação dos requisitos obtidos com o cliente.

As tabelas a seguir contêm os dados registrados a partir do resultado dessa eleição.

 | Partido | 

Número | Nome | Sigla
91 | Partido 1 | P1
92 | Partido 2 | P2
93 | Partido 3 | P3
94 | Partido 4 | P4
95 | Partido 5 | P5

 | Candidato

Número | Nome
91 | Candidato 1
92 | Candidato 2
93 | Candidato 3
94 | Candidato 4
95 | Candidato 5

 | Votação | 

Partido | Votos | Estado
91 | 12345 | AC
91 | 98323 | PE
91 | 1726453 | SP
92 | 98463 | AC
92 | 192837 | PE
92 | 4283747 | SP
93 | 16253 | AC
93 | 293845 | PE
93 | 6253745 | SP
94 | 98372 | AC
94 | 598333 | PE
94 | 8271347 | SP
95 | 46837 | AC
95 | 327264 | PE
95 | 5938374 | SP

Com base nas informações e na situação apresentada, qual o comando SQL que seleciona corretamente os nomes dos candidatos, seus partidos e o total de votos de cada partido nessa eleição?', 6, 'A consulta correta usa SUM para somar os votos e GROUP BY para agrupar os resultados pelos nomes do candidato e do partido.

Fonte: Questão 32 – Enade 2017.', '/assets/question-t11-q03.png', 'Diagrama com Candidato, Partido e Votação. Candidato tem numero, sublinhado tracejado, e nome. Partido tem numero sublinhado, nome e sigla. Candidato e Partido ligam-se por Filia, com 1 em cada lado. Partido e Votação ligam-se por Possui, com 1 junto a Partido e N junto a Votação. Votação tem partido sublinhado tracejado, votos e estado sublinhado.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000251', '50000000-0000-0000-0023-000000000051', 'SELECT c.nome, p.nome, SUM(v.votos) FROM Partido p, Candidato c, Votacao v WHERE
c.numero = p.numero and v.partido = c.numero;', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000252', '50000000-0000-0000-0023-000000000051', 'SELECT c.nome, p.nome, COUNT(v.votos) FROM Partido p, Candidato c, Votacao v WHERE
c.numero = p.numero and v.partido = c.numero GROUP BY c.nome, p.nome;', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000253', '50000000-0000-0000-0023-000000000051', 'SELECT c.nome, p.nome, SUM(v.votos) FROM Partido p, Candidato c, Votacao v WHERE
c.numero = p.numero and v.partido = c.numero GROUP BY c.nome, p.nome;', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000254', '50000000-0000-0000-0023-000000000051', 'SELECT c.nome, p.nome, v.votos FROM Partido p, Candidato c, Votacao v WHERE c.numero = p.numero and v.partido = c.numero GROUP BY c.nome, p.nome, SUM(v.votos);', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000255', '50000000-0000-0000-0023-000000000051', 'SELECT c.nome, p.nome, COUNT(v.votos) FROM Partido p, Candidato c, Votacao v WHERE
c.numero = p.numero and v.partido = c.numero GROUP BY c.nome, p.nome, v.votos;', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000052', '40000000-0000-0000-0023-000000000005', 'Leia o texto a seguir. A ordenação por inserção funciona de modo semelhante à forma como algumas pessoas ordenam cartas de baralho. Inicia-se com a mão esquerda vazia e as cartas empilhadas na mesa. Remove-se da pilha uma carta de cada vez, inserindo-a na posição correta na mão esquerda. Para se identificar a posição correta de uma carta, deve-se compará-la com as cartas presentes na mão esquerda, no sentido da direita para a esquerda. Em todos os momentos, as cartas na mão esquerda estão ordenadas, tendo sido obtidas no topo da pilha da mesa. CORMEN, T. H. et al. Introduction to algorithms. 3. ed. Cambridge: The MIT Press, 2009 (com adaptações). Um programador implementou um algoritmo de ordenação semelhante à forma de ordenação de cartas descrita no texto. Ao realizar um teste com um vetor de nove posições (vetor[1..9]), verificou que o algoritmo não funcionava corretamente.

01 para i <-2 até 9 faça
02 valor <-vetor[i]
03 j <-i – 1
04 enquanto ((j >= 1) e (valor < vetor[j])) faça
05 vetor[i] <-vetor[j]
06 j <-j – 1
07 se (j = 0) então
08 interrompa
09 fim se
10 fim enquanto
11 vetor[j + 1] <-valor
12 fim para
Com base nessas informações, assinale a opção em que se apresentam a linha e o respectivo comando a ser substituído, para que o algoritmo ordene corretamente um vetor de inteiros de forma crescente.', 7, 'A linha 05 deve deslocar vetor[j] para vetor[j+1], preservando a posição da chave para a inserção ao fim do laço.

Fonte: Questão 33 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000256', '50000000-0000-0000-0023-000000000052', 'Linha 01; para i <- 1 até 9 faça', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000257', '50000000-0000-0000-0023-000000000052', 'Linha 03; j <- i', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000258', '50000000-0000-0000-0023-000000000052', 'Linha 04; enquanto ((j >= 1) ou (valor < vetor[j])) faça', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000259', '50000000-0000-0000-0023-000000000052', 'Linha 05; vetor[j+1] <- vetor[j]', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000260', '50000000-0000-0000-0023-000000000052', 'Linha 11; vetor[j] <- valor', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000053', '40000000-0000-0000-0023-000000000005', 'Sistemas especialistas são aqueles que fazem uso intensivo do conhecimento especializado para resolver problemas de modo semelhante àquele de um especialista humano. Uma das diversas utilizações de sistemas especialistas é na elaboração de diagnósticos destinados a inferir sobre o mau funcionamento de um sistema, a partir de observações, de modo a prescrever soluções para a anomalia detectada. A medicina, atualmente, já se beneficia do uso de sistemas especialistas em conjunto com técnicas de inferência estatística. Uma das formas de trabalhar com sistemas especialistas é por meio do uso de “regras de produção”, que são instruções do tipo “se-então”. As regras de produção aplicam-se à memória de trabalho, que contém dados, e se tiverem êxito, contribuirão com alguma nova informação para a memória. A metodologia de trabalho de um médico do serviço de emergência inclui a utilização de um sistema especialista para diagnóstico de dengue, para o qual se encontra a seguinte regra de produção.

Se ((temperatura > 38º) e (dores musculares intensas))
então (quadro de dengue, com 70% de chance);
senão (quadro de resfriado comum com 30% de chance);

Levando em conta a regra de produção do sistema especialista utilizado pelo médico, é correto afirmar que', 8, 'A regra atribui probabilidade de 70% de dengue a cada pessoa que apresenta os dois sintomas, sem garantir uma contagem exata.

Fonte: Questão 34 – Enade 2021 (com adaptações).', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000261', '50000000-0000-0000-0023-000000000053', 'cada pessoa que procura atendimento apresentando ambos os sintomas, possui a probabilidade “0,7” de estar contaminada pela dengue.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000262', '50000000-0000-0000-0023-000000000053', 'se 50 pessoas procurarem o atendimento apresentando pelo menos um dos dois sintomas, provavelmente 15 pessoas estarão com resfriado comum.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000263', '50000000-0000-0000-0023-000000000053', 'se 100 pessoas procurarem o atendimento apresentando ambos os sintomas, a quantidade de pessoas com dengue será igual a 70.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000264', '50000000-0000-0000-0023-000000000053', 'cada pessoa que chega apresentando um dos dois sintomas estará com resfriado comum.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000265', '50000000-0000-0000-0023-000000000053', 'a cada 100 pessoas que procuram atendimento, no máximo 30 estarão doentes.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000054', '40000000-0000-0000-0023-000000000005', 'Uma equipe de matemáticos foi contratada para proceder com a análise e especificação de critérios para a identificação de potenciais clientes para uma empresa de seguros. Após a análise, a equipe determinou que se deve considerar as seguintes variáveis:

a) ser maior de idade.
b) possuir residência própria ou não.
c) possuir algum parente que já possui seguro da companhia.

Em função da análise realizada, a companhia pretende estipular a viabilidade ou não do seguro, além de decidir seu preço. A equipe contratada modelou cada variável identificada utilizando as seguintes funções booleanas.

• I(x): função que verifica se a pessoa x é maior de idade.
• R(x): função que verifica se a pessoa x possui residência própria.
• P(x, y): função que verifica se as pessoas x e y são parentes.
• S(x): função que verifica se a pessoa x já possui seguro da companhia.

Após essa modelagem matemática, a seguinte tabela foi obtida. Ela expressa, utilizando a notação de lógica quantitativa, os critérios para estabelecimento de viabilidade e eventuais preços de seguros a serem concedidos.

Critério | Resultado
¬I(x) | Inviável
I(x) ∧ R(x) ∧ ∃y(S(y) ∧ P(x, y)) | Viável, preço: R$200,00
I(x) ∧ ¬R(x) ∧ ∃y(S(y) ∧ P(x, y)) | Viável, preço: R$300,00
¬I(x) ∨ (R(x) ∧ I(x)) | Viável, preço: R$500,00

A tabela foi repassada à equipe de programadores, cenário comum em que profissionais de diferentes áreas do conhecimento devem interagir a fim de obter as soluções desejadas. A solução foi implementada utilizando a linguagem C. Considere que as funções I e R foram escritas e são booleanas, operando de acordo com a definição dada pela equipe. A função “obtem” encapsula o funcionamento das funções P e S. Ela percorre a base de dados da companhia e obtém um parente da pessoa apontada por “p” que possua o seguro, caso exista. Caso contrário, ela devolve NULL.

void obtem_resultado (pessoa * p){
    pessoa*y = NULL;
    if(!I(p))
        printf(“Inviável”);
    else if(I(p)&&R(p)&&y=obtem(p))
        printf(“Viável,preço:R$200”);
    else if(I(p)&&!R(p)&&y=obtem(p))
        printf(“Viável,preço:R$300”);
    else if(!I(p)||(R(p)&&I(p)))
        printf(“Viável,preço:“R$500”);
}

Considerando as informações apresentadas, avalie as afirmativas.

I. A tabela apresentada é ambígua, pois há pessoas para as quais a análise resultaria em dois resultados diferentes.
II. Embora a tabela seja ambígua, não existe a possibilidade de o programa exibir mais de um resultado para uma pessoa.
III. Segundo a tabela, não existe a possibilidade de pessoas sem residência própria serem contempladas com o seguro.
IV. Segundo o funcionamento do programa, o seguro para uma pessoa menor de idade e sem residência própria é viável e lhe custará R$500.
É correto apenas o que se afirma em

Nota editorial: o código é reproduzido como no original (Enade 2021), inclusive as condições com y=obtem(p) sem parênteses e as aspas extras na última mensagem. Considere a intenção descrita no texto: y recebe o parente segurado devolvido por obtem, e a condição é verdadeira quando ele existe.', 9, 'A tabela é ambígua, mas a cadeia if/else if seleciona somente um resultado; apenas I e II estão corretas.

Fonte: Questão 35 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000266', '50000000-0000-0000-0023-000000000054', 'I e II.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000267', '50000000-0000-0000-0023-000000000054', 'II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000268', '50000000-0000-0000-0023-000000000054', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000269', '50000000-0000-0000-0023-000000000054', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000270', '50000000-0000-0000-0023-000000000054', 'I, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000055', '40000000-0000-0000-0023-000000000005', 'Leia o texto a seguir. Um algoritmo é qualquer procedimento computacional bem definido que toma algum valor ou conjunto de valores como entrada e produz algum valor ou conjunto de valores como saída. CORMEN, T. H. et al. Algoritmos: teoria e prática. Rio de Janeiro: Elsevier, 2002 (com adaptações). Considere o algoritmo abaixo.

Algoritmo Calcular
var
mat [1..3][1..5] de inteiro =
{{1, 2, -1, 2, 3}, {1, -3, 4, 2, 0}, {-3, 5, 2, 3, 4}}
sl[1..3] de inteiro = {0, 0, 0}
x, i, j : inteiro
x <- 0
início
para i <- 1 até 3 faça
    para j <- 1 até 5 faça
        sl[i] <- sl[i] + mat[i][j]
    fimpara
    x <- x + sl[i]
fimpara
imprima x
fim

No fim da execução do código apresentado, será exibido o valor', 10, 'As somas das três linhas são 7, 4 e 11, acumuladas em x, resultando em 22.

Fonte: Questão 29 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000271', '50000000-0000-0000-0023-000000000055', '4.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000272', '50000000-0000-0000-0023-000000000055', '7.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000273', '50000000-0000-0000-0023-000000000055', '11.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000274', '50000000-0000-0000-0023-000000000055', '22.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000275', '50000000-0000-0000-0023-000000000055', '30.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000056', '40000000-0000-0000-0023-000000000005', 'Uma fábrica adquiriu máquinas de costura industrial para a produção de jogos de toalhas de mesa e guardanapos de tecido com estampas quadriculadas. Cada quadrículo tem tamanho padrão de 5 cm X 5 cm. Para a configuração da costura, é preciso um programa de computador para criar um molde em que sejam informadas as quantidades de quadrículos por comprimento e por largura, além do desenho da estampa a ser costurada. Por exemplo, para um guardanapo de tecido que tenha 30 cm X 30 cm, com uma estampa representada pelo caractere “#”, o molde a seguir precisa ser criado.

Como uma toalha pode ter, no máximo, 250 cm de comprimento e 200 cm de largura, o programador declarou uma matriz char molde[40][50] para ser possível representar moldes cujas medidas compreendam esses limites. Ele também implementou, entre outras, as seguintes funções:

- criar_molde, para a qual os seguintes parâmetros são esperados, nessa ordem: uma referência à matriz molde, o comprimento e a largura do tecido (em quantidades de quadrículos) e o caractere que representa a estampa;
- alternar_estampa, que tem a tarefa de controlar a disposição alternada das estampas no molde.

Considerando o cenário descrito, que alternativa a seguir apresenta a implementação correta das funções criar_molde e alternar_estampa?

Nota editorial: como no original (Enade 2021), as alternativas D e E escrevem “próxima” com acento; considere que se trata da variável proxima declarada na função.', 11, 'O material marca D: passagem por referência e atualização de proxima ao fim da linha permitem alternar a estampa.

Fonte: Questão 10 – Enade 2021.', '/assets/question-t13-q07.png', 'Molde de guardanapo de 30 cm x 30 cm em grade de 6 x 6 quadrículos de 5 cm. Na 1ª linha a estampa # ocupa as colunas 2, 4 e 6; na 2ª, as colunas 1, 3 e 5; o padrão alterna assim até a 6ª linha, formando um xadrez que começa com espaço na primeira célula.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000276', '50000000-0000-0000-0023-000000000056', 'char alternar_estampa(char estampa, char *proxima) {
    *proxima = *proxima == estampa ? '' '' : estampa;
    return *proxima;
}
void criar_molde(char molde[][50], int c, int l, char estampa) {
    char proxima = estampa;
    for (int i = 0; i < l; i++)
        for (int j = 0; j < c; j++)
            molde[i][j] = alternar_estampa(estampa, &proxima);
}', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000277', '50000000-0000-0000-0023-000000000056', 'char alternar_estampa(char estampa, char proxima) {
    proxima = proxima == estampa ? '' '' : estampa;
    return proxima;
}
void criar_molde(char molde[][50], int c, int l, char estampa) {
    char proxima = estampa;
    for (int i = 0; i < l; i++)
        for (int j = 0; j < c; j++)
            molde[i][j] = alternar_estampa(estampa, proxima);
}', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000278', '50000000-0000-0000-0023-000000000056', 'char alternar_estampa(char estampa, char *proxima) {
    *proxima = *proxima == estampa ? '' '' : estampa;
}
void criar_molde(char molde[][50], int c, int l, char estampa) {
    char proxima = estampa;
    for (int i = 0; i < l; i++)
        for (int j = 0; j < c; j++)
            molde[i][j] = alternar_estampa(estampa, &proxima);
}', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000279', '50000000-0000-0000-0023-000000000056', 'char alternar_estampa(char estampa, char *proxima) {
    *proxima = *proxima == estampa ? '' '' : estampa;
    return *proxima;
}
void criar_molde(char molde[][50], int c, int l, char estampa) {
    char proxima = estampa;
    for (int i = 0; i < l; i++) {
        for (int j = 0; j < c; j++)
            molde[i][j] = alternar_estampa(estampa, &proxima);
        próxima = molde[i][0];
    }
}', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000280', '50000000-0000-0000-0023-000000000056', 'char alternar_estampa(char estampa, char proxima) {
    proxima = proxima == estampa ? '' '' : estampa;
    return proxima;
}
void criar_molde(char molde[][50], int c, int l, char estampa) {
    char proxima = estampa;
    for (int i = 0; i < l; i++) {
        for (int j = 0; j < c; j++)
            molde[i][j] = alternar_estampa(estampa, proxima);
        próxima = molde[i][0];
    }
}', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000057', '40000000-0000-0000-0023-000000000005', 'Leia o texto a seguir. A etapa de definição de requisitos é voltada para estabelecer quais as funções são requeridas pelo sistema e as restrições sobre a operação e o desenvolvimento do software. Os requisitos de software podem ser classificados como requisitos funcionais e não funcionais. SOMMERVILLE, 
I. Engenharia de Software, 10. ed. São Paulo: Pearson Education, 2019 (com adaptações). Considerando as informações do texto, assinale a alternativa em que o item é um requisito funcional.', 12, 'Emitir relatórios periódicos é uma funcionalidade do software; as demais opções descrevem restrições.

Fonte: Questão 9 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000281', '50000000-0000-0000-0023-000000000057', 'O software deve ser operacionalizado no sistema Linux.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000282', '50000000-0000-0000-0023-000000000057', 'O tempo de desenvolvimento não deve ultrapassar seis meses.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000283', '50000000-0000-0000-0023-000000000057', 'O software deve emitir relatórios de compras a cada quinze dias.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000284', '50000000-0000-0000-0023-000000000057', 'O tempo de resposta do sistema não deve ultrapassar 30 segundos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000285', '50000000-0000-0000-0023-000000000057', 'A base de dados deve ser protegida para acesso apenas de usuários autorizados.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000058', '40000000-0000-0000-0023-000000000005', 'Uma fábrica de software está realizando entrevistas para contratação de um profissional que esteja alinhado às exigências do atual mundo corporativo. Sabe-se que processos ágeis de desenvolvimento têm se tornado essenciais para empresas que desejam realizar entregas rápidas e frequentes de produtos e/ou serviços de software. Essa empresa possui uma equipe de desenvolvimento que faz uso de processos ágeis como o Scrum e eXtreme Programming (XP) e o acompanhamento por meio do quadro Kanban. Sendo assim, um conjunto de características deve ser verificado durante a entrevista para garantir que o candidato a ser contratado possua conhecimentos necessários para atuar juntamente a esta equipe. Com base no texto e nos processos ágeis de desenvolvimento de software, avalie as afirmativas.

I. Métodos ágeis são baseados em ciclos iterativo e incremental que se concentram no desenvolvimento rápido e na flexibilidade às mudanças, com a participação do cliente no processo de software. 
II. Uma forte característica da XP é a garantia da qualidade do código produzido e, para isso, os desenvolvedores produzem testes automatizados antes mesmo de codificar uma funcionalidade. 
III. O planejamento no Scrum é baseado na elaboração dos itens do product backlog, que é uma lista de funcionalidades desejadas pelo cliente, sendo o Scrum Master o responsável por gerenciá-lo. 
IV. O quadro Kanban permite monitorar a evolução das tarefas necessárias durante o processo ágil de desenvolvimento de software, possibilitando um acompanhamento de forma visual das atividades em construção. É correto apenas o que se afirma em', 13, 'I, II e IV estão corretas. No Scrum, o Product Owner, não o Scrum Master, gerencia o product backlog.

Fonte: Questão 12 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000286', '50000000-0000-0000-0023-000000000058', 'II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000287', '50000000-0000-0000-0023-000000000058', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000288', '50000000-0000-0000-0023-000000000058', 'I, II e IV.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000289', '50000000-0000-0000-0023-000000000058', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000290', '50000000-0000-0000-0023-000000000058', 'II, III e IV.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000006', '10000000-0000-0000-0000-000000000002', 'Banco de questões — Parte 3');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000059', '40000000-0000-0000-0023-000000000006', 'Uma determinada empresa do ramo de piscicultura solicitou a uma instituição especializada no desenvolvimento de softwares de gestão a construção de um sistema que fosse capaz de gerenciar o processo de criação dos peixes, que começava ainda na fase de alevinos, estendia-se para a engorda, finalizando na fase adulta com a venda do peixe. O sistema deveria disponibilizar funcionalidades para armazenar informações sobre toda a etapa da criação, mortandade e rações utilizadas na engorda dos peixes, viabilizando uma melhor tomada de decisão dos investidores. Como não havia nenhuma solução e a demanda por peixes estava aumentando, a empresa solicitou extrema urgência na construção da aplicação. Considerando o processo de desenvolvimento de software que deverá ser utilizado para construir o sistema mencionado no texto, avalie as afirmativas.

I. Para desenvolver o sistema, deve ser adotado um processo baseado no modelo cascata, pois ele se adapta melhor a cenários com muitas mudanças. 
II. Por se tratar de uma aplicação com escopo pequeno, o modelo espiral deverá ser utilizado no desenvolvimento do sistema solicitado, já que reduzirá riscos por meio da prototipação de especificações de cada fase dos peixes e diminuirá o tempo de entrega. 
III. O modelo incremental deve ser utilizado na construção do software descrito no cenário, já que partes do sistema referentes à fase inicial dos peixes poderiam ser disponibilizadas, enquanto as demais estão nas etapas de concepção e desenvolvimento. 
IV. Em razão da extrema urgência no desenvolvimento do software solicitado, a empresa deve elaborar seu processo utilizando o modelo RAD (Rapid Application Development). É correto apenas o que se afirma em', 1, 'O modelo incremental permite entregar partes do sistema, e RAD prioriza a entrega rápida; III e IV estão corretas.

Fonte: Questão 25 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000291', '50000000-0000-0000-0023-000000000059', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000292', '50000000-0000-0000-0023-000000000059', 'IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000293', '50000000-0000-0000-0023-000000000059', 'I e II.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000294', '50000000-0000-0000-0023-000000000059', 'II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000295', '50000000-0000-0000-0023-000000000059', 'III e IV.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000060', '40000000-0000-0000-0023-000000000006', 'Em razão da covid-19, muitos estabelecimentos viram no delivery uma forma de manter os negócios funcionando. As mudanças de hábitos dos brasileiros revelaram um aumento do interesse nesse tipo de serviço. Nesse contexto, um restaurante solicitou o desenvolvimento de um sistema web que possibilite gerenciar automaticamente os pedidos de entrega. O sistema foi projetado com base em tecnologias web e modelado com UML (Unified Modeling Language). Durante o processo de desenvolvimento, foram descritos alguns itens importantes que merecem atenção no processo de teste de software. Considere as seguintes descrições definidas pelo analista de teste:

1. Verificar se o método “Finalizar Pedido” da classe “Pedido” está funcionando corretamente.
2. Garantir que o sistema funcione corretamente em diferentes navegadores de internet.
3. O sistema deve passar por testes rigorosos na estrutura lógica interna do software.
4. O sistema deve garantir, no mínimo, o registro de 100 pedidos simultâneos.
5. O usuário deve testar o sistema em um ambiente controlado sob a supervisão dos desenvolvedores.

Considerando o texto e as descrições apresentadas, avalie as afirmativas.

I. A descrição 1 deve ser verificada com teste unitário. 
II. A descrição 2 deve ser executada com a abordagem caixa-branca. 
III. A descrição 3 deve ser executada com a abordagem caixa-preta. 
IV. A descrição 4 deve ser verificada com teste carga.

V. A descrição 5 deve ser classificada como teste alfa. É correto apenas o que se afirma em', 2, 'As descrições 1, 4 e 5 correspondem a teste unitário, de carga e alfa; I, IV e V estão corretas.

Fonte: Questão 24 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000296', '50000000-0000-0000-0023-000000000060', 'II e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000297', '50000000-0000-0000-0023-000000000060', 'I, II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000298', '50000000-0000-0000-0023-000000000060', 'I, III e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000299', '50000000-0000-0000-0023-000000000060', 'I, IV e V.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000300', '50000000-0000-0000-0023-000000000060', 'II, III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000061', '40000000-0000-0000-0023-000000000006', 'O modelo de dados relacional a seguir representa de forma simplificada o banco de dados para um sistema de informação bancário.

CATEGORIA_CLIENTE: COD_CATEGORIA_CLIENTE integer (pk); NOM_CATEGORIA_CLIENTE varchar(100)
CLIENTE: COD_CLIENTE integer (pk); NOM_CLIENTE varchar(100); NUM_CPF_CNPJ varchar(20); NUM_CELULAR varchar(20); DES_ENDERECO varchar(300); COD_CATEGORIA_CLIENTE integer (fk)
AGENCIA: NUM_AGENCIA integer (pk); NOM_AGENCIA varchar(100)
TIPO_CONTA: COD_TIPO_CONTA integer (pk); DES_TIPO_CONTA varchar(100)
CONTA: NUM_CONTA integer (pk); VAL_SALDO money; COD_TIPO_CONTA integer (fk1); COD_CLIENTE integer (fk2); NUM_AGENCIA integer (fk3)
TIPO_MOVIMENTACAO: COD_TIPO_MOVIMENTACAO integer (pk); DES_TIPO_MOVIMENTACAO varchar(200); VAL_TAXA money; IND_DEBITO_CREDITO char(1)
HISTORICO_MOVIMENTACAO: COD_HISTORICO_MOVIMENTACAO integer (pk); NUM_CONTA integer (fk1); COD_TIPO_MOVIMENTACAO integer (fk2); VAL_MOVIMENTACAO money; DTA_MOVIMENTACAO datetime

Usando a linguagem SQL (Structured Query Language), indique a consulta que recupera os nomes dos clientes e o valor médio movimentado por eles em sua conta até o momento. Primeiro devem ser exibidos os clientes com maior média de valor movimentado.

Nota editorial: como no original (Enade 2021), as consultas usam CL.NOME e HM.VAL_MOVIMENTADO para as colunas NOM_CLIENTE e VAL_MOVIMENTACAO do modelo; considere-as equivalentes.', 3, 'O material indica C, que usa AVG, agrupamento por código e nome do cliente e ordenação decrescente da média; há corrupção editorial registrada.

Fonte: Questão 17 – Enade 2021.', '/assets/question-t15-q06.png', 'Diagrama do modelo relacional bancário, com as sete tabelas e os relacionamentos transcritos no enunciado: cada cliente tem uma categoria e várias contas; cada conta tem um tipo, uma agência e vários registros no histórico de movimentação, cada um com um tipo de movimentação.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000301', '50000000-0000-0000-0023-000000000061', 'SELECT CL.NOME, HM.VAL_MOVIMENTADO
FROM CLIENTE CL
INNER JOIN CONTA CO ON CL.COD_CLIENTE = CO.COD_CLIENTE
INNER JOIN HISTORICO_MOVIMENTACAO HM ON CO.NUM_CONTA = HM.NUM_CONTA
ORDER BY HM.VAL_MOVIMENTADO', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000302', '50000000-0000-0000-0023-000000000061', 'SELECT CL.NOME, AVG(HM.VAL_MOVIMENTADO)
FROM CLIENTE CL
INNER JOIN CONTA CO ON CL.COD_CLIENTE = CO.COD_CLIENTE
INNER JOIN HISTORICO_MOVIMENTACAO HM ON CO.NUM_CONTA = HM.NUM_CONTA
ORDER BY HM.VAL_MOVIMENTADO DESC', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000303', '50000000-0000-0000-0023-000000000061', 'SELECT CL.NOME, AVG(HM.VAL_MOVIMENTADO)
FROM CLIENTE CL
INNER JOIN CONTA CO ON CL.COD_CLIENTE = CO.COD_CLIENTE
INNER JOIN HISTORICO_MOVIMENTACAO HM ON CO.NUM_CONTA = HM.NUM_CONTA
GROUP BY CL.COD_CLIENTE, CL.NOME
ORDER BY AVG(HM.VAL_MOVIMENTADO) DESC', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000304', '50000000-0000-0000-0023-000000000061', 'SELECT CL.NOME, AVG(HM.VAL_MOVIMENTADO)
FROM CLIENTE CL LEFT OUTER JOIN CONTA CO ON CL.COD_CLIENTE = CO.NUM_CONTA
LEFT OUTER JOIN HISTORICO_MOVIMENTACAO HM ON CO.NUM_CONTA = HM.COD_HISTORICO_MOVIMENTACAO
GROUP BY CL.NOME
ORDER BY AVG(HM.VAL_MOVIMENTADO) DESC', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000305', '50000000-0000-0000-0023-000000000061', 'SELECT CL.NOME, AVG(HM.VAL_MOVIMENTADO)
FROM CLIENTE CL
LEFT OUTER JOIN CONTA CO ON CL.COD_CLIENTE = CO.COD_CLIENTE
LEFT OUTER JOIN HISTORICO_MOVIMENTACAO HM ON CO.NUM_CONTA = HM.NUM_CONTA
GROUP BY CL.NOME
ORDER BY AVG(HM.VAL_MOVIMENTADO) DESC', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000062', '40000000-0000-0000-0023-000000000006', 'Foi solicitado o desenvolvimento de um software para o controle e a gestão das matrículas dos alunos em uma universidade. Os alunos poderão realizá-las diretamente no sistema, em um terminal a ser disponibilizado na universidade. Além dessas características, o sistema deverá considerar as restrições representadas no diagrama a seguir.

Com base no texto e no diagrama, avalie as afirmativas.

I. O aluno poderá realizar a matrícula fora do prazo e as tratativas são as mesmas da matrícula feita dentro do prazo. 
II. O aluno poderá, opcionalmente, realizar a matrícula fora do prazo. 
III. O sistema, obrigatoriamente, deverá validar o aluno que realizar a matrícula fora do prazo. 
IV. A validação do aluno deverá ser feita a partir da sua matrícula informada no sistema.

V. A validação do aluno, a ser feita por retina, é diferente da validação feita pela digital. É correto apenas o que se afirma em', 4, 'Segundo o diagrama e a análise do material, II, III e V estão corretas.

Fonte: Questão 31 – Enade 2021.', '/assets/question-t15-q07.png', 'Diagrama de casos de uso: o ator Aluno se liga a Realizar Matrícula. Realizar Matrícula Fora do Prazo estende (extend) Realizar Matrícula. Realizar Matrícula inclui (include) Validar Aluno. Validar via Retina e Validar via Digital são especializações (generalização) de Validar Aluno.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000306', '50000000-0000-0000-0023-000000000062', 'I e IV.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000307', '50000000-0000-0000-0023-000000000062', 'I, II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000308', '50000000-0000-0000-0023-000000000062', 'I, III e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000309', '50000000-0000-0000-0023-000000000062', 'II, III e V.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000310', '50000000-0000-0000-0023-000000000062', 'II, III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000063', '40000000-0000-0000-0023-000000000006', 'Uma fundação municipal de arte e cultura oferece cursos para crianças e adolescentes de até 16 anos. Os registros de matrículas são realizados em uma planilha eletrônica ilustrada a seguir, o que dificulta bastante o controle dos dados frente ao número expressivo de estudantes, muitos dos quais solicitam matrícula em mais de um curso. A administração da fundação, então, solicitou o desenvolvimento de um programa para facilitar o registro e a consulta desses dados, incluindo-se a data de efetivação de cada matrícula, para fins de controles específicos da secretaria.

A equipe de desenvolvimento de softwares da prefeitura, após uma breve entrevista com a administração da fundação e de posse da planilha eletrônica, modelou um Diagrama de Classes como parte da especificação dos requisitos do sistema. Considerando o cenário descrito, assinale a opção a seguir que exibe o Diagrama de Classes modelado corretamente pela equipe de desenvolvimento.', 5, 'O material marca B por atender às associações e multiplicidades levantadas a partir da planilha.

Fonte: Questão 15 – Enade 2021.', '/assets/question-t15-q08.png', 'Planilha com colunas Nº, nome do estudante, data de nascimento, nome do responsável, contatos, curso, horário e professor(a). Um estudante pode ter vários cursos, horários e professores na mesma linha (ex.: Ada Lovelace em Violão Básico e Desenho, com dois horários e dois professores) e zero ou vários contatos. Abaixo, os cinco diagramas de classes das alternativas A a E, descritos no texto de cada alternativa.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000311', '50000000-0000-0000-0023-000000000063', 'Classes: Contato (descricao: String); Pessoa (nome: String); Responsavel; Estudante (numero: int, nascimento: Date); Professor; Matricula (data: Date); Curso (nome: String); Turma (id: int); Horario (dia: String, horaInicio: Date, horaFim: Date). Responsavel, Estudante e Professor especializam Pessoa. Associações (multiplicidades junto a cada classe): Contato 0..* — Responsavel 1; Responsavel 1 — Estudante 1..*; Estudante 0..* — Curso 1..*, com classe de associação Matricula; Professor 1 — Curso 0..*; Curso 1 — Turma 0..*, composição com losango preenchido em Curso; Turma 1 — Horario 1..*.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000312', '50000000-0000-0000-0023-000000000063', 'Classes: Contato (descricao: String); Pessoa (nome: String); Responsavel; Estudante (numero: int, nascimento: Date); Professor; Matricula (data: Date); Curso (nome: String); Turma (id: int); Horario (dia: String, horaInicio: Date, horaFim: Date). Responsavel, Estudante e Professor especializam Pessoa. Associações (multiplicidades junto a cada classe): Contato 0..* — Responsavel 1; Responsavel 1 — Estudante 1..*; Estudante 0..* — Turma 1..*, com classe de associação Matricula; Professor 1 — Turma 0..*; Curso 1 — Turma 0..*, composição com losango preenchido em Curso; Turma 1 — Horario 1..*.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000313', '50000000-0000-0000-0023-000000000063', 'Classes: Contato (descricao: String); Pessoa (nome: String); Responsavel; Estudante (numero: int, nascimento: Date); Professor; Matricula (data: Date); Curso (nome: String); Turma (id: int); Horario (dia: String, horaInicio: Date, horaFim: Date). Responsavel, Estudante e Professor especializam Pessoa. Associações (multiplicidades junto a cada classe): Contato 1..* — Responsavel 1; Responsavel 1 — Estudante 1..*; Estudante 0..* — Turma 1, com classe de associação Matricula; Professor 1 — Curso 0..*; Curso 1 — Turma 0..*, composição com losango preenchido em Curso; Turma 1 — Horario 1..*.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000314', '50000000-0000-0000-0023-000000000063', 'Classes: Contato (descricao: String); Pessoa (nome: String); Responsavel; Estudante (numero: int, nascimento: Date); Professor; Matricula (data: Date); Curso (nome: String); Turma (id: int); Horario (dia: String, horaInicio: Date, horaFim: Date). Responsavel, Estudante e Professor especializam Pessoa. Associações (multiplicidades junto a cada classe): Contato 1..* — Responsavel 1; Responsavel 1 — Estudante 1..*; Estudante 0..* — Turma 1, com classe de associação Matricula; Professor 1 — Turma 0..*; Curso 1 — Turma 0..*, composição com losango preenchido em Curso; Turma 1 — Horario 1.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000315', '50000000-0000-0000-0023-000000000063', 'Classes: Contato (descricao: String); Pessoa (nome: String); Responsavel; Estudante (numero: int, nascimento: Date); Professor; Matricula (data: Date); Curso (nome: String); Turma (id: int); Horario (dia: String, horaInicio: Date, horaFim: Date). Responsavel, Estudante e Professor especializam Pessoa. Associações (multiplicidades junto a cada classe): Contato 0..* — Responsavel 1; Responsavel 1 — Estudante 1..*; Estudante 0..* — Curso 1..*, com classe de associação Matricula; Professor 1 — Horario 0..*; Curso 1 — Turma 0..*, composição com losango preenchido em Curso; Turma 1 — Horario 1..*.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000064', '40000000-0000-0000-0023-000000000006', 'Considere o modelo de dados a seguir.

A empresa que se utilizou do modelo de dados apresentado desejava obter um relatório com as quantidades e o total de vendas por vendedor, a cada ano, conforme a tabela a seguir.

Ano | Vendedor | Quantidade de vendas | Total de vendas
2015 | Vendedor A | 53 | 54 658
2015 | Vendedor B | 57 | 33 874
2015 | Vendedor C | 65 | 85 489
2016 | Vendedor A | 80 | 45 987
2016 | Vendedor B | 73 | 86 458
2016 | Vendedor C | 49 | 89 452
2016 | Vendedor D | 95 | 78 698

Com base nessas informações, assinale a opção com a consulta SQL que gera corretamente os dados do relatório solicitado pela empresa.', 6, 'A consulta A junta as tabelas necessárias, conta pedidos distintos, soma quantidade vezes valor e agrupa por ano e vendedor.

Fonte: Questão 19 – Enade 2017.', '/assets/question-t16-q08.png', 'Modelo de dados: tb_vendedor (id_vendedor pk, ds_nome); tb_cliente (id_cliente pk, ds_nome); tb_pedido (id_pedido pk, dt_pedido, id_cliente fk, id_vendedor fk); tb_item_pedido (id_pedido pk fk, id_produto pk fk, qt_produto, vl_unitario); tb_produto (id_produto pk, ds_produto, vl_unitario, qt_estoque, id_fornecedor fk); tb_fornecedor (id_fornecedor pk, ds_fornecedor). Vendedor e cliente têm vários pedidos; pedido tem vários itens; produto aparece em vários itens; fornecedor tem vários produtos.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000316', '50000000-0000-0000-0023-000000000064', 'SELECT YEAR(p.dt_pedido) AS ano,
v.ds_nome AS vendedor, COUNT(DISTINCT p.id_pedido) AS qtd_vendas, SUM(ip.qt_produto * ip.vl_unitario) AS tot_vendas

FROM tb_vendedor v
INNER JOIN tb_pedido p ON v.id_vendedor = p.id_vendedor
INNER JOIN tb_item_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY year(p.dt_pedido), v.ds_nome
ORDER BY year(p.dt_pedido), v.ds_nome;', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000317', '50000000-0000-0000-0023-000000000064', 'SELECT YEAR(dt_pedido) AS ano,
v.ds_nome AS vendedor, COUNT(DISTINCT p.id_pedido) AS qtd_vendas, SUM(ip.qt_produto * ip.vl_unitario) AS tot_vendas

FROM tb_vendedor v
INNER JOIN tb_pedido p ON v.id_vendedor = p.id_vendedor
INNER JOIN tb_item_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY dt_pedido, ds_nome
ORDER BY year(p.dt_pedido), v.ds_nome;', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000318', '50000000-0000-0000-0023-000000000064', 'SELECT YEAR(dt_pedido) AS ano,
v.ds_nome AS vendedor, AVG(p.id_pedido) AS qtd_vendas, SUM(ip.qt_produto * ip.vl_unitario) AS tot_vendas

FROM tb_vendedor v
OUTER JOIN tb_pedido p ON v.id_vendedor = p.id_vendedor
OUTER JOIN tb_item_pedido ip ON p.id_pedido = ip.id_pedido
GROUP BY year(p.dt_pedido), v.ds_nome
ORDER BY year(p.dt_pedido), v.ds_nome;', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000319', '50000000-0000-0000-0023-000000000064', 'SELECT YEAR(p.dt_pedido) AS ano,
v.ds_nome AS vendedor, COUNT(p.id_pedido) AS qtd_vendas, SUM(ip.qt_produto * ip.vl_unitario) AS tot_vendas

FROM tb_vendedor v
INNER JOIN tb_pedido p ON v.id_vendedor = p.id_vendedor
INNER JOIN tb_item_pedido ip ON p.id_pedido = ip.id_pedido

GROUP BY p.dt_pedido, v.ds_nome
ORDER BY p.dt_pedido, v.ds_nome', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000320', '50000000-0000-0000-0023-000000000064', 'SELECT YEAR(p.dt_pedido) AS ano,
v.ds_nome AS vendedor, AVG(DISTINCT p.id_pedido) AS qtd_vendas, SUM(ip.qt_produto * ip.vl_unitario) AS tot_vendas

FROM tb_pedido p
INNER JOIN tb_item_pedido ip ON p.id_pedido = ip.id_pedido
RIGHT JOIN tb_vendedor v ON p.id_vendedor = v.id_vendedor
GROUP BY year(p.dt_pedido), v.ds_nome
ORDER BY year(p.dt_pedido), v.ds_nome;', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000065', '40000000-0000-0000-0023-000000000006', 'O proprietário de um pequeno restaurante decidiu avaliar a qualidade do seu serviço. Para tanto, durante uma semana, convidou seus clientes para avaliarem o serviço da casa com uma de três notas possíveis: 0 (zero), 5 (cinco) ou 10 (dez). Após a consolidação dos dados coletados, observou que:

- 20 clientes atribuíram à casa nota zero;
- 200 clientes atribuíram à casa nota cinco;
- 180 clientes atribuíram à casa nota dez. Na análise dos resultados, o proprietário decidiu extrair a média, a mediana e a moda das respostas. O proprietário oferecerá um bônus aos empregados se ao menos uma das três medidas usadas (média, mediana e moda) estiver acima de 8,0, e fará uma ação promocional para seus clientes caso a média seja inferior a 6,0. Com base nessas informações, o proprietário deve', 7, 'A média é 7 e a mediana e a moda são 5; não há medida acima de 8 nem média inferior a 6.

Fonte: Questão 17 – Enade 2012.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000321', '50000000-0000-0000-0023-000000000065', 'providenciar a ação promocional, pois a média ficou abaixo do valor de referência considerado para essa decisão.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000322', '50000000-0000-0000-0023-000000000065', 'providenciar o bônus para os empregados, pois o valor mediano ficou acima do ponto de referência considerado para essa decisão.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000323', '50000000-0000-0000-0023-000000000065', 'providenciar o bônus para os empregados, pois a moda ficou acima do valor de referência considerado para essa decisão.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000324', '50000000-0000-0000-0023-000000000065', 'manter o funcionamento do restaurante como está, pois nenhuma das medidas ficou acima de 8,0 e a mediana e a moda foram superiores a 6,0.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000325', '50000000-0000-0000-0023-000000000065', 'manter o funcionamento do restaurante como está, pois nenhuma das medidas ficou acima de 8,0 e a média foi superior a 6,0.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000066', '40000000-0000-0000-0023-000000000006', 'O código Java, a seguir, contém a implementação de uma Pilha utilizando a estratégia encadeada.

public class No{
    public int dado;
    public No prox;
    public No(int dado){
        this.dado = dado;
    }
}
public class PilhaEncadeada{
    private No topo;
    public int pop(){
        if (topo == null)
            return -1;
        No lixo = topo;
        topo = topo.prox;
        lixo.prox = null;
        return lixo.dado;
    }
    public int top(){
        if (topo == null)
            return -1;
        return (topo.dado);
    }
}

Com base no exposto, assinale a opção que possui a implementação correta do método push para essa Pilha.', 8, 'O novo nó aponta para o topo anterior antes de o topo ser atualizado, preservando os elementos da pilha.

Fonte: Questão 11 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000326', '50000000-0000-0000-0023-000000000066', 'public void push(int elemento){
    No novo = new No(elemento);
    if(topo == null) topo = novo;
    else topo.prox = novo;
    }', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000327', '50000000-0000-0000-0023-000000000066', 'public void push(int elemento) {
    No novo = new No(elemento);
    topo = novo;
    }', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000328', '50000000-0000-0000-0023-000000000066', 'public void push(int elemento) {
    topo.dado = elemento;
    }', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000329', '50000000-0000-0000-0023-000000000066', 'public void push(int elemento) {
    No novo = new No(elemento);
    while(topo != null) topo = topo.prox;
    topo.prox = novo;
    }', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000330', '50000000-0000-0000-0023-000000000066', 'public void push(int elemento) {
    No novo = new No(elemento);
    novo.prox = topo;
    topo = novo;
    }', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000067', '40000000-0000-0000-0023-000000000006', 'Considere que as variáveis pilha e fila correspondem, respectivamente, às estruturas de dados do tipo Pilha e Fila. Para testar as duas estruturas, um programador realizou a série de operações a seguir.

Pilha pilha = new Pilha();
Fila fila = new Fila();
pilha.push(‘A’);
pilha.push(‘B’);
pilha.push(‘C’);
fila.enqueue(pilha.top());
fila.enqueue(pilha.top());
fila.enqueue(‘D’);
pilha.push(fila.dequeue());
fila.enqueue(fila.dequeue());
fila.enqueue(pilha.pop());
pilha.push(‘E’);
fila.enqueue(‘E’);
pilha.pop();

Após essas operações, ao imprimir o conteúdo de pilha e fila, respectivamente, serão exibidos os seguintes resultados:', 9, 'A sequência deixa a pilha C, B, A, a partir do topo, e a fila D, C, C, E, a partir do início.

Fonte: Questão 13 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000331', '50000000-0000-0000-0023-000000000067', 'pilha: topo → C → A → E. fila: início → D → A → A → E.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000332', '50000000-0000-0000-0023-000000000067', 'pilha: topo →A. fila: início → D → B → C → E.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000333', '50000000-0000-0000-0023-000000000067', 'pilha: topo → C → B → A. fila: início → D → C → C → E.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000334', '50000000-0000-0000-0023-000000000067', 'pilha: topo → B → A. fila: início → D → B → C → E.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000335', '50000000-0000-0000-0023-000000000067', 'pilha: topo → C → B → A. fila: início → D → B → C → E.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000068', '40000000-0000-0000-0023-000000000006', 'A evolução de sistemas de software legados pode ser dividida em três categorias: manutenção, modernização e substituição. De acordo com a figura a seguir, conforme o tempo aumenta, a quantidade de funcionalidades também cresce. No primeiro período de evolução a manutenção é realizada, pois as necessidades de negócio são alteradas e o sistema precisa suprir as mudanças por meio da manutenção. No segundo período é realizada a modernização do sistema, pois as necessidades de negócio continuam a crescer, mas há mudanças mais significativas que se fazem necessárias. Além da substituição do sistema de software, nos casos em que o modelo de negócio não atende mais a necessidade da empresa, a manutenção e modernização também não são mais suficientes.

SEACORD, R. C.; PLAKOSH, D.; LEWIS, G. A. Modernizing Legacy Systems. Boston: Pearson Education, 2003 (com adaptações). De acordo com a figura apresentada e considerando um sistema de software implantado de ERP (Enterprise Resource Planning-Planejamento de Recursos Empresariais) contendo um conjunto de módulos que integra todos os departamentos existentes de uma empresa, observou-se a necessidade de criação de um relatório gerencial de comissão da equipe de vendas.

Nesse contexto, é correto afirmar que a manutenção a ser realizada é', 10, 'Adicionar um novo relatório é manutenção evolutiva, também chamada perfectiva.

Fonte: Questão 23 – Enade 2021.', '/assets/question-t18-q07.png', 'Gráfico de funcionalidade pelo tempo. A linha pontilhada das necessidades de negócio cresce continuamente. O Software 1 é construído e acompanha as necessidades em degraus (manutenção), recebe uma modernização e entra num segundo período de manutenção, ficando abaixo das necessidades. O Software 2 é construído e o substitui (substituição do software), seguindo depois em manutenção.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000336', '50000000-0000-0000-0023-000000000068', 'corretiva.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000337', '50000000-0000-0000-0023-000000000068', 'evolutiva.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000338', '50000000-0000-0000-0023-000000000068', 'funcional.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000339', '50000000-0000-0000-0023-000000000068', 'preventiva.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000340', '50000000-0000-0000-0023-000000000068', 'adaptativa.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000069', '40000000-0000-0000-0023-000000000006', 'Leia a charge e o trecho a seguir e avalie as afirmativas.

Disponível em <https://www.reddit.com/r/brasil/comments/mk5z37/brasil_2021/>. Acesso em 02 ago.2021.

Algo muito estranho está acontecendo no mundo atual. Vivemos melhor do que qualquer outra geração anterior. Pessoas são saudáveis graças às ciências da saúde. Moram em residências robustas, produto da engenharia. Usam eletricidade, domada pelo homem devido ao seu conhecimento de química e física. Paradoxalmente, essas mesmas pessoas ligam seus computadores, tablets e celulares para adquirir e disseminar informações que rejeitam a mesma ciência que é tão presente em suas vidas. Vivemos num mundo em que pessoas usam a ciência para negar a ciência.

KOWALTOWSKI, Alicia. Usando a ciência para negar a ciência. 2019. Disponível em https://www.nexojornal.com.br/ (com adaptações). Acesso em 02 ago. 2021.

I. A charge ilustra o paradoxo que se afirma no texto: novas tecnologias, frutos do desenvolvimento científico, são usadas para negar a ciência.
II. A charge tem por objetivo contrapor um professor arcaico com as novas tecnologias, que permitem assimilar o conhecimento de forma mais rápida.
III. De acordo com o texto, é paradoxal que as pessoas atualmente, com o desenvolvimento científico contemporâneo, ainda fiquem doentes e não tenham moradias robustas.

É correto o que se afirma apenas em', 11, 'Apenas a afirmativa I está correta. A comunicação via redes sociais é fruto da evolução tecnológica; o personagem com o celular na mão usa "a ciência para negar a ciência", valendo-se de um meio de informação possibilitado pelo desenvolvimento científico para desacreditar pesquisas. A II é incorreta: a charge mostra a situação absurda de alguém que, sem fundamento, apenas com uma mensagem do "zap", tenta invalidar pesquisas sérias da ciência. A III é incorreta: o paradoxo refere-se ao fato de as pessoas se valerem de benefícios do pensamento científico para criticá-lo. Alternativa A.

Fonte: CQA/UNIP.', '/assets/question-fg24-q014.png', 'Charge: um cientista de jaleco e óculos aponta para um grande quadro verde repleto de fórmulas e gráficos. Diante dele, um homem segurando um celular diz: ''Discordo! Aqui no zap tão dizendo que tá tudo errado''.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000341', '50000000-0000-0000-0023-000000000069', 'I.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000342', '50000000-0000-0000-0023-000000000069', 'II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000343', '50000000-0000-0000-0023-000000000069', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000344', '50000000-0000-0000-0023-000000000069', 'I e II.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000345', '50000000-0000-0000-0023-000000000069', 'I e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000070', '40000000-0000-0000-0023-000000000006', 'Leia os quadrinhos a seguir.

Disponível em <https://www.umsabadoqualquer.com>. Acesso em 2 dez. 2018 (com adaptações).

Os quadrinhos apresentados', 12, 'Os quadrinhos criticam a valorização de crenças e opiniões em detrimento dos fatos: o personagem toma café "pra relaxar" e, diante da informação comprovada de que o café deixa a pessoa mais agitada e alerta, responde que isso "conflita com o que eu acredito". Por isso, a alternativa E está correta. A é incorreta porque os quadrinhos não apresentam justificativas científicas para o efeito do café; B inverte o sentido da crítica; C é incorreta porque há diálogo, mas não um caso de desinformação resolvido por ele; D é incorreta porque não há referência a saberes populares.

Fonte: CQA/UNIP.', '/assets/question-fg24-q020.png', 'Tirinha em quatro quadros com dois personagens. 1: um deles, nervoso, diz ''Aff... É impossível!''. 2: ''Vou tomar um café pra relaxar.'' 3: o outro diz ''Ei, você sabe que café não relaxa, né?'' e o primeiro responde ''Eu não acredito nisso.'' 4: ''Mas é comprovado que o café te deixa mais agitado e alerta!'' — ''Mas isso conflita com o que eu acredito.''');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000346', '50000000-0000-0000-0023-000000000070', 'trazem evidências científicas de que o café causa agitação em quem o consome.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000347', '50000000-0000-0000-0023-000000000070', 'incentivam a valorização das crenças em detrimento dos fatos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000348', '50000000-0000-0000-0023-000000000070', 'apontam o diálogo como solução para a desinformação.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000349', '50000000-0000-0000-0023-000000000070', 'desvalorizam os saberes populares.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000350', '50000000-0000-0000-0023-000000000070', 'criticam o predomínio de crenças e opiniões pessoais sobre evidências científicas.', true, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000007', '10000000-0000-0000-0000-000000000003', 'Banco de questões — Parte 1');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000071', '40000000-0000-0000-0023-000000000007', 'Leia o texto a seguir. Os mapas de navegação enfocam como as pessoas se movimentam por um site ou aplicação. Cada página do site ou local da aplicação é representado com uma caixa ou cabeçalho e todas as páginas que puderem ser acessadas a partir dela devem usá-la como referência. Uma técnica bastante utilizada é colocar todos os fluxos possíveis no mapa de navegação, já que isso destacará seções onde há necessidade de uma revisão no projeto da interface. BENYON, D. Interação humano-computador. 2. ed. São Paulo: Pearson Prentice Hall, 2011.

Com relação ao tema, avalie as asserções e a relação proposta entre elas.

I. Os mapas de navegação são redesenhados muitas vezes no decorrer do ciclo de vida do projeto

PORQUE

II. A interface deve ser projetada para atender pessoas (capacidades e limitações motoras, neurológicas, cognitivas etc.), atividades que as pessoas querem realizar (questões temporais, com ou sem cooperação, se são críticas em termos de segurança etc.), contextos nos quais a interação acontece (ambiente físico, contexto social ou organizacional etc.), e ater-se às tecnologias empregadas (hardware, plataformas, normas, linguagens de programação, políticas de acesso em ambientes de trabalho e residencial etc.). As combinações desses elementos são muito diferentes, por exemplo, em um quiosque público, em um sistema de agenda compartilhada, em uma cabine de avião ou em um telefone celular. Acerca dessas asserções, assinale a opção correta.', 1, 'As duas asserções são verdadeiras, mas a segunda não justifica a revisão dos mapas, que deve ser orientada pelo fluxo do processo de negócio.

Fonte: Questão 15 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000351', '50000000-0000-0000-0023-000000000071', 'As duas asserções são proposições verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000352', '50000000-0000-0000-0023-000000000071', 'As duas asserções são proposições verdadeiras, e a segunda não justifica a primeira.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000353', '50000000-0000-0000-0023-000000000071', 'A primeira asserção é uma proposição verdadeira, e a segunda é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000354', '50000000-0000-0000-0023-000000000071', 'A primeira asserção é uma proposição falsa, e a segunda é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000355', '50000000-0000-0000-0023-000000000071', 'As duas asserções são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000072', '40000000-0000-0000-0023-000000000007', 'Leia o texto a seguir. A Lei N° 12.965, de 23 de abril de 2014, originalmente denominada Marco Civil da Internet, estabelece princípios, garantias, direitos e deveres para o uso da Internet no Brasil, contribuindo principalmente nas relações de consumo e segurança da informação pessoal para com os prestadores de serviço de acesso à Internet. BRASIL. Lei N° 12.965, de 23 de abril de 2014.

Suponha que o cliente de determinado provedor de acesso à Internet contrate um serviço com velocidade de conexão de 5 Megabits/s (Mbps), mas tenha continuamente enfrentado problemas de perda de conexão e, adicionalmente, não obtém a velocidade contratada, apesar de o cliente realizar todos os pagamentos em dia. Nessa situação, avalie as seguintes asserções e a relação proposta entre elas.

I. A manutenção da qualidade contratada da conexão à Internet é uma obrigação prevista no Marco Civil da Internet.

PORQUE

II. Não pode haver suspensão da conexão à Internet, salvo por débito diretamente decorrente de sua utilização. A respeito dessas asserções, assinale a opção correta.', 2, 'As duas garantias constam do artigo 7º, mas qualidade contratada e condições de suspensão são aspectos distintos, sem causalidade entre si.

Fonte: Questão 13 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000356', '50000000-0000-0000-0023-000000000072', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000357', '50000000-0000-0000-0023-000000000072', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000358', '50000000-0000-0000-0023-000000000072', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000359', '50000000-0000-0000-0023-000000000072', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000360', '50000000-0000-0000-0023-000000000072', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000073', '40000000-0000-0000-0023-000000000007', 'Requisitos funcionais e não funcionais podem definir características e funcionalidades presentes na interface a ser desenvolvida para um sistema. Em relação aos requisitos não funcionais, também chamados de requisitos de qualidade, avalie as afirmativas.

I. São levantados e elicitados após os requisitos funcionais, uma vez que os requisitos funcionais determinarão as funcionalidades da interface.

II. Sempre serão definidos de forma mais concreta, através de requisitos funcionais, uma vez que o usuário manipula na interface somente as funcionalidades levantadas.
III. Podem complementar os requisitos funcionais. É correto o que se afirma em', 3, 'Somente III é correta: requisitos não funcionais complementam os funcionais e não devem ser levantados apenas depois deles.

Fonte: Questão 19 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000361', '50000000-0000-0000-0023-000000000073', 'II, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000362', '50000000-0000-0000-0023-000000000073', 'III, apenas.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000363', '50000000-0000-0000-0023-000000000073', 'I e II, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000364', '50000000-0000-0000-0023-000000000073', 'I e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000365', '50000000-0000-0000-0023-000000000073', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000074', '40000000-0000-0000-0023-000000000007', 'Leia o texto a seguir. Vivemos em um mundo de produtos de alta tecnologia e praticamente todos requerem interação humana. Para que um produto de software seja bem-sucedido, deve apresentar boa usabilidade. Se os mecanismos de interface tiverem sido bem projetados, o usuário flui suavemente através da interação usando um ritmo cadenciado que permite que o trabalho seja realizado sem grandes esforços. Entretanto, se a interface for mal concebida, o usuário se move aos trancos e barrancos, e o resultado será frustração e baixa eficiência no trabalho. Três regras de ouro são a base para um conjunto de princípios para o projeto de interfaces do usuário: 1 - Deixar o usuário no comando; 2 - Reduzir a carga de memória do usuário; 3 - Tornar a interface consistente. PRESSMAN, R.S. Engenharia de Software: uma abordagem profissional. 7. ed. McGraw Hill, 2011, p.287-288 (com adaptações).

Com base nessas três regras, avalie as afirmativas a seguir.

I. Um sistema que permita ao usuário desfazer qualquer ação, respeita a regra de ouro 1.
II. Um sistema de pagamento de contas que usa uma imagem de um cartão de crédito para orientar o usuário pelo processo de pagamento de uma conta, respeita a regra de ouro 2.

III. Um conjunto de aplicações ou produtos que implementam as mesmas regras de projeto de modo padronizado, respeita a regra de ouro 3. É correto o que se afirma em', 4, 'As três afirmativas correspondem às regras de controle do usuário, redução da memorização e consistência.

Fonte: Questão 32 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000366', '50000000-0000-0000-0023-000000000074', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000367', '50000000-0000-0000-0023-000000000074', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000368', '50000000-0000-0000-0023-000000000074', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000369', '50000000-0000-0000-0023-000000000074', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000370', '50000000-0000-0000-0023-000000000074', 'I, II e III.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000075', '40000000-0000-0000-0023-000000000007', 'Leia o texto a seguir.

A verificação e a validação de uma interface de usuário ocorrem em três pontos distintos: análise, projeto e teste. Considerando um cenário de uma aplicação web, tal verificação pode ser realizada através de testes de interface, testes de usabilidade e testes de compatibilidade.
PRESSMAN, R. Engenharia de software: uma abordagem profissional. 7. ed. McGraw Hill, 2011 (com adaptações).

Nesse contexto, avalie as afirmativas.

I. O teste de interface experimenta mecanismos de interação e valida aspectos estéticos da interface do usuário, apontando erros específicos de interface e erros na maneira como a interface implementa as semânticas de navegação, funcionalidade ou exibição de conteúdo.
II. O teste de usabilidade avalia o grau com o qual os usuários podem interagir efetivamente com a aplicação e o grau em que a aplicação dirige as ações do usuário.
III. O primeiro passo no teste de compatibilidade é definir uma série de configurações típicas encontradas do lado cliente e suas respectivas variantes, identificando características como plataforma, sistema operacional e navegador.

É correto o que se afirma em', 5, 'As três afirmativas descrevem corretamente os objetivos dos testes de interface, usabilidade e compatibilidade.

Fonte: Questão 28 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000371', '50000000-0000-0000-0023-000000000075', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000372', '50000000-0000-0000-0023-000000000075', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000373', '50000000-0000-0000-0023-000000000075', 'I e II, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000374', '50000000-0000-0000-0023-000000000075', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000375', '50000000-0000-0000-0023-000000000075', 'I, II e III.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000076', '40000000-0000-0000-0023-000000000007', 'Leia o texto a seguir. À medida que o projeto de uma interface do usuário evolui, quatro questões de projeto comuns quase sempre vêm à tona: tempo de resposta do sistema, recursos de ajuda do usuário, informações de tratamento de erros e atribuição de nomes a comandos. PRESSMAN, R. S. Engenharia de software: uma abordagem profissional. 8. ed. São Paulo: AMGH, 2016 (com adaptações).

Nesse contexto, avalie as afirmativas abaixo, a respeito do projeto de interface e dos requisitos de software.

I. A análise de interfaces tem por objetivo identificar o perfil dos usuários e auxiliar na especificação do requisito não funcional de segurança pertinente ao perfil de acesso dos usuários.
II. O requisito não funcional de segurança descreve as características relacionadas a inteligibilidade, modo de usar ou operar o sistema.
III. O requisito não funcional de confiabilidade descreve as características relacionadas ao tempo de resposta para o processamento de dados ou informações.
IV. O requisito não funcional de usabilidade descreve diretrizes de acessibilidade para pessoas com deficiência. É correto apenas o que se afirma em', 6, 'I e IV são corretas. Inteligibilidade está ligada à usabilidade, enquanto tempo de resposta é requisito de desempenho, não de confiabilidade.

Fonte: Questão 31 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000376', '50000000-0000-0000-0023-000000000076', 'I e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000377', '50000000-0000-0000-0023-000000000076', 'I e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000378', '50000000-0000-0000-0023-000000000076', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000379', '50000000-0000-0000-0023-000000000076', 'I, II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000380', '50000000-0000-0000-0023-000000000076', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000077', '40000000-0000-0000-0023-000000000007', 'Em um sistema web para venda de ingressos para shows musicais, a equipe de marketing solicitou a um web designer que, na página inicial, os links para a área de venda de ingressos de cada show fossem imagens, para tornar a navegação pelos conteúdos da página mais atrativa e para que o próprio link já servisse como material de divulgação.

A partir do protótipo da página inicial apresentado e usando HTML, o web designer optou por implementar cada link de forma que a imagem forneça um texto informativo (por meio do atributo alt) para usuários que usem leitores de tela, conforme a seguir.

<a href="link-area-venda-ingresso">
<img src="imagem-show.jpg" alt="identificação do show" />
</a>
Considerando a situação apresentada, o uso do atributo alt e aspectos da interação humano-computador, pode-se afirmar que o web designer atendeu, em sua implementação, o requisito de', 7, 'O atributo alt fornece uma descrição textual que pode ser lida por leitores de tela, atendendo ao requisito de acessibilidade.

Fonte: Questão 35 – Enade 2017.', '/assets/question-t11-q06.png', 'Protótipo de janela de navegador com o texto “Slogan do site” e seis áreas de imagem dispostas em duas linhas de três colunas. Cada área é marcada com duas diagonais e a dimensão 145 × 95.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000381', '50000000-0000-0000-0023-000000000077', 'segurança no uso, pois se uma imagem tiver baixa resolução e impossibilitar a correta visualização, o texto informativo associado à imagem possibilita a identificação do conteúdo do respectivo link.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000382', '50000000-0000-0000-0023-000000000077', 'facilidade de aprendizado, pois a comunicação visual do sistema web, por meio do uso de imagens, aliada à comunicação textual, por meio do uso de textos informativos para cada imagem, ajuda o usuário a aprender os caminhos de navegação.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000383', '50000000-0000-0000-0023-000000000077', 'acessibilidade, pois a possibilidade de acesso à página por pessoas com deficiência visual, para que interajam com os conteúdos, oferece condições de igualdade às pessoas na interação com o sistema web.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000384', '50000000-0000-0000-0023-000000000077', 'ergonomia, pois o uso de imagens em links causa um cansaço visual quando o sistema web é aberto em um smartphone ou em um tablet com baixa resolução, e o atributo alt substitui a imagem por texto.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000385', '50000000-0000-0000-0023-000000000077', 'comunicabilidade, pois se uma imagem não comunica adequadamente a informação desejada, um texto alternativo deve complementar a respectiva informação, de forma que a interação com o sistema web não seja prejudicada.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000078', '40000000-0000-0000-0023-000000000007', 'Empreender em computação não se resume apenas ao fato de ter uma ideia sobre um aplicativo, implementá-la e disponibilizá-la aos seus usuários finais. Esse conceito vai além, é preciso analisar uma série de variáveis, como questões sociais e humanísticas, profissionais, ambientais, legais, políticas e tecnológicas. Entre as ações necessárias para empreender em computação, é imprescindível observar a legislação vigente. No Brasil, a Lei Geral de Proteção de Dados Pessoais (LGPD), Lei Nº 13.709/2018, dispõe sobre o tratamento de dados pessoais, inclusive nos meios digitais, por pessoa natural ou por pessoa jurídica de direito público ou privado, com o objetivo de proteger os direitos fundamentais de liberdade e de privacidade e o livre desenvolvimento da personalidade da pessoa natural. Acerca das providências dispostas no art. 2º da LGPD, assinale os fundamentos da disciplina da proteção de dados pessoais.', 8, 'A alternativa E reproduz os fundamentos do artigo 2º da LGPD, conforme a justificativa do material.

Fonte: Questão 26 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000386', '50000000-0000-0000-0023-000000000078', 'O direito ao usuário; das obrigações das organizações nacionais ou estrangeiras; obrigatoriedade do consentimento; a livre iniciativa, a livre concorrência e a defesa do consumidor; os direitos humanos, o livre desenvolvimento da personalidade, a dignidade e o exercício da cidadania pelas pessoas naturais e regulação da Autoridade Nacional de Proteção de Dados Pessoais (ANPD).', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000387', '50000000-0000-0000-0023-000000000078', 'O direito à revogação de um consentimento; a transferência de dados para outro fornecedor de serviços; a solicitação de remoção de dados pessoais; a inviolabilidade da intimidade, da honra e da imagem; o desenvolvimento econômico e tecnológico e inovação; a preservação da vida e da integridade física de uma pessoa.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000388', '50000000-0000-0000-0023-000000000078', 'O respeito à privacidade; obrigatoriedade do consentimento; os deveres e as obrigações dos usuários finais; os deveres e as obrigações das organizações nacionais ou estrangeiras; a observação ao código de defesa do consumidor; e a obrigatoriedade do respeito à honra e à imagem.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000389', '50000000-0000-0000-0023-000000000078', 'O direito ao anonimato; a liberdade de expressão; a inviolabilidade da intimidade; a adoção de medidas preventivas de segurança; o direito ao recurso e à revisão; a administração de riscos e falhas; o estabelecimento de agentes de tratamento; e a regulação da Autoridade Nacional de Proteção de Dados Pessoais (ANPD).', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000390', '50000000-0000-0000-0023-000000000078', 'O respeito à privacidade; a autodeterminação informativa; a liberdade de expressão, de informação, de comunicação e de opinião; a inviolabilidade da intimidade, da honra e da 

imagem; o desenvolvimento econômico e tecnológico e a inovação; a livre iniciativa, a livre concorrência e a defesa do consumidor; e os direitos humanos, o livre desenvolvimento da personalidade, dignidade e o exercício da cidadania pelas pessoas naturais.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000079', '40000000-0000-0000-0023-000000000007', 'Uma secretaria municipal de esportes decidiu criar e disponibilizar um site que sirva como portal de comunicação com pessoas da terceira idade. A finalidade é fornecer orientações que propiciem práticas para uma vida mais saudável, além de divulgar eventos esportivos ofertados pelo município para esse público-alvo. O projeto ainda prevê a interação entre os usuários do site, por meio da publicação de fotos, que podem ser curtidas e comentadas. A iniciativa de criação do site foi embasada em uma pesquisa mostrando que a maioria da população de terceira idade do município dispõe de acesso à internet, especialmente por meio de dispositivos móveis (smartphones e tablets), embora uma parcela dessa população prefira realizar o acesso com computadores de mesa e notebooks. Considerando as informações do texto e as responsabilidades inerentes ao desenvolvimento do site, avalie as afirmativas.

I. A segurança no uso é um fator crítico de usabilidade a ser considerado no projeto de interface para o site, tendo em vista que pessoas da terceira idade são temerosas quanto ao registro de dados pessoais e confidenciais em sites e aplicativos.

II. A responsividade, que pressupõe o uso de valores relativos para definir as dimensões de elementos na estilização de páginas HTML, deve ser considerada na construção do site, tendo em vista que o acesso deve ocorrer por meio de dispositivos com diferentes tamanhos de tela.

III. A construção de protótipos pode antecipar problemas de design de interação e minimizar custos de desenvolvimento e, por isso, é viável para estabelecer uma comunicação mais objetiva com o público-alvo e assim possibilitar a validação de usabilidade e da experiência do usuário.

IV. O design participativo é um processo de design de Interação Humano-Computador (IHC) viável para direcionar o projeto de interfaces e de experiência com o usuário do site, pois o público-alvo tende a apresentar dificuldades no manuseio de tecnologias da informação e da comunicação.
É correto apenas o que se afirma em', 9, 'Segundo o material, responsividade, prototipação e design participativo tornam II, III e IV corretas.

Fonte: Questão 20 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000391', '50000000-0000-0000-0023-000000000079', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000392', '50000000-0000-0000-0023-000000000079', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000393', '50000000-0000-0000-0023-000000000079', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000394', '50000000-0000-0000-0023-000000000079', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000395', '50000000-0000-0000-0023-000000000079', 'II, III e IV.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000080', '40000000-0000-0000-0023-000000000007', 'Leia a charge a seguir, que faz o contraponto entre o filósofo Sócrates e um indivíduo contemporâneo que se informa pelas redes sociais.

Disponível em <https://www.opera10.com.br/2017/10/codigos-e-linguagens-lista-de.html>. Acesso em 26 jan. 2023.

Com base na leitura, avalie as asserções e a relação proposta entre elas.

I. A charge enaltece o interesse atual dos jovens pela informação e critica a falta de entusiasmo pelo conhecimento no período clássico da civilização grega.

PORQUE

II. O objetivo da charge é mostrar que a tecnologia permitiu a evolução do conhecimento e que, na “sociedade da informação”, somos mais sábios.

A respeito dessas asserções, assinale a opção correta.', 10, 'As duas asserções são falsas. A asserção I é falsa porque a charge critica a pretensão do indivíduo contemporâneo, que julga saber de tudo ao se informar superficialmente pela internet. A asserção II é falsa porque a charge mostra que houve uma involução na busca pelo conhecimento: Sócrates diz "Só sei que nada sei", enquanto o jovem conectado afirma "Só sei que de tudo eu sei". Alternativa E.

Fonte: CQA/UNIP.', '/assets/question-fg24-q001.png', 'Charge em dois quadros. À esquerda, ''400 a.C.'': Sócrates escreve com pena em uma mesa de pedra e diz ''Só sei que nada sei...''. À direita, ''2015 d.C.'': um jovem de boné, sentado diante de um notebook com ícones de redes sociais e segurando um celular com WhatsApp, diz sorrindo ''Só sei que de tudo eu sei...''.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000396', '50000000-0000-0000-0023-000000000080', 'As asserções I e II são verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000397', '50000000-0000-0000-0023-000000000080', 'As asserções I e II são verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000398', '50000000-0000-0000-0023-000000000080', 'A asserção I é verdadeira, e a II é falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000399', '50000000-0000-0000-0023-000000000080', 'A asserção I é falsa, e a II é verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000400', '50000000-0000-0000-0023-000000000080', 'As asserções I e II são falsas.', true, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000008', '10000000-0000-0000-0000-000000000003', 'Banco de questões — Parte 2');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000081', '40000000-0000-0000-0023-000000000008', 'Leia o texto e observe a imagem.

Os filtros do Instagram estão mudando a nossa aparência na vida real?
Rede sociais, filtros do Instagram e cirurgia plástica

“As redes sociais nos coagem a sempre maximizar o que é belo o tempo inteiro”, diz a historiadora Luciana de Almeida. Se antes a beleza seguia elementos definidos e mais permanentes, agora essa superexposição cobra ainda mais do nosso corpo e rosto. “O filtro mostra que, apesar da aparente perfeição, isso não basta. Temos sempre que tornar essa imagem mais interessante. Não podemos mais ter o nosso próprio rosto. A sensação é de que os filtros do Instagram roubaram os nossos rostos“, diz Luciana, autora da tese “Os sentidos das aparências: invenção do corpo feminino em Fortaleza (1900-1959)” e estudiosa da história da beleza.

De acordo com o censo de 2016 da Sociedade Brasileira de Cirurgia Plástica, a busca por procedimentos estéticos não cirúrgicos aumentou 390% no país. O preenchimento labial é a intervenção mais buscada segundo o ranking do órgão, seguido por aplicação de botox e peeling, laser e suspensão com fios. Em 2017, um estudo da Academia Americana de Cirurgiões Plásticos revelou que a motivação de 55% das pessoas que fizeram rinoplastias em 2017 foi o desejo de sair melhor em selfies. Se antes procurávamos parecer mais bonitos na vida física, agora queremos estar bem nas fotos das redes sociais. “Estar o tempo inteiro clicando autorretratos muda a forma como nos vemos e como nos achamos bonitos ou feios”, explica Hilaine Yaccoub. “Queremos ser e ter na vida real aquele visual tão cuidadoso dos perfis da rede social”.

Ao ir ao dermatologista ou ao cirurgião plástico, é comum pacientes levarem fotos de mulheres cujas características corporais lhe agradem e também uma foto com o filtro que as incentivaram a buscar a cirurgia. Os cirurgiões explicam que podem conseguir o efeito até certo ponto; o filtro serve de inspiração, mas é preciso alinhar as expectativas. Há riscos físicos e psicológicos na busca por uma aparência computadorizada.

EIRAS, Natália. Os filtros do Instagram estão mudando a nossa aparência na vida real? Revista Elle, publicado em 25 de maio de 2020. Disponível em <https://elle.com.br/beleza/filtros-instagram-nos-deixam-iguais-2>. Acesso em 12 fev. 2023 (com adaptações).

Ditadura da beleza e suas influências: positivas X negativas. Disponível em <https://arquitetandoestilos.com/ditadura-da-beleza-e-suas-influencias-positivas-x-negativas/>. Acesso em 12 fev. 2023.

Com base na leitura, avalie as afirmativas.

I. De acordo com os especialistas, as cirurgias plásticas realizam o sonho das mulheres de conseguir uma aparência igual às imagens obtidas por filtros e, assim, possibilitam a realização de selfies perfeitas.
II. O dedo em riste na figura indica a determinação social de padrões de beleza, que, muitas vezes, levam as pessoas à busca por uma imagem considerada bonita e as fazem modificar os verdadeiros rostos.
III. Não há relação entre a figura e o texto, pois a imagem refere-se à relação da mulher com o espelho, e não com as redes sociais.

É correto o que se afirma apenas em', 1, 'Apenas a afirmativa II está correta. A I é incorreta porque os especialistas enfatizam que há limitações para os resultados e que é necessário alinhar as expectativas. A II é correta: o dedo em riste constrói sentido de imposição e de crítica, fazendo com que o rosto da moça se esconda na face — uma representação da cobrança exercida pelos padrões de beleza. A III é incorreta porque o texto jornalístico e a imagem tratam da busca pela beleza segundo padrões socialmente determinados. Alternativa B.

Fonte: CQA/UNIP.', '/assets/question-fg24-q002.png', 'Ilustração de uma mulher loira com penteado elaborado, colar de pérolas e vestido rosa; no lugar do rosto há uma mancha escura. De um espelho de mão sai uma mão com o dedo indicador apontado em riste para o rosto dela.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000401', '50000000-0000-0000-0023-000000000081', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000402', '50000000-0000-0000-0023-000000000081', 'II.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000403', '50000000-0000-0000-0023-000000000081', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000404', '50000000-0000-0000-0023-000000000081', 'I e II.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000405', '50000000-0000-0000-0023-000000000081', 'I e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000082', '40000000-0000-0000-0023-000000000008', 'Leia a charge.

Disponível em <https://www.facebook.com/photo/?fbid=6378292435549324&set=a.486297351415558>. Acesso em 20 mar. 2023.

O objetivo da charge é', 2, 'Na charge, os robôs, que representam a inteligência artificial, valem-se de livros e de atividades artísticas para se formarem, tranquilos e iluminados. As pessoas, por sua vez, caminham com o rosto preso às telas dos celulares, desumanizadas, como uma multidão de "zumbis" sem cor e sem pensamento próprio. A charge critica quem valoriza a inteligência artificial e substitui os livros por dispositivos eletrônicos, sem perceber que a fonte do conhecimento das máquinas está na leitura. Assim, ela valoriza o livro e as atividades pedagógicas não digitais na construção do conhecimento (alternativa C).

Fonte: CQA/UNIP.', '/assets/question-fg24-q003.png', 'Charge intitulada ''Inteligência artificial'': em uma calçada, uma multidão de pessoas em tons de cinza caminha olhando para celulares de telas azuladas. Sentados em um banco, dois robôs brancos leem um livro e desenham/pintam em um papel com lápis de cor.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000406', '50000000-0000-0000-0023-000000000082', 'mostrar que a inteligência artificial no Brasil não está desenvolvida, pois baseia-se em formas arcaicas de conhecimento.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000407', '50000000-0000-0000-0023-000000000082', 'evidenciar a importância da concentração e do esforço pessoal na busca de informações.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000408', '50000000-0000-0000-0023-000000000082', 'valorizar o livro e as atividades pedagógicas não digitais como ferramentas importantes para a construção do conhecimento.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000409', '50000000-0000-0000-0023-000000000082', 'valorizar os novos dispositivos tecnológicos, que são acessíveis a todos e produzem inteligência.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000410', '50000000-0000-0000-0023-000000000082', 'mostrar que a mente humana continua superior à da máquina.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000083', '40000000-0000-0000-0023-000000000008', 'Leia os textos 1 e 2 a seguir.

Texto 1

NFT: como funciona o registro de coleções digitais que já valem milhões de dólares
Sistema opera como selo único para identificar e vender objetos físicos ou virtuais.
Tecnologia cria novo mercado milionário de arte, como no caso de obra digital leiloada por R$389 milhões.
Rodrigo Ortega - G1 - 16/03/2021

Se já era difícil entender as obras de arte contemporânea, agora o público pode coçar a cabeça também ao contemplar uma nova forma de negociar estes trabalhos.
Quem acompanha o mercado da cultura toma um susto por dia com os preços milionários de obras digitais. O combustível desse comércio turbinado tem três letras: NFT – "non fungible token" em inglês, ou token não fungível. É uma espécie de selo de autenticidade digital.
O selo pode ser usado para itens físicos ou digitais (vídeos, fotos, gifs, códigos, áudios...). Com isso, colecionadores pagaram:
- US$69 milhões (R$382 milhões) por imagens do artista Beeple;
- US$2 milhões (R$11 milhões) por edições especiais do novo disco da banda Kings of Leon;
- US$208 mil (R$1,1 milhão) por um vídeo de uma jogada de LeBron James, entre outros.

O que é NFT?
A palavra-chave dos tais "tokens não fungíveis" é justo essa que a gente não entende. Está lá no dicionário: fungível é uma coisa que pode ser substituída por outra da mesma espécie. Portanto, o "não fungível" é único. NFT é um selo digital associado a um item que garante a sua autenticidade.
Por exemplo: em 2017, os artistas Matt Hall e John Watkinson criaram uma série de ilustrações de personagens chamados CryptoPunks. Cada imagem é associada a um NFT, que eles registram e colocam à venda. O comprador se torna o único dono da imagem.
Antes de detalhar a tecnologia, o primeiro passo é entender o motivo de alguém querer ser dono de uma obra digital. Afinal, outras pessoas ainda podem baixar pela internet e copiar o arquivo infinitamente.
O segredo é comparar a colecionadores de obras de arte. Qualquer pessoa pode baixar para o seu computador ou celular uma imagem de "Guernica", de Picasso, ou a "Mona Lisa", de Da Vinci. Mas só uma pessoa pode ter o status e o prazer de ser a dona do quadro.

Disponível em <https://g1.globo.com/pop-arte/noticia/2021/03/16/nft-como-funciona-o-registro-de-colecoes-digitais-que-ja-valem-milhoes-de-dolares.ghtml>. Acesso em 04 fev. 2022.

Texto 2

Quadro de Frida Kahlo leva 34,9 milhões de dólares e bate recorde latino
''Diego y Yo'' foi vendida em Nova York e é agora a pintura latino-americana mais cara a ser vendida em um leilão, destronando Diego Rivera, marido da artista.
Amanda Capuano - 17/11/2021

“Diego y Yo”, de Frida Kahlo, de 1949, foi vendido por US$ 34,9 milhões em um leilão da Sotheby''s/Divulgação.

Um dos famosos autorretratos da mexicana Frida Kahlo foi leiloado nessa terça-feira, 16, em Nova York, pela bagatela de 34,9 milhões de dólares (cerca de 191,2 milhões de reais, em cotação atual). Batizado de Diego y Yo, o quadro é agora a obra latino-americana mais cara a ser arrematada em um leilão internacional, recorde antes detido por The Rivals, do marido da própria artista, Diego Rivera (1886-1957), vendido por 9,76 milhões de dólares em 2018. Segundo The New York Times, o comprador foi identificado como Eduardo F. Costantini, o fundador de um museu em Buenos Aires que adquiriu a peça para sua coleção particular.

Disponível em <https://veja.abril.com.br/cultura/quadro-de-frida-kahlo-leva-349-milhoes-de-dolares-e-bate-recorde-latino/>. Acesso em 04 fev. 2022 (com adaptações).

Com base na leitura, avalie as asserções e a relação proposta entre elas.

I. A imagem do quadro apresentado no texto 2, ao ser usada em um meme ou em um gif, transforma-se necessariamente em um NFT e não pode mais ser reproduzida.

PORQUE

II. Além dos altos valores, os exemplos de NFTs referidos no texto 1 têm algo em comum com obras de arte não digitais como o quadro de Frida Kahlo: o comprador torna-se o único dono da obra.

Assinale a alternativa correta.', 3, 'A asserção I é falsa: o uso de uma imagem em memes ou gifs não a torna uma obra de arte autêntica nem impede a reprodução da obra em outros contextos. A asserção II é verdadeira: de acordo com o texto 1, o "NFT é um selo digital associado a um item que garante a sua autenticidade"; assim, o comprador de uma obra com esse selo torna-se o único a possuí-la, como ocorre com o dono de um quadro físico. Alternativa D.

Fonte: CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000411', '50000000-0000-0000-0023-000000000083', 'As duas asserções são proposições verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000412', '50000000-0000-0000-0023-000000000083', 'As duas asserções são proposições verdadeiras, e a não segunda justifica a primeira.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000413', '50000000-0000-0000-0023-000000000083', 'A primeira asserção é uma proposição verdadeira, e a segunda é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000414', '50000000-0000-0000-0023-000000000083', 'A primeira asserção é uma proposição falsa, e a segunda é uma proposição verdadeira.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000415', '50000000-0000-0000-0023-000000000083', 'As duas asserções são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000084', '40000000-0000-0000-0023-000000000008', 'Leia o texto a seguir.

— Mas o que é a língua? Para nós, ela não se confunde com a linguagem; é somente uma parte determinada, essencial dela, indubitavelmente. É, ao mesmo tempo, um produto social da faculdade de linguagem e um conjunto de convenções necessárias, adotadas pelo corpo social para permitir o exercício dessa faculdade nos indivíduos. Tomada em seu todo, a linguagem é multiforme e heteróclita; o cavaleiro de diferentes domínios, ao mesmo tempo física, fisiológica e psíquica, ela pertence, além disso, ao domínio individual e ao domínio social; não se deixa classificar em nenhuma categoria de fatos humanos, pois não se sabe como inferir sua unidade. A língua, ao contrário, é um todo por si e um princípio de classificação. Desde que lhe demos o primeiro lugar entre os fatos da linguagem, introduzimos uma ordem natural num conjunto que não se presta a nenhuma outra classificação.
A esse princípio de classificação, poder-se-ia objetar que o exercício da linguagem repousa numa faculdade que nos é dada pela Natureza, ao passo que a língua constitui algo adquirido e convencional, que deveria subordinar-se ao instinto natural em vez de adiantar-se a ele.

SAUSSURE, F. Curso de linguística geral. São Paulo: Cultrix, 2006.

Com base na leitura, avalie as afirmativas.

I. De acordo com o texto, a língua não é uma linguagem, pois é um fenômeno social e convencional.
II. Segundo o autor, a língua, com suas dimensões físicas, fisiológicas e psíquicas, é subordinada a um instinto natural; essas características não permitem que a língua seja classificada como um fato social.
III. Para o autor, a língua, entendida como um sistema estruturado e convencional, ocupa o primeiro lugar entre os fatos de linguagem.

Assinale a alternativa certa.', 4, 'Apenas a afirmativa III é correta. A I é incorreta porque, de acordo com o texto, a língua é uma parte determinada e essencial da linguagem. A II é incorreta porque, segundo o autor, a língua constitui algo adquirido e convencional e pertence ao domínio social. A III é correta: para o autor, a língua é, ao mesmo tempo, um produto social da faculdade de linguagem e um conjunto de convenções necessárias, e ocupa o primeiro lugar entre os fatos de linguagem. Alternativa B.

Fonte: CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000416', '50000000-0000-0000-0023-000000000084', 'Nenhuma afirmativa é correta.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000417', '50000000-0000-0000-0023-000000000084', 'Apenas a afirmativa III é correta.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000418', '50000000-0000-0000-0023-000000000084', 'Apenas as afirmativas I e III são corretas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000419', '50000000-0000-0000-0023-000000000084', 'Apenas a afirmativa II é correta.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000420', '50000000-0000-0000-0023-000000000084', 'Todas as afirmativas são corretas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000085', '40000000-0000-0000-0023-000000000008', 'Leia a charge a seguir.

Disponível em <http://inclusaodigital82013.blogspot.com.br/2013/>. Acesso em 15 jul. 2018.

Com base na leitura, assinale a alternativa correta.', 5, 'A charge mostra que o governo priorizou a inclusão digital em um local que não dispõe de água, propondo uma reflexão sobre o que é priorizado pelas políticas públicas (alternativa C). A é incorreta porque as condições de vida dos personagens não melhoraram com a entrega do computador — o balde virtual na tela não resolve a falta de água. B é incorreta porque a crítica não se dirige ao despreparo das pessoas, mas ao não atendimento de necessidades básicas. D é incorreta porque a charge é crítica, e não enaltecedora. E é incorreta porque a crítica refere-se à ação governamental, e a charge não mostra atitude de consumo das famílias.

Fonte: CQA/UNIP.', '/assets/question-fg24-q023.png', 'Charge: em uma paisagem de sertão com chão rachado e cactos, um caminhão com a inscrição ''Inclusão digital'' se afasta deixando um computador no chão. Uma família pobre — homem com enxada, mulher com pote de barro e criança — observa o monitor, que exibe a imagem de um balde.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000421', '50000000-0000-0000-0023-000000000085', 'A charge mostra como o acesso às novas tecnologias é importante e muda as condições de vida dos cidadãos.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000422', '50000000-0000-0000-0023-000000000085', 'A charge tem por objetivo criticar a inclusão digital, pois algumas pessoas não têm preparo suficiente para usar as novas tecnologias.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000423', '50000000-0000-0000-0023-000000000085', 'A charge propõe a reflexão sobre a prioridade das necessidades na definição das políticas públicas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000424', '50000000-0000-0000-0023-000000000085', 'A charge visa a enaltecer as políticas governamentais de inclusão digital, pois elas atingem até comunidades do sertão.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000425', '50000000-0000-0000-0023-000000000085', 'A charge denuncia o consumismo, que faz as famílias pobres adquirirem bens desnecessários.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000086', '40000000-0000-0000-0023-000000000008', 'Leia o fragmento de texto e a charge.

Exclusão digital

Pierre Lévy, filósofo francês, pensador da área de tecnologia e sociedade, afirmou que “toda nova tecnologia cria seus excluídos”. Com essa afirmação, ele não está atacando a tecnologia, mas quer lembrar que, por exemplo, antes dos telefones, não existiam pessoas sem telefone, do mesmo modo que, antes de se inventar a escrita, não existiam analfabetos. Com relação ao uso da mídia como via de acesso para aquisição e concretização da cidadania, percebe-se a existência de algumas iniciativas, no entanto, essas iniciativas ainda são pouco abrangentes quando se considera toda a potencialidade que poderia ser explorada nesse sentido.
Disponível em <https://www.infoescola.com/sociologia/exclusao-digital/>. Acesso em 13 nov. 2017 (com adaptações).

Disponível em <http://inclusaodigital82013.blogspot.com.br/2013/>. Acesso em 29 jan. 2018.

Com base na leitura, avalie as afirmativas.

I. Para Lévy, a tecnologia é ruim para a sociedade, pois sempre cria excluídos, como se vê na charge.
II. O objetivo da charge é mostrar que a internet e as redes sociais fazem parte do cotidiano de todos e são ferramentas importantes para estimular a imaginação.
III. A charge ilustra o fato de uma parcela da população estar excluída do acesso à tecnologia atual, fato também mencionado por Lévy.
IV. A charge e o texto concluem que a inclusão digital é necessária para a construção da cidadania e que a eliminação da exclusão é uma questão de tempo, pois foi assim com outras tecnologias, como o telefone e a escrita, por exemplo.
É correto o que se afirma somente em', 6, 'Alternativa C. Somente a afirmativa III é correta: Lévy considera a exclusão uma característica intrínseca de qualquer tecnologia, e essa exclusão é o tema da charge. A afirmativa I é incorreta porque Lévy afirma que toda tecnologia cria excluídos, mas não a julga ruim por isso. A II é incorreta porque a charge denuncia as desigualdades sociais, que se refletem também no acesso às tecnologias de informação e comunicação. A IV é incorreta porque, embora os dois textos abordem implicitamente a necessidade da inclusão digital, não afirmam que a superação das desigualdades é questão de tempo.

Fonte: Questão 30 – CQA/UNIP.', '/assets/question-fg24-q030.png', 'Charge "Inclusão digital", de Erasmo: em um muro de rua, um menino pobre, descalço e sentado no chão, desenhou com giz um computador e pergunta "Vamos brincar de Facebook?"; outro menino maltrapilho chega com um pedaço de papelão desenhado como teclado e responde "Vamos! Eu trouxe meu notebook!".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000426', '50000000-0000-0000-0023-000000000086', 'I e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000427', '50000000-0000-0000-0023-000000000086', 'II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000428', '50000000-0000-0000-0023-000000000086', 'III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000429', '50000000-0000-0000-0023-000000000086', 'II, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000430', '50000000-0000-0000-0023-000000000086', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000087', '40000000-0000-0000-0023-000000000008', 'Leia a charge a seguir.

Disponível em <https://charges.uol.com.br/emails-comentados/2017/05/02/desabafo-da-semana>. Acesso em 09 out. 2017.

A charge', 7, 'Alternativa D. A charge indica que, dependendo da posição, a pessoa vê um "seis" ou um "nove", ou seja, alude a uma situação em que o certo e o errado dependem da posição do observador. A é incorreta porque não há referência ao universo lúdico; B, porque o foco não é a falta de aproximação entre as pessoas; C, porque a charge mostra a divergência de opiniões em função dos pontos de vista sem criticá-la, indicando a validade de mais de um ponto de vista; E, porque não são colocadas situações distintas em termos de ideologia.

Fonte: Questão 36 – CQA/UNIP.', '/assets/question-fg24-q036.png', 'Charge com dois homens frente a frente; entre eles, no chão, há um número desenhado. O da esquerda diz "SEIS" e o da direita diz "NOVE".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000431', '50000000-0000-0000-0023-000000000087', 'retrata um jogo infantil semelhante à “amarelinha”, mas adaptado aos adultos.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000432', '50000000-0000-0000-0023-000000000087', 'ilustra o isolamento em que as pessoas vivem atualmente.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000433', '50000000-0000-0000-0023-000000000087', 'faz uma crítica à falta de convergência de opiniões entre as pessoas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000434', '50000000-0000-0000-0023-000000000087', 'apresenta uma situação em que o correto e o incorreto dependem do ponto de vista.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000435', '50000000-0000-0000-0023-000000000087', 'defende a livre manifestação de ideias ideologicamente distintas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000088', '40000000-0000-0000-0023-000000000008', '(Enade 2016) A Lei Nº 8.213/1991 assegura a contratação de pessoas com deficiência tanto no serviço público quanto em empresas privadas que empreguem cem trabalhadores ou mais. Todavia, ainda não é tão simples a inserção dessas pessoas no mercado de trabalho, como ilustra a figura.

Disponível em <www.multiplicandocidadania.com.br>. Acesso em 30 jul. 2016.

A respeito da inserção de pessoas com deficiência no mercado de trabalho, avalie as afirmativas.

I. Assegurada por lei, a contratação de profissionais com deficiência é cada vez mais frequente no serviço público, contudo a regulamentação de cotas para esses profissionais não abrange as empresas privadas.
II. As pessoas com deficiência passaram a ter mais chances de inserção no mercado de trabalho, mas, em geral, elas ainda enfrentam preconceito nos locais de trabalho.
III. Um dos maiores empecilhos para a inserção de profissionais com deficiência no mercado de trabalho é de natureza cultural e envolve estereótipos e discriminação.
É correto o que se afirma em', 8, 'Alternativa D. A afirmativa II é correta: a Lei Nº 8.213/1991 dá às pessoas com deficiência mais chances no mercado de trabalho, mas a charge ilustra o preconceito em relação a elas, frequentemente vistas como incapazes. A III é correta: a charge indica que um dos maiores problemas enfrentados por essas pessoas é o preconceito no local de trabalho. A I é incorreta porque a lei assegura a contratação em empresas com mais de 100 funcionários tanto no setor público quanto no privado.

Fonte: Questão 40 – Enade 2016.', '/assets/question-fg24-q040.png', 'Charge de Ricardo Ferraz: uma mulher em cadeira de rodas trabalha em um computador enquanto colegas a observam e comentam "Incrível!", "Parece milagre!", "É inacreditável o que estou vendo!" e pensam "Pensei que ela não seria capaz para tal tarefa!". Ela pensa: "Um dia eles vão se acostumar que não somos E.T.!".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000436', '50000000-0000-0000-0023-000000000088', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000437', '50000000-0000-0000-0023-000000000088', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000438', '50000000-0000-0000-0023-000000000088', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000439', '50000000-0000-0000-0023-000000000088', 'II e III, apenas.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000440', '50000000-0000-0000-0023-000000000088', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000089', '40000000-0000-0000-0023-000000000008', 'Analise a ilustração e as afirmativas a seguir.

Disponível em <https://www.facebook.com/137459689780175/photos/a.409068539285954.1073741892.137459689780175>. Acesso em 15 out. 2015.

I. A ilustração aponta o aspecto positivo das redes sociais na construção da autoestima.
II. Segundo a ilustração, as curtidas recebidas na página da rede social representam a aprovação do outro, o que alimenta o ego do indivíduo e o torna mais sensível à coletividade.
III. O foco da crítica da ilustração é o uso das redes sociais como forma de exposição da intimidade das pessoas.
Assinale a alternativa correta.', 9, 'Alternativa A. Nenhuma afirmativa está correta. A I é incorreta porque a ilustração aponta o aspecto negativo das redes sociais: a desconstrução da autoestima por meio de curtidas ("likes") jogadas em um comedouro rotulado de "ego". A II é incorreta porque a ilustração não indica que as curtidas tornam o indivíduo mais sensível à coletividade. A III é incorreta porque a ilustração não foca a exposição da intimidade das pessoas nas redes sociais.

Fonte: Questão 45 – CQA/UNIP.', '/assets/question-fg24-q045.png', 'Ilustração: mãos despejam de uma caixa com o logotipo do Facebook vários ícones de "curtir" (polegar para cima), como se fossem ração, em uma tigela de animal vermelha com a palavra "EGO".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000441', '50000000-0000-0000-0023-000000000089', 'Nenhuma afirmativa está correta.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000442', '50000000-0000-0000-0023-000000000089', 'Apenas a afirmativa I está correta.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000443', '50000000-0000-0000-0023-000000000089', 'Apenas a afirmativa II está correta.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000444', '50000000-0000-0000-0023-000000000089', 'Apenas a afirmativa III está correta.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000445', '50000000-0000-0000-0023-000000000089', 'Apenas as afirmativas II e III estão corretas.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000009', '10000000-0000-0000-0000-000000000003', 'Banco de questões — Parte 3');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000090', '40000000-0000-0000-0023-000000000009', 'Leia a charge e a crônica a seguir.

Disponível em <http://fotografia.folha.uol.com.br/galerias/38941-charges-outubro-de-2015#foto-562881>. Acesso em 10 dez. 2015.

A Foto
Luís Fernando Veríssimo

Foi numa festa de família, dessas de fim de ano. Já que o bisavô estava morre não morre, decidiram tirar uma fotografia de toda a família reunida, talvez pela última vez. A bisa e o biso sentados, filhos, filhas, noras, genros e netos em volta, bisnetos na frente, esparramados pelo chão. Castelo, o dono da câmera, comandou a pose, depois tirou o olho do visor e ofereceu a câmera a quem ia tirar a fotografia. Mas quem ia tirar a fotografia? — Tira você mesmo, ué. — Ah, é? E eu não saio na foto? O Castelo era o genro mais velho. O primeiro genro. O que sustentava os velhos. Tinha que estar na fotografia. — Tiro eu — disse o marido da Bitinha. — Você fica aqui — comandou a Bitinha. Havia certa resistência ao marido da Bitinha na família. A Bitinha, orgulhosa, insistia para que o marido reagisse. “Não deixa eles te humilharem, Mário Cesar”, dizia sempre. O Mário Cesar ficou firme onde estava, do lado da mulher. A própria Bitinha fez a sugestão maldosa: — Acho que quem deve tirar é o Dudu… O Dudu era o filho mais novo de Andradina, uma das noras, casada com o Luiz Olavo. Havia a suspeita, nunca claramente anunciada, de que não fosse o filho do Luiz Olavo. O Dudu se prontificou a tirar a fotografia, mas Andradina segurou o filho. — Só faltava essa, o Dudu não sair. E agora? — Pô, Castelo. Você disse que essa câmera só faltava falar. E não tem nem timer! O Castelo impávido. Tinham ciúmes dele. Porque ele tinha um Santana do ano. Porque comprara a câmera num duty free da Europa. Aliás, o apelido dele entre os outros era “Dutifri”, mas ele não sabia. — Revezamento — sugeriu alguém — Cada genro bate uma foto em que ele não aparece, e… A ideia foi sepultada em protestos. Tinha que ser toda a família reunida em volta do biso. Foi quando o próprio biso se ergueu, caminhou decididamente até o Castelo e arrancou a câmera da sua mão. — Dá aqui. — Mas seu Domício… — Vai pra lá e fica quieto. — Papai, o senhor tem que sair na foto. Senão não tem sentido! — Eu fico implícito — disse o velho, já com o olho no visor. E antes que houvesse mais protestos, acionou a câmera, tirou a foto e foi dormir.
VERISSIMO, L. F. Comédias para se Ler na Escola. Rio de Janeiro: Objetiva, 2001.

Com base na leitura, avalie as afirmativas e assinale a alternativa correta.

I. A charge e o texto têm em comum a ideia de que uma fotografia é um relato objetivo e fidedigno da realidade.
II. A charge e o texto mostram que as inovações tecnológicas melhoram a vida das pessoas, uma vez que, na crônica, a falta de dispositivos avançados impediu o registro da família toda.
III. A charge e o texto mostram a foto como um registro que tem como objetivo expor situações positivas do cotidiano, visando ao olhar de aprovação dos outros nas redes sociais.', 1, 'Alternativa A. Nenhuma afirmativa é correta. A I é incorreta: na charge, uma mulher tira uma foto de si mesma com um carrinho de supermercado cheio, mas na realidade compra apenas o conteúdo de uma sacola; no texto, o bisavô tira a foto e aparece "implicitamente". Logo, ambos remetem à ideia de que uma foto pode não ser um relato objetivo e fidedigno da realidade. A II é incorreta porque não há referência a melhorias proporcionadas por inovações tecnológicas. A III é incorreta porque o texto sequer menciona o uso de redes sociais.

Fonte: Questão 46 – CQA/UNIP.', '/assets/question-fg24-q046.png', 'Charge de Jean Galvão em dois quadros: no primeiro, uma mulher tira uma selfie ao lado de um carrinho de supermercado lotado de produtos; no segundo, a mesma mulher caminha pela rua levando apenas uma pequena sacola.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000446', '50000000-0000-0000-0023-000000000090', 'Nenhuma afirmativa é correta.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000447', '50000000-0000-0000-0023-000000000090', 'Apenas as afirmativas II e III são corretas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000448', '50000000-0000-0000-0023-000000000090', 'Apenas as afirmativas I e II são corretas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000449', '50000000-0000-0000-0023-000000000090', 'Apenas a afirmativa II é correta.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000450', '50000000-0000-0000-0023-000000000090', 'Apenas a afirmativa III é correta.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000091', '40000000-0000-0000-0023-000000000009', '(Enade 2015 – com adaptações). Leia o texto a seguir.

A alfabetização midiática e informacional tem como proposta desenvolver a capacidade dos cidadãos de utilizar mídias, bibliotecas, arquivos e outros provedores de informação como ferramentas para a liberdade de expressão, o pluralismo, o diálogo e a tolerância intercultural, que contribuem para o debate democrático e a boa governança. Nos últimos anos, uma ferramenta de grande valia para o aprendizado, dentro e fora da sala de aula, têm sido os dispositivos móveis. Como principal meio de acesso à internet e, por conseguinte, às redes sociais, o telefone celular tem sido a ferramenta mais importante de utilização social das diferentes mídias, com apropriação de seu uso e significado, sendo, assim, uma das principais formas para o letramento digital da população. Esse letramento desenvolve-se em vários níveis, desde a simples utilização de um aplicativo de conversação com colegas até a utilização em transações financeiras nacionais e internacionais.
WILSON, C. et al. Alfabetização midiática e informacional: currículo para formação de professores. Brasília: UNESCO, 2013 (com adaptações).

Com base na leitura, avalie as asserções e a relação entre elas.

I. Para ser considerada digitalmente letrada, a pessoa deve acessar as redes sociais por meio dos aparelhos celulares e dispositivos móveis.
PORQUE
II. Todas as pessoas letradas digitalmente desenvolvem as mesmas habilidades de comunicação e ação, que incluem desde a simples utilização de um aplicativo de conversação até a realização de transações financeiras nacionais e internacionais.
A respeito dessas asserções, assinale a opção correta.', 2, 'Alternativa B. As duas asserções são falsas. A I é falsa porque, embora o texto aponte o celular como uma das principais formas de letramento digital da população, existem pessoas digitalmente letradas que não usam o celular nem as redes sociais. A II é falsa porque, segundo o texto, o letramento digital "desenvolve-se em vários níveis", desde a simples utilização de um aplicativo de conversação até transações financeiras; ou seja, as pessoas letradas digitalmente não desenvolvem, necessariamente, as mesmas habilidades de comunicação e ação.

Fonte: Questão 51 – Enade 2015 – com adaptações.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000451', '50000000-0000-0000-0023-000000000091', 'As asserções I e II são proposições verdadeiras, e a II é uma justificativa correta da I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000452', '50000000-0000-0000-0023-000000000091', 'As asserções I e II são proposições falsas.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000453', '50000000-0000-0000-0023-000000000091', 'As asserções I e II são proposições verdadeiras, e a II não é uma justificativa correta da I.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000454', '50000000-0000-0000-0023-000000000091', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000455', '50000000-0000-0000-0023-000000000091', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000092', '40000000-0000-0000-0023-000000000009', 'Considere a figura e o texto a seguir.

Figura: fotografia de uma parede branca com a pichação “PAREDE BRANCA POVO MUDO!”.
Disponível em <http://coletivodar.org/wp-content/uploads/2014/08/parede.jpg>. Acesso em 04 mar. 2015.

Se pensarmos nas características que dão identidade ao ato de pichar e de grafitar, veremos que ambos os segmentos se comunicam muito mais do que se imagina ou que, intencionalmente, por meio de alguns veículos de comunicação e poder (parte da mídia e Estado), se faz acreditar. A prática de pintar e escrever em paredes está presente na história da humanidade desde a chamada pré-história. De lá para cá, essa prática esteve inserida e foi influenciada por diferentes contextos históricos, culturais e geográficos. Vivemos ainda hoje num contexto de uma sociedade capitalista que impõe a uma grande parcela da população a situação de carência em diferentes aspectos. Muito nos chama a atenção a carência de recursos econômicos, mas, atrelada a ela, está a carência de bens simbólicos, de produção de representações e cultura. Os grafites e as pichações atuais nascem da necessidade humana da produção de representações que lhe é negada. Essa é uma característica comum a ambos e que leva a outras inevitáveis. São elas a transgressão - o grafite e as pichações devem transgredir o espaço urbano em sua estética e forma de organização e, assim, devem ser realizados sem autorização. Serem públicos - as pichações e os grafites têm que estar em público, por isso são feitos nas ruas, apropriando-se de qualquer suporte que a cidade ofereça. Isso ocorre pelo objetivo de proporcionar o acesso à arte ao maior número de pessoas, independentemente de etnia, gênero ou classe social. Também pela necessidade que os pichadores e os grafiteiros têm de serem vistos, serem reconhecidos pelo seu meio social e pela sociedade como um todo, ainda que, em alguns casos, de forma negativa, sanando assim, em parte, a invisibilidade a que muitas vezes estão submetidos por pertencerem, em geral, às camadas economicamente mais pobres da sociedade. Efemeridade - grafite e pichações, por ocuparem as ruas, os muros, estão sujeitos a todos os tipos de intervenção que se faça no mesmo espaço. Assim, são manifestações que tendem a permanecer pouco tempo onde estão.
Thiago Santa Rosa, pesquisador da Universidade Federal de Pernambuco, em entrevista ao Diário de Pernambuco.
Disponível em <http://www.diariodepernambuco.com.br/app/noticia/vida-urbana/2015/10/19/interna_vidaurbana,604348/pesquisador-estuda-o-universo-da-pichacao-e-da-grafitagem-no-recife.shtml>. Acesso em 15 mar. 2016.

I. A figura sugere que a pichação é uma forma de expressão popular, que dá voz àqueles que não dispõem dos meios de comunicação socialmente legitimados, o que também se confirma no texto.
II. De acordo com o texto, pichação e grafite são manifestações transgressoras, realizadas em lugares proibidos, e, por isso, degradam o patrimônio público.
III. Segundo o texto, os pichadores buscam reconhecimento, na tentativa de compensar a invisibilidade social a que estão submetidos.
É correto o que se afirma somente em', 3, 'Alternativa D. A afirmativa I é correta: a frase "parede branca, povo mudo" mostra a pichação como forma de expressão popular, e o trecho "os grafites e as pichações atuais nascem da necessidade humana da produção de representações que lhe é negada" confirma essa visão. A III é correta: o texto fala da necessidade que pichadores e grafiteiros têm de serem vistos e reconhecidos, sanando em parte a invisibilidade a que estão submetidos. A II é incorreta porque o texto diz que essas manifestações devem transgredir o espaço urbano e ser realizadas sem autorização, mas nada afirma sobre degradarem o patrimônio público.

Fonte: Questão 52 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000456', '50000000-0000-0000-0023-000000000092', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000457', '50000000-0000-0000-0023-000000000092', 'II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000458', '50000000-0000-0000-0023-000000000092', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000459', '50000000-0000-0000-0023-000000000092', 'I e III.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000460', '50000000-0000-0000-0023-000000000092', 'I e II.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000093', '40000000-0000-0000-0023-000000000009', 'Leia a charge a seguir.

Disponível em <http://sorisomail.com/img/1304789819776.jpg>. Acesso em 18 jun. 2016.
Assinale a alternativa que indica um ditado popular que tenha relação com a charge.', 4, 'Alternativa A. Na charge, o pássaro maior não percebe que, consideradas as proporções, está oprimido em um espaço menor do que o outro. A crítica dirige-se às pessoas que não enxergam a própria realidade, o que corresponde ao ditado "O maior cego é aquele que se recusa a ver".

Fonte: Questão 62 – CQA/UNIP.', '/assets/question-fg24-q062.png', 'Charge de Montt: um pássaro enorme, espremido dentro de uma gaiola grande, diz a um pássaro pequeno, folgado em uma gaiola pequena: "Eu tenho pena de pássaros como você, Adalberto. Eu morreria de claustrofobia se vivesse em uma gaiola tão pequena".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000461', '50000000-0000-0000-0023-000000000093', '“O maior cego é aquele que se recusa a ver”.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000462', '50000000-0000-0000-0023-000000000093', '“Mais vale um pássaro na mão do que dois voando”.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000463', '50000000-0000-0000-0023-000000000093', '“Tão grande é o erro como o que erra”.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000464', '50000000-0000-0000-0023-000000000093', '“A grama do vizinho é sempre mais verde”.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000465', '50000000-0000-0000-0023-000000000093', '“As melhores essências estão nos menores frascos”.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000094', '40000000-0000-0000-0023-000000000009', 'Considere a ilustração e as afirmativas a seguir.

Disponível em <http://www.materiaincognita.com.br/wp-content/uploads/2012/04/TV-faz-mal-ao-cerebro.jpg>. Acesso em 20 jun. 2016.

I. O objetivo da ilustração é mostrar que os meios de comunicação tecem o conhecimento das crianças, contribuindo para um mundo mais bem informado.
II. A ilustração é uma crítica aos meios de comunicação ultrapassados, que não promoviam o acesso à informação como a internet faz atualmente.
III. A ilustração sugere que os meios de comunicação de massa provocam perda de autonomia do raciocínio.
É correto o que se afirma somente em', 5, 'Alternativa C. Somente a afirmativa III é correta: a figura mostra a criança perdendo seu raciocínio próprio ao ficar exposta à televisão. A I é incorreta porque a ilustração critica o modo como os meios de comunicação desfazem os pensamentos próprios dos indivíduos. A II é incorreta porque a crítica refere-se à falta de pensamento crítico causada pelos meios de comunicação, e não a uma questão de desenvolvimento tecnológico.

Fonte: Questão 65 – CQA/UNIP.', '/assets/question-fg24-q065.png', 'Ilustração: de dentro da tela de um televisor, duas mãos enrolam um novelo de lã cujo fio sai da cabeça de uma criança ajoelhada diante do aparelho, desfazendo o "tricô" de seu cérebro.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000466', '50000000-0000-0000-0023-000000000094', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000467', '50000000-0000-0000-0023-000000000094', 'II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000468', '50000000-0000-0000-0023-000000000094', 'III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000469', '50000000-0000-0000-0023-000000000094', 'I e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000470', '50000000-0000-0000-0023-000000000094', 'II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000095', '40000000-0000-0000-0023-000000000009', 'Leia os quadrinhos e o trecho a seguir, que expõe o pensamento do professor e jornalista Ciro Marcondes Filho.

Disponível em <http://sites.uai.com.br/app/noticia/saudeplena/noticias/2014/03/10/noticia_saudeplena,147743/pesquisa-usa-personagens-de-tirinhas-para-explicar-funcao-de-estereoti.shtml>. Acesso em 08 nov. 2014.

Marcondes Filho (1986) descreve a prática sensacionalista como nutriente psíquico, desviante ideológico e descarga de pulsões instintivas. Caracteriza sensacionalismo como “o grau mais radical da mercantilização da informação: tudo o que se vende é aparência e, na verdade, vende-se aquilo que a informação interna não irá desenvolver melhor do que a manchete. Esta está carregada de apelos às carências psíquicas das pessoas e explora-as de forma sádica, caluniadora e ridicularizadora. (...) No jornalismo sensacionalista, as notícias funcionam como pseudoalimentos às carências do espírito. (...) O jornalismo sensacionalista extrai do fato, da notícia, a sua carga emotiva e apelativa e a enaltece. Fabrica uma nova notícia que a partir daí passa a se vender por si mesma”.
Disponível em <http://www.wejconsultoria.com.br/site/wp-content/uploads/2013/04/Danilo-Angrimani-Sobrinho-Espreme-que-sai-sangue.pdf>. Acesso em 8 nov. 2014.

Com base na leitura e nos seus conhecimentos, analise as asserções e assinale a alternativa correta.

I. A reação do personagem diante da televisão revela uma visão antagônica àquela apresentada por Marcondes Filho sobre o sensacionalismo.
PORQUE
II. De acordo com Marcondes Filho, as notícias sensacionalistas suprem as carências de informação dos receptores, uma vez que são comprometidas com os elementos factuais essenciais.', 6, 'Alternativa E. As duas asserções são falsas. A I é falsa porque a reação do personagem não é antagônica ao que afirma Marcondes Filho: ele comenta que o sensacionalismo explora as carências psíquicas das pessoas e, assim, elas são atraídas. A II é falsa porque o autor não afirma que as notícias sensacionalistas são comprometidas com os elementos factuais essenciais; para ele, o sensacionalismo extrai dos fatos sua carga mais apelativa.

Fonte: Questão 70 – CQA/UNIP.', '/assets/question-fg24-q070.png', 'Tirinha de Calvin em três quadros: Calvin diante da TV diz "Chamas a isto noticiário?! Isto não é informativo!"; depois "Isto é poluição sonora! Diversão! Sensacionalismo!"; no último, sentado e sorridente diante da TV, diz "Felizmente, é só para o que tenho paciência.".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000471', '50000000-0000-0000-0023-000000000095', 'As duas asserções são verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000472', '50000000-0000-0000-0023-000000000095', 'As duas asserções são verdadeiras, e a segunda não justifica a primeira.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000473', '50000000-0000-0000-0023-000000000095', 'A asserção I é verdadeira, e a II é falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000474', '50000000-0000-0000-0023-000000000095', 'A asserção I é falsa, e a II é verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000475', '50000000-0000-0000-0023-000000000095', 'As duas asserções são falsas.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000096', '40000000-0000-0000-0023-000000000009', 'Leia o texto a seguir.

Autorretrato "mágico" de Da Vinci foi escondido de Hitler

Um dos autorretratos mais famosos do mundo está em Turim, na Itália, e raramente é exibido ao público. É o autorretrato de Leonardo da Vinci, feito há 500 anos. Sua fama vem não apenas do fato de ter sido produzido por Da Vinci, mas também por seus supostos poderes mágicos. Segundo a lenda, o olhar de Da Vinci em seu autorretrato é tão intenso que aquele que o observa recebe uma força extraordinária. Diz-se, inclusive, que foi devido a esse poder místico, e não ao valor cultural ou monetário do desenho, que ele foi levado de Turim para Roma durante a Segunda Guerra Mundial. Isso porque ninguém queria que o quadro caísse nas mãos de Adolph Hitler. Ninguém queria correr o risco de dar a Hitler ainda mais poderes. Essa foi, na época, a única obra retirada de toda a vasta coleção de desenhos e manuscritos da Biblioteca Real de Turim.
O atual diretor da biblioteca, Giovanni Saccani, disse que ninguém sabe ao certo onde o quadro estava escondido. "Para evitar que os nazistas o levassem, colocou-se em prática uma grande operação para transportá-lo em total sigilo para Roma".
Apesar da importância da obra, não há um consenso entre especialistas se ela é mesmo um autorretrato de Da Vinci. "Ele não era fã da ideia de autorretratos", afirma James Hall, autor do livro "O autorretrato: uma história cultural", que duvida que o retrato tenha sido feito por Da Vinci. Já Saccani, diretor da Biblioteca Real, não tem dúvidas: "O poder expressivo de seu rosto está absolutamente aliado a uma emoção e uma habilidade que apenas Leonardo podia ter".
Atualmente, o autorretrato é considerado tão valioso que há um decreto dizendo que só se pode mudá-lo de lugar com uma permissão ministerial. No entanto, nas próximas semanas, 50 pessoas por hora terão permissão para visitar o local. Apesar de haver mais de 80 importantes obras do porte de Rembrandt e Van Dyck, a maioria dos visitantes estará lá para ver o famoso autorretrato "mágico" de Da Vinci. E muitas delas certamente terão em mente outra lenda sobre o quadro: diz-se que antes de fazer uma prova, muitos estudantes revisam a matéria em um lugar na biblioteca que fica diretamente em cima do "porão" onde está o autorretrato. Segundo essa crença popular, quem estuda perto da genialidade de Leonardo da Vinci é contagiado por ela.
Disponível em <http://entretenimento.ne10.uol.com.br/artes-visuais/noticia/2014/11/04/autorretrato-magico-de-da-vinci-foi-escondido-de-hitler-517688.php>. Acesso em 05 nov. 2014 (com adaptações).

Com base na leitura, avalie as afirmativas e assinale a alternativa correta.

I. De acordo com o texto, o quadro foi levado de Turim para Roma porque seu alto valor interessava aos nazistas.
II. Considerando a crença popular, quem estuda olhando para as obras de Leonardo da Vinci é contagiado por sua sabedoria.
III. A comprovação do poder místico do autorretrato de Da Vinci está no fato de os alunos que estudam perto da obra terem bons resultados nas provas.', 7, 'Alternativa E. Nenhuma afirmativa é correta. A I é incorreta porque, de acordo com o texto, o quadro foi levado para Roma na época da Segunda Guerra devido ao seu suposto poder místico, e não ao seu valor. A II é incorreta porque o texto não afirma que o aluno deve estudar olhando para as obras de Leonardo da Vinci; segundo a matéria, "quem estuda perto da genialidade de Leonardo da Vinci é contagiado por ela". A III é incorreta porque não há referências ao desempenho dos alunos que estudam perto da obra.

Fonte: Questão 85 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000476', '50000000-0000-0000-0023-000000000096', 'Apenas a afirmativa I é correta.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000477', '50000000-0000-0000-0023-000000000096', 'Apenas a afirmativa II é correta.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000478', '50000000-0000-0000-0023-000000000096', 'Apenas a afirmativa III é correta.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000479', '50000000-0000-0000-0023-000000000096', 'Apenas as afirmativas II e III são corretas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000480', '50000000-0000-0000-0023-000000000096', 'Nenhuma afirmativa é correta.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000097', '40000000-0000-0000-0023-000000000009', '(Enade 2011). Exclusão digital é um conceito que diz respeito às extensas camadas sociais que ficaram à margem do fenômeno da sociedade da informação e da extensão das redes digitais. O problema da exclusão digital se apresenta como um dos maiores desafios dos dias de hoje, com implicações diretas e indiretas sobre os mais variados aspectos da sociedade contemporânea. Nessa nova sociedade, o conhecimento é essencial para aumentar a produtividade e a competição global. É fundamental para a invenção, para a inovação e para a geração de riqueza. As tecnologias de informação e comunicação (TICs) proveem uma fundação para a construção e aplicação do conhecimento nos setores públicos e privados. É nesse contexto que se aplica o termo exclusão digital, referente à falta de acesso às vantagens e aos benefícios trazidos por essas novas tecnologias, por motivos sociais, econômicos, políticos ou culturais.

Considerando as ideias do texto, avalie as afirmativas.

I. Um mapeamento da exclusão digital no Brasil permite aos gestores de políticas públicas escolherem o público-alvo de possíveis ações de inclusão digital.
II. O uso das TICs pode cumprir um papel social ao prover informações àqueles que tiveram esse direito negado ou negligenciado e, portanto, permitir maiores graus de mobilidade social e econômica.
III. O direito à informação diferencia-se dos direitos sociais, uma vez que esses estão focados nas relações entre os indivíduos e, aquele, na relação entre o indivíduo e o conhecimento.
IV. O maior problema de acesso digital no Brasil está na deficitária tecnologia existente em território nacional, muito aquém da disponível na maior parte dos países do primeiro mundo.
É correto apenas o que se afirma em', 8, 'Alternativa A. A afirmativa I é correta porque a adequada definição do público-alvo de ações de inclusão digital requer que os gestores de políticas públicas façam um mapeamento da exclusão digital. A II é correta porque a inclusão digital, que permite maior mobilidade social e econômica, ocorre também pelo uso das TICs. A III é incorreta porque o direito à informação também é um direito social. A IV é incorreta porque o problema da exclusão digital no Brasil não é consequência de tecnologia deficitária.

Fonte: Questão 100 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000481', '50000000-0000-0000-0023-000000000097', 'I e II.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000482', '50000000-0000-0000-0023-000000000097', 'II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000483', '50000000-0000-0000-0023-000000000097', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000484', '50000000-0000-0000-0023-000000000097', 'I, II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000485', '50000000-0000-0000-0023-000000000097', 'I, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000098', '40000000-0000-0000-0023-000000000009', '(Enade 2014 – com adaptações). Leia o texto a seguir.

O trecho da música “Nos Bailes da Vida”, de Milton Nascimento, “todo artista tem de ir aonde o povo está”, é antigo, e a música, de tão tocada, acabou por se tornar um estereótipo de tocadores de violões e de rodas de amigos em Visconde de Mauá, nos anos 1970. Em tempos digitais, porém, ela ficou mais atual do que nunca. É fácil entender o porquê: antigamente, quando a informação se concentrava em centros de exposição, veículos de comunicação, editoras, museus e gravadoras, era preciso passar por uma série de curadores, para garantir a publicação de um artigo ou livro, a gravação de um disco ou a produção de uma exposição. O mesmo funil, que poderia ser injusto e deixar grandes talentos de fora, simplesmente porque não tinham acesso às ferramentas, às pessoas ou às fontes de informação, também servia como filtro de qualidade. Tocar violão ou encenar uma peça de teatro em um grande auditório costumava ter um peso muito maior do que fazê-lo em um bar, um centro cultural ou uma calçada. Nas raras ocasiões em que esse valor se invertia, era justamente porque, para uso do espaço “alternativo”, havia mecanismos de seleção tão ou mais rígidos que os do espaço oficial.
RADFAHRER, L. Todo artista tem de ir aonde o povo está.
Disponível em <http://novo.itaucultura.org.br>. Acesso em 29 jul. 2014 (com adaptações).

A partir do texto acima, avalie as asserções a seguir e a relação proposta entre elas.

I. O processo de evolução tecnológica da atualidade democratiza a produção e a divulgação de obras artísticas, reduzindo a importância que os centros de exposição tinham nos anos 1970.
PORQUE
II. As novas tecnologias podem fazer com que artistas sejam independentes, montem seus próprios ambientes de produção e disponibilizem seus trabalhos para grande número de pessoas.
A respeito dessas asserções, assinale a opção correta.', 9, 'Alternativa A. As duas asserções são verdadeiras e a II justifica a I. O texto afirma que antigamente era preciso passar por uma série de curadores em centros de exposição, veículos de comunicação, editoras, museus e gravadoras, e que apresentar-se em um grande auditório tinha peso muito maior do que em um bar ou na calçada. Conclui-se que a evolução tecnológica pode democratizar a produção e a divulgação de obras artísticas, diminuindo a importância desses centros (I), porque as novas tecnologias permitem que artistas sejam independentes, montem seus ambientes de produção e disponibilizem seus trabalhos para muitas pessoas (II).

Fonte: Questão 105 – Enade 2014 – com adaptações.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000486', '50000000-0000-0000-0023-000000000098', 'As asserções I e II são proposições verdadeiras, e a II é uma justificativa correta da I.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000487', '50000000-0000-0000-0023-000000000098', 'As asserções I e II são proposições verdadeiras, e a II não é uma justificativa correta da I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000488', '50000000-0000-0000-0023-000000000098', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000489', '50000000-0000-0000-0023-000000000098', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000490', '50000000-0000-0000-0023-000000000098', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000010', '10000000-0000-0000-0000-000000000004', 'Banco de questões — Parte 1');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000099', '40000000-0000-0000-0023-000000000010', 'As comunicações de um software cliente com o respectivo servidor instalado em um equipamento em uma LAN (local area network) apresentam lentidão. Após várias reclamações dos usuários, o responsável pelo software e o gerente de redes foram convocados para analisar o problema. A partir de uma análise da topologia da rede, foi identificado que o departamento possuía 45 microcomputadores clientes na mesma LAN, interligados ao servidor por meio de um único hub, conforme ilustrado na figura a seguir. Concluiu-se que o problema de lentidão estava relacionado ao elevado número de colisões na LAN.

A solução correta para esse problema hipotético é a substituição do hub por', 1, 'O switch direciona o tráfego entre origem e destino, reduzindo colisões e melhorando o desempenho.

Fonte: Questão 37 – Enade 2008.', '/assets/question-t03-q03.png', 'Clientes 1, 2, 3, até 45, e o servidor estão conectados ao mesmo hub.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000491', '50000000-0000-0000-0023-000000000099', 'outros 4 hubs interligados contendo, cada um, menos portas de conexão, o que resultaria na diminuição do volume de colisões na LAN e aumentaria o desempenho da rede.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000492', '50000000-0000-0000-0023-000000000099', 'um switch, que permitiria a diminuição do volume de colisões e uma melhoria no desempenho da rede.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000493', '50000000-0000-0000-0023-000000000099', 'um switch, que traria benefícios relacionados ao desempenho da rede, uma vez que o número de colisões permaneceria inalterado.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000494', '50000000-0000-0000-0023-000000000099', 'um switch, que diminuiria o desempenho da rede, uma vez que aumentaria o volume de colisões.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000495', '50000000-0000-0000-0023-000000000099', 'um switch, que aumentaria o volume de colisões e melhoraria o desempenho da rede.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000100', '40000000-0000-0000-0023-000000000010', 'Considere o arranjo computacional apresentado a seguir.

A característica fundamental esperada para tais sistemas de modo a ter o menor impacto sobre a experiência do usuário final é', 2, 'Interfaces transparentes entre as entidades permitem comunicação sem expor sua implementação interna.

Fonte: Questão 15 – Enade 2014.', '/assets/question-t06-q02.png', 'Computador com seta para Dados pessoais e ligação bidirecional com Aplicação I na Rede pública. Aplicação I aponta para Base de dados II e para Aplicação II. Aplicação II aponta para Base de dados I, desenhada fora da nuvem da rede pública.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000496', '50000000-0000-0000-0023-000000000100', 'a transparência entre as entidades do sistema.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000497', '50000000-0000-0000-0023-000000000100', 'a linguagem de programação orientada a eventos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000498', '50000000-0000-0000-0023-000000000100', 'o hardware com elevada taxa de processamento de dados.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000499', '50000000-0000-0000-0023-000000000100', 'a base de dados deve estar localizada no mesmo espaço fixo.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000500', '50000000-0000-0000-0023-000000000100', 'a independência quanto à disponibilidade de conexão à rede de comunicação de dados.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000101', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. O serviço DNS (Domain Name System) traduz nomes alfanuméricos de hosts em endereços numéricos, de acordo com o protocolo IP (Internet Protocol). Essa ação é comumente chamada de resolução de endereço. TANENBAUM, A. S. Redes de Computadores. Rio de Janeiro: Campus, 2003 (com adaptações).

Considere um conjunto de computadores conectados em uma rede local, os quais têm à sua disposição um servidor DNS capaz de resolver endereços, sejam eles internos ou externos. Nesse contexto, avalie as afirmativas a seguir.

I. O servidor DNS também executa funções de cliente DNS quando não é autoritativo para determinado endereço.

II. A adoção do IPv6 (Internet Protocol, versão 6) dispensará serviços de DNS, pois suas funções serão incorporadas pelo próprio protocolo IP.

III. O cache DNS permite que determinada requisição do cliente DNS possa ser resolvida sem que seja necessário recorrer a outro serviço DNS.

IV. O protocolo DNS depende de um banco de dados distribuído. É correto apenas o que se afirma em', 3, 'I, III e IV são corretas: DNS pode consultar outros servidores, reutiliza cache e usa base distribuída; IPv6 não elimina DNS.

Fonte: Questão 26 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000501', '50000000-0000-0000-0023-000000000101', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000502', '50000000-0000-0000-0023-000000000101', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000503', '50000000-0000-0000-0023-000000000101', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000504', '50000000-0000-0000-0023-000000000101', 'I, III e IV.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000505', '50000000-0000-0000-0023-000000000101', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000102', '40000000-0000-0000-0023-000000000010', 'No cenário de uma economia globalizada, cresce o interesse pelo empreendedorismo e pela busca de meios que levem a uma maior produtividade, competitividade e inovação. Os avanços das tecnologias da informação e comunicação (TIC) auxiliam esse crescimento. Atualmente, uma parcela significativa dos negócios tem uma dependência forte das TIC. Desse modo, manter a disponibilidade da informação e comunicação e manter os negócios operando, sem qualquer paralização, é indispensável. Porém, é preciso analisar o que pode ser afetado, qual o impacto financeiro e quais os impactos na imagem e na reputação da empresa, se cada um dos processos de negócio sofresse uma paralização por conta da TIC. A fim de mitigar possíveis riscos, é recomendável documentar um plano para eliminar ou reduzir a possibilidade de ocorrer cenários de indisponibilidade da TIC. Nessa situação, é preciso elaborar um', 4, 'O plano de contingência prevê alternativas para evitar a interrupção dos serviços diante de falhas ou eventualidades.

Fonte: Questão 12 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000506', '50000000-0000-0000-0023-000000000102', 'plano de negócio.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000507', '50000000-0000-0000-0023-000000000102', 'documento de visão.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000508', '50000000-0000-0000-0023-000000000102', 'plano de contingência.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000509', '50000000-0000-0000-0023-000000000102', 'plano de gerência de riscos', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000510', '50000000-0000-0000-0023-000000000102', 'plano de gerenciamento de projetos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000103', '40000000-0000-0000-0023-000000000010', 'Os termos inovação e empreendedorismo dizem respeito à prática da gestão e à mudança criativa. A inovação preocupa-se, sobretudo, com o desenvolvimento de produtos, já o empreendedorismo dedica-se mais à questão da criação de pequenas empresas. Nesse contexto, avalie as afirmativas a seguir.

I. Inovação e sustentabilidade são processos antagônicos, já que a inovação contribui de forma importante para a degradação do meio ambiente devido à sua associação com o aumento do desenvolvimento econômico e do consumo.
II. A exploração de um problema social transformado em uma oportunidade de negócio visando à geração de lucro ao empreendedor é um dos principais objetivos do empreendedorismo social.
III. Nem todo resultado de um processo criativo está associado a uma inovação.

É correto o que se afirma em', 5, 'Segundo o material, II e III são corretas. A inovação pode reduzir impactos ambientais, não sendo necessariamente antagônica à sustentabilidade.

Fonte: Questão 23 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000511', '50000000-0000-0000-0023-000000000103', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000512', '50000000-0000-0000-0023-000000000103', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000513', '50000000-0000-0000-0023-000000000103', 'I e III, apenas', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000514', '50000000-0000-0000-0023-000000000103', 'II e III, apenas', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000515', '50000000-0000-0000-0023-000000000103', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000104', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. As redes de computadores estão por toda parte. A internet é uma delas, assim como as várias redes das quais ela é composta, que compartilham recursos por meio de Sistemas Distribuídos. Como o número de dispositivos tem crescido exponencialmente, em vez de paralelizar tarefas em várias máquinas, tornou-se cada vez mais importante empregar sistemas distribuídos, comunicando e coordenando dispositivos e, assim, contribuindo para o cotidiano de empresas, governos e demais instituições. COULOURIS, G. et al. Sistemas Distribuídos: conceitos e projeto, 5. ed. Porto Alegre: Bookman, 2013 (com adaptações).

Nesse contexto, assinale a opção que apresenta exemplos atuais de sistemas distribuídos.', 6, 'Pesquisa na web, jogos on-line, e-commerce e sistemas de agências bancárias são exemplos de componentes interligados que coordenam ações por mensagens.

Fonte: Questão 18 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000516', '50000000-0000-0000-0023-000000000104', 'Pesquisa na web, jogos on-line, e-commerce e o banco de dados das agências bancárias.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000517', '50000000-0000-0000-0023-000000000104', 'Jogos on-line, e-commerce, pesquisa no Windows e e-mails.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000518', '50000000-0000-0000-0023-000000000104', 'E-commerce, jogos em mídia física, pesquisa no Windows e redes sociais.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000519', '50000000-0000-0000-0023-000000000104', 'Pesquisa na web, jogos em mídia física, e-commerce e e-mails.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000520', '50000000-0000-0000-0023-000000000104', 'Pesquisa no Windows, pesquisa na web, jogos on-line e o banco de dados das agências bancárias.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000105', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. Conceitualmente, cada processo tem sua própria CPU (Central Processing Unit) virtual. É claro que, na realidade, a CPU troca a execução, a todo momento, de um processo para outro, mas, para entender esse sistema, é muito mais fácil pensar em um conjunto de processos sendo executado (pseudo) paralelamente do que tentar controlar o modo como a CPU faz esses chaveamentos. TANENBAUN, A. S. Sistemas operacionais modernos. 3. ed. São Paulo: Pearson, 2010 (com adaptações).

De acordo com o exposto, o conceito descrito denomina-se', 7, 'O texto descreve multiprogramação: a CPU alterna a execução entre processos, criando a impressão de execução paralela.

Fonte: Questão 19 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000521', '50000000-0000-0000-0023-000000000105', 'thread.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000522', '50000000-0000-0000-0023-000000000105', 'multiprocessador.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000523', '50000000-0000-0000-0023-000000000105', 'multiprogramação.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000524', '50000000-0000-0000-0023-000000000105', 'processo monothread.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000525', '50000000-0000-0000-0023-000000000105', 'máquina de estados finitos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000106', '40000000-0000-0000-0023-000000000010', 'Uma empresa da indústria farmacêutica está implantando um data warehouse que servirá de base para geração de suas informações gerenciais. Durante o processo de análise, descobre-se que dois sistemas transacionais adquiridos de empresas diferentes armazenam dados cadastrais de forma diversa: o primeiro utiliza "m" e "f " para representar os sexos masculino e feminino, respectivamente. Já o segundo sistema representa os mesmos sexos como "1" e "2", respectivamente. Além disso, outros sistemas transacionais da própria empresa alimentam-se de dados desses sistemas. Sabendo que os dados de ambos os sistemas transacionais alimentarão o data warehouse que está sendo implantado na referida empresa, avalie as afirmativas.

I. A empresa deve definir um padrão e utilizar uma solução de ETL (Extract, Transform and Load) para adequar os dados de entrada para o data warehouse ao padrão definido.
II. A empresa deve armazenar, na tabela de fatos do data warehouse, a sigla do sistema de origem para saber interpretar os dados.
III. A empresa deve solicitar aos fornecedores dos aplicativos que a representação de seus dados ocorra de forma padronizada. É correto o que se afirma em', 8, 'Somente I é correta: a etapa de ETL deve padronizar e tratar os dados antes de sua carga no data warehouse.

Fonte: Questão 10 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000526', '50000000-0000-0000-0023-000000000106', 'I, apenas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000527', '50000000-0000-0000-0023-000000000106', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000528', '50000000-0000-0000-0023-000000000106', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000529', '50000000-0000-0000-0023-000000000106', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000530', '50000000-0000-0000-0023-000000000106', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000107', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. Nas organizações, as redes de computadores e os equipamentos são soluções tecnológicas planejadas e construídas com base em padrões. Um dos padrões responsáveis pela comunicação e pelo endereçamento em redes é o TCP/IP (Transmission Control Protocol/Internet Protocol), que permite a comunicação entre diferentes computadores, sistemas operacionais e aplicativos que aceitam esse protocolo. SOUSA, L. B. Projetos e implementação de redes: fundamentos, soluções, arquitetura e planejamento. São Paulo: Erica, 2013 (com adaptações).

Com base no protocolo de comunicação de dados em rede TCP/IP, mencionado no texto acima, avalie as afirmativas.

I. Os programas que controlam a comunicação dos dados entre equipamentos e aplicativos em redes são chamados de protocolos de armazenamento de dados.
II. Dois sistemas operacionais com plataforma de hardware distintas comunicam-se entre si por meio de um protocolo comum, o TCP/IP.
III. O nome TCP/IP se refere a dois protocolos: o TCP, protocolo responsável pelo controle e qualidade da comunicação entre a origem e o destino, e o IP, protocolo responsável pelo endereçamento nas redes. É correto o que se afirma em', 9, 'II e III são corretas. TCP/IP viabiliza comunicação entre plataformas diferentes; TCP controla a comunicação e IP cuida do endereçamento.

Fonte: Questão 11 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000531', '50000000-0000-0000-0023-000000000107', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000532', '50000000-0000-0000-0023-000000000107', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000533', '50000000-0000-0000-0023-000000000107', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000534', '50000000-0000-0000-0023-000000000107', 'II e III, apenas.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000535', '50000000-0000-0000-0023-000000000107', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000108', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. A norma internacional ABNT NBR ISO/IEC 27001:2013 [substituta da norma 17799:2005, citada no texto original], define práticas para a análise e elaboração de um projeto para a gestão da segurança da informação. Os conceitos mais importantes consistem em confiabilidade, integridade, disponibilidade e autenticidade, entendidos também como práticas essenciais para criar sistemas que evitam perda de dados e deixam as informações mais seguras. A aplicação dessas práticas garante a drástica redução dos riscos de uma organização sofrer um ataque. LYRA, M. R. Segurança e auditoria em sistemas de informação. São Paulo: Ciência Moderna, 2009 (com adaptações). Com base no texto, avalie as afirmativas.

I. A confidencialidade é a capacidade de um sistema permitir que usuários autorizados acessem determinadas informações e impedir o acesso a elas aos demais usuários.
II. A autenticidade e a integridade garantem que a informação esteja correta, seja verdadeira e não esteja corrompida.
III. A disponibilidade garante que a informação esteja disponível para todos os usuários que precisarem dela, sempre que necessário. É correto o que se afirma em', 10, 'As três afirmativas são corretas no material: confidencialidade restringe o acesso, autenticidade e integridade asseguram procedência e conteúdo, e disponibilidade garante acesso quando necessário.

Fonte: Questão 12 (com adaptações) – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000536', '50000000-0000-0000-0023-000000000108', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000537', '50000000-0000-0000-0023-000000000108', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000538', '50000000-0000-0000-0023-000000000108', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000539', '50000000-0000-0000-0023-000000000108', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000540', '50000000-0000-0000-0023-000000000108', 'I, II e III.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000109', '40000000-0000-0000-0023-000000000010', 'Sabendo-se que, na área de segurança da informação, uma empresa pode apresentar inúmeras fragilidades, avalie as afirmativas.

I. A instabilidade dos sistemas corporativos compromete a disponibilidade das informações.
II. Quando as informações presentes nas bases de dados corporativas possuem referência de sua fonte e/ou critério que permite sua validação, ocorre comprometimento em sua autenticidade.
III. Se a entrada de informações depende do atendimento de critérios de validação com base nos requisitos dos sistemas e nas regras de negócio, a integridade das informações é prejudicada.
IV. Compromete-se a confidencialidade da informação quando não há controle do seu uso pelos usuários, possibilitando a impressão e/ou cópia de informações do ambiente corporativo sem a identificação do usuário responsável ou da destinação de tal ação. É correto o que se afirma apenas em', 11, 'Somente I e IV são corretas. Validação de origem e de dados favorece autenticidade e integridade, enquanto instabilidade e cópias sem controle prejudicam disponibilidade e confidencialidade.

Fonte: Questão 16 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000541', '50000000-0000-0000-0023-000000000109', 'I e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000542', '50000000-0000-0000-0023-000000000109', 'I e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000543', '50000000-0000-0000-0023-000000000109', 'II e III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000544', '50000000-0000-0000-0023-000000000109', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000545', '50000000-0000-0000-0023-000000000109', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000110', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir. Recentemente, variantes de ransomware provocaram uma onda de sequestros digitais, que afetou hospitais, operadoras de telecomunicações e usuários residenciais. Os ransomwares são utilizados com o objetivo de entrar nos sistemas corporativos por meio da rede e criptografar todos os dados da empresa, de modo que possam exigir um resgate financeiro para liberá-los. Disponível em <http://www.junipernetworks.com.br>. Acesso em 10 jul. 2017 (com adaptações).

Considerando as informações do texto, avalie as afirmativas a seguir, em relação às medidas de prevenção que devem compor a política de segurança corporativa contra esse tipo de malware.

I. Deve-se manter o treinamento constante dos usuários em relação ao uso de e-mail e sítios seguros, suspeitos ou falsos.
II. Deve-se garantir a existência de uma boa política de combate e recuperação contra desastres em relação às cópias de segurança.
III. Deve-se prevenir a contaminação por meio de ferramentas capazes de detectar ataques de força bruta, característicos desses worms, e cujo objetivo é contaminar os computadores da rede. É correto o que se afirma em', 12, 'I e II são corretas: treinamento e cópias de segurança reduzem riscos e danos. Força bruta não caracteriza a ação descrita do ransomware.

Fonte: Questão 23 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000546', '50000000-0000-0000-0023-000000000110', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000547', '50000000-0000-0000-0023-000000000110', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000548', '50000000-0000-0000-0023-000000000110', 'I e II, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000549', '50000000-0000-0000-0023-000000000110', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000550', '50000000-0000-0000-0023-000000000110', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000111', '40000000-0000-0000-0023-000000000010', 'Leia o texto a seguir.

Certamente, uma empresa com um volume de 10.000 notas fiscais por mês (e com vários itens por nota fiscal) não usará cópias dessas notas como meio de entrada de dados sobre receitas nos subsistemas de contas a receber e de contabilidade. Isso equivaleria a classificar e efetuar 10.000 ou mais lançamentos, respectivamente, para cada cliente, de acordo com o seu código contábil. Por outro lado, de alguma forma, o sistema de contas a receber deve "informar" ao sistema de contabilidade os recebimentos de clientes. Da mesma forma, pode ser inviável o registro contábil de um por um dos comprovantes de recebimento.
BIO, S. R. Sistema de informação: um enfoque gerencial. 2. ed. São Paulo: Atlas, 2008 (com adaptações).

A situação descrita no texto é um típico caso de problema a ser resolvido com', 13, 'Um ERP integra dados e rotinas entre áreas da organização, evitando a redigitação de informações das notas fiscais.

Fonte: Questão 26 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000551', '50000000-0000-0000-0023-000000000111', 'data warehouse, um depósito de dados orientado por assunto, integrado, não volátil, variável com o tempo, para apoiar as decisões gerenciais.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000552', '50000000-0000-0000-0023-000000000111', 'SOA (Service Oriented Architecture), uma arquitetura proposta para interoperabilidade de sistemas por meio de um conjunto de interfaces de serviços.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000553', '50000000-0000-0000-0023-000000000111', 'ERP (Enterprise Resource Planning), um software que integra todos os dados e processos de uma organização em um único sistema.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000554', '50000000-0000-0000-0023-000000000111', 'GED (Gestão Eletrônica de Documentos), um conjunto de tecnologias que permite a uma empresa gerenciar seus documentos em forma digital.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000555', '50000000-0000-0000-0023-000000000111', 'gestão do conhecimento, uma área de atuação transversal relacionada, sobretudo, à gestão estratégica, teoria das organizações, sistema de informação, gestão da tecnologia, e às áreas mais tradicionais.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000011', '10000000-0000-0000-0000-000000000004', 'Banco de questões — Parte 2');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000112', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. O modo clássico de encarar um sistema operacional é como um gerenciador de recursos. Desse ponto de vista, o sistema operacional é responsável pelo hardware do sistema. Nesse papel, ele recebe solicitações de acesso a recursos por parte das aplicações e concede ou nega tais acessos. Ao conceder solicitações de alocação, ele deve dispor com cuidado os recursos, de modo que os programas não interfiram uns nos outros. Por exemplo, é uma péssima ideia permitir que os programas tenham acesso sem restrição à memória uns dos outros. Se um programa com defeito (ou malicioso) escreve no espaço de memória do outro programa, o segundo programa travará, na melhor das hipóteses, ou produzirá resultados incorretos, na pior das hipóteses. Ou ainda, se o programa ofensivo modificar a memória do sistema operacional, poderá afetar o comportamento de todo o sistema. STUART. B. L. Princípios de sistemas operacionais: projetos e aplicações. São Paulo: Cengage Learning, 2011 (com adaptações). Considerando que o texto alerta para a possibilidade de um programa interferir no outro, a atividade realizada por um sistema operacional que garante essa proteção é', 1, 'O gerenciamento de memória impede que um programa interfira no espaço de memória de outro.

Fonte: Questão 28 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000556', '50000000-0000-0000-0023-000000000112', 'o programa antivírus.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000557', '50000000-0000-0000-0023-000000000112', 'o gerenciamento de memória.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000558', '50000000-0000-0000-0023-000000000112', 'o gerenciamento de arquivos.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000559', '50000000-0000-0000-0023-000000000112', 'o gerenciamento de processos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000560', '50000000-0000-0000-0023-000000000112', 'o gerenciamento de entrada e saída.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000113', '40000000-0000-0000-0023-000000000011', 'Suponha que sua faculdade tendo, em sua rede de computadores, máquinas que compartilham arquivos e serviços, contratou você para uma consultoria de TI. Atualmente, na sala dos professores, existem 3 máquinas ligadas à rede, com as configurações conforme a imagem a seguir. Porém, a estação de trabalho “PROFESSORES01” não consegue enviar documentos para impressão em uma impressora, corretamente instalada e compartilhada na estação de trabalho “PROFESSORES03”.

PROFESSORES01: ENDEREÇO IP: 175.16.10.200; MÁSCARA DE SUB-REDE: 255.255.255.0; GATEWAY: 175.16.1.1.
PROFESSORES02: ENDEREÇO IP: 175.16.20.200; MÁSCARA DE SUB-REDE: 255.255.0.0; GATEWAY: 175.16.1.1.
PROFESSORES03: ENDEREÇO IP: 175.16.30.200; MÁSCARA DE SUB-REDE: 255.255.0.0; GATEWAY: 175.16.1.1.

Nesse caso, que alteração deve ser realizada para que o problema seja resolvido?', 2, 'A máscara 255.255.0.0 faz PROFESSORES01 reconhecer as demais estações como integrantes da mesma sub-rede.

Fonte: Questão 30 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000561', '50000000-0000-0000-0023-000000000113', 'Alterar o gateway da estação PROFESSORES03 para 175.16.10.200.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000562', '50000000-0000-0000-0023-000000000113', 'Alterar o endereço de IP da estação PROFESSORES01 para 175.16.30.200.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000563', '50000000-0000-0000-0023-000000000113', 'Alterar a máscara de sub-rede da estação PROFESSORES01 para 255.255.0.0.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000564', '50000000-0000-0000-0023-000000000113', 'Alterar a máscara de sub-rede da estação PROFESSORES03 para 255.255.255.0.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000565', '50000000-0000-0000-0023-000000000113', 'Alterar o gateway da estação PROFESSORES01 para o endereço de IP 175.16.30.200.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000114', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. A estrutura das organizações tradicionais apoia-se sobre vários pressupostos superados e que deram base ao surgimento de empresas voltadas para dentro, para suas próprias atividades, em estruturas hierárquicas pesadas e rígidas. Por outro lado, empresas mais inovadoras estão se organizando por processos, no esforço para aperfeiçoar seu desempenho empresarial, para terem maior eficiência, melhor adaptação à mudança e melhor integração de seus esforços. GONÇALVES, J. E. L. Processo, que processo? Revista de Administração de empresas, v 40, n. 4, p. 8-19, 2000 (com adaptações).

Considerando o contexto apresentado, avalie as asserções e a relação proposta entre elas.

I. Uma gestão organizacional que valoriza mais o fluxo dos processos do que as estruturas departamentais tende a alcançar melhor desempenho e competitividade e, nesse contexto, os sistemas de informação representam recursos importantes para gerenciar e integrar processos e promover a melhoria do desempenho organizacional.
PORQUE 
II. O desempenho das organizações está diretamente relacionado à eficiência e à eficácia de seus processos de negócio, sendo por meio deles que as organizações transformam suas estratégias em ações efetivas que implementam seus produtos e/ou serviços. A respeito dessas asserções, assinale a opção correta.', 3, 'Ambas as asserções são verdadeiras, e a eficiência dos processos explica a melhoria de desempenho pela gestão por processos.

Fonte: Questão 09 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000566', '50000000-0000-0000-0023-000000000114', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000567', '50000000-0000-0000-0023-000000000114', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000568', '50000000-0000-0000-0023-000000000114', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000569', '50000000-0000-0000-0023-000000000114', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000570', '50000000-0000-0000-0023-000000000114', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000115', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. Pode-se definir liderança como a capacidade de influenciar um grupo para alcançar metas. A origem dessa influência pode ser formal, como a que é conferida por um alto cargo na organização. Como essas posições remetem a um certo grau de autoridade, uma pessoa pode assumir um papel de liderança apenas em função do cargo que ocupa. Nem todos os líderes são administradores e nem todos os executivos são líderes. O fato de a organização conferir a seus executivos alguns direitos formais não lhes assegura a capacidade de liderança eficaz. A liderança não sancionada – aquela capaz de influenciar os outros, que emerge fora da estrutura formal da organização – geralmente é tão importante quanto a influência formal, ou até mais. Em outras palavras, o líder pode surgir naturalmente dentro de um grupo ou por indicação formal. Nesse sentido, uma das habilidades interpessoais cujo valor é alto para as organizações é a liderança. ROBBINS, S. P. Comportamento organizacional. 11. ed. São Paulo: Prentice Hall, 2009 (com adaptações).

Considerando essas informações, assinale a opção em que se caracteriza corretamente a liderança na área de projetos.', 4, 'Habilidades interpessoais, liderança e trabalho em equipe são essenciais para o sucesso dos projetos.

Fonte: Questão 17 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000571', '50000000-0000-0000-0023-000000000115', 'Gestores de projetos devem prezar pelo desenvolvimento das habilidades interpessoais dos membros de seu grupo, como a liderança e o trabalho em equipe, essenciais para o sucesso dos projetos e o alcance dos objetivos estratégicos.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000572', '50000000-0000-0000-0023-000000000115', 'Líderes com perfis mais autocráticos têm maior chance de sucesso no gerenciamento de projetos, visto que essa é uma atividade fundamental para que os objetivos estratégicos das organizações sejam alcançados.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000573', '50000000-0000-0000-0023-000000000115', 'Líderes devem matar o status quo, pois sua posição é resultado de uma escolha da administração que eles devem representar, cabendo-lhes fazer com que os objetivos estratégicos sejam alcançados e os projetos sejam entregues no prazo, dentro do escopo planejado, respeitando as estimativas orçamentárias.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000574', '50000000-0000-0000-0023-000000000115', 'Líderes de projetos devem ter como características pessoais determinação, confiança e vontade, sendo-lhes dispensáveis as habilidades técnicas, pois elas podem ser desempenhadas pelos membros da equipe.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000575', '50000000-0000-0000-0023-000000000115', 'Profissionais do tipo introspectivo são inadequados para funções de liderança, pois as teorias modernas de gerenciamento de projetos consideram a comunicação como um dos principais papéis do líder.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000116', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. Teoricamente, o Termo de Abertura de Projetos (TAP) é atribuição do patrocinador. Nele, o gerente de projetos deveria ser nomeado. Entretanto, a realidade aponta para um cenário bem diferente: os gerentes de projeto são comumente chamados para participar da elaboração do termo, mesmo em suas versões iniciais. Nesse momento, em boa parte das metodologias implantadas, é preciso elaborar um documento que sintetiza a visão do projeto, contendo, total ou parcialmente, as seguintes seções: justificativa; objetivos; requisitos (visão); riscos (visão inicial); cronograma de marcos; orçamento resumido; designação do gerente de projetos e do patrocinador; premissas e restrições. Disponível em <http://www.p4pro.com.br>. Acesso em 17 jul. 2017 (com adaptações). Um patrocinador deseja apresentar um projeto de melhoria de processos de um datacenter voltado para a recuperação de desastres. Nessa fase, o TAP está sendo finalizado. As reuniões para aprovação do orçamento, que só será apreciado no fim do planejamento, ocorrerão nos dois meses seguintes e, geralmente, duram dois dias consecutivos, dado o grande número de projetos a serem apreciados. A diretoria já definiu que não será aprovado um orçamento acima de R$ 5 milhões para nenhum projeto isolado. A equipe de projetos espera receber todas as especificações até o fim do mês em curso para entregar o planejamento no prazo combinado. Com base nessa situação e considerando a necessidade de ajustar o TAP, avalie as afirmativas.

I. O valor de R$5 milhões representa uma restrição para o projeto. 
II. A aprovação do orçamento é um marco importante para esse projeto.

III. A aprovação do orçamento deverá ser declarada no cronograma de marcos, informando-se um marco com duração de dois dias. É correto o que se afirma em', 5, 'O limite orçamentário é uma restrição e sua aprovação é um marco; marcos não têm duração.

Fonte: Questão 13 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000576', '50000000-0000-0000-0023-000000000116', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000577', '50000000-0000-0000-0023-000000000116', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000578', '50000000-0000-0000-0023-000000000116', 'I e II, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000579', '50000000-0000-0000-0023-000000000116', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000580', '50000000-0000-0000-0023-000000000116', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000117', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. Por meio do processo de alinhamento estratégico da Tecnologia de Informação (TI) procura-se também determinar o alinhamento no que diz respeito a arquitetura, infraestrutura, aplicações, processos e organização relativos às necessidades presentes e futuras do negócio. Entre as necessidades de aplicações para atender à continuidade e às estratégias de negócio, destacam-se aplicações de Business Intelligence (BI) destinadas à análise do ambiente de negócios da empresa. FERNANDES, A. A.; ABREU, 
V. F. de. Implantando a governança de TI – da estratégia à gestão dos processos e serviços.

4. ed. São Paulo: Brasport, 2014 (com adaptações).
A partir desse texto, é correto afirmar que', 6, 'Aplicações de BI integram dados e apoiam decisões gerenciais e estratégicas.

Fonte: Questão 24 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000581', '50000000-0000-0000-0023-000000000117', 'o desenho da arquitetura de TI contempla amplamente as necessidades presentes e futuras do negócio da empresa.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000582', '50000000-0000-0000-0023-000000000117', 'a estratégia de TI deve servir de base para o desenvolvimento da estratégia da empresa, de modo a delinear a estratégia corporativa.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000583', '50000000-0000-0000-0023-000000000117', 'as aplicações de BI constituem um item importante no portfólio de aplicações de TI para apoiar a estratégia da empresa.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000584', '50000000-0000-0000-0023-000000000117', 'a continuidade e a expansão do negócio da empresa dependem exclusivamente do potencial de alinhamento de TI à estratégia da empresa.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000585', '50000000-0000-0000-0023-000000000117', 'a arquitetura e a infraestrutura de TI necessárias ao atendimento da estratégia da empresa são estabelecidas a partir dos processos de TI em operação.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000118', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. Ao terceirizarem o ambiente de Tecnologia da Informação (TI), as empresas ficam livres da complexidade operacional para se concentrarem naquilo que sabem, ou seja, nas ações voltadas à consecução de sua atividade fim. Desse modo, a terceirização desse ambiente permite que a equipe de TI da instituição possa se dedicar à melhoria e à inovação das ações típicas da instituição, tornando-se parte importante do negócio, uma vez que deixam de ter como principal atribuição a manutenção da infraestrutura de TI. Disponível em <http://www.exame.abril.com.br/tecnologia>. Acesso em 24 jul. 2017 (com adaptações). A partir do conceito de terceirização (outsourcing) aplicável à área de TI, avalie as asserções e a relação proposta entre elas.

I. A computação em nuvem é uma ferramenta importante para o outsourcing de Tecnologia de Informação.
PORQUE 
II. O outsourcing de cloud coloca computadores de ponta à disposição das empresas, o que favorece a agilidade operacional e garante que a área de TI promova inovações estratégicas e transformadoras. A respeito dessas asserções, assinale a opção correta.', 7, 'O material considera ambas verdadeiras e II uma justificativa para a importância da nuvem no outsourcing.

Fonte: Questão 28 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000586', '50000000-0000-0000-0023-000000000118', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000587', '50000000-0000-0000-0023-000000000118', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000588', '50000000-0000-0000-0023-000000000118', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000589', '50000000-0000-0000-0023-000000000118', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000590', '50000000-0000-0000-0023-000000000118', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000119', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. A unidade de TI de determinada empresa é vista como ruim, pois não produz níveis de serviços adequados. Há alguns meses, após a fusão dessa empresa com uma outra do mesmo ramo, foi nomeado um novo executivo, que se sente preocupado com o desempenho da unidade de TI e pretende melhorá-lo. Uma questão contínua é que novos produtos da empresa são introduzidos sem que a equipe de TI seja avisada, o que força situações que exigem construção de infraestrutura e elaboração dos sistemas de suporte necessários. Pelo fato de os produtos da empresa acumularem muitos dados e haver muitos clientes, um novo produto pode implicar em um aumento repentino da demanda por serviços de infraestrutura de TI. É caro e difícil satisfazer essa demanda para esse fim específico, e os resultados alcançados têm gerado insatisfação contínua em relação à unidade de TI. HUNTER, R.; WESTERMAN, G. O verdadeiro valor de TI. São Paulo: M. Books, 2011 (com adaptações). Com base nessa situação, avalie as asserções e a relação proposta entre elas.

I. A criação de um comitê composto exclusivamente pelo pessoal da área de TI, com autonomia para tomar as decisões que afetam as demandas por serviços e infraestrutura de TI, seria uma opção acertada.
PORQUE 
II. A empresa possui um arranjo decisório inadequado para suas expectativas; a pouca credibilidade da área de TI e a falta de envolvimento dessa área nas decisões comprometem o alinhamento estratégico entre a TI e o negócio, problema relacionado à governança de TI. A respeito dessas asserções, assinale a opção correta.', 8, 'A primeira asserção é falsa: a governança requer participação das áreas de negócio, não somente de TI. A segunda é verdadeira.

Fonte: Questão 34 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000591', '50000000-0000-0000-0023-000000000119', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000592', '50000000-0000-0000-0023-000000000119', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000593', '50000000-0000-0000-0023-000000000119', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000594', '50000000-0000-0000-0023-000000000119', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000595', '50000000-0000-0000-0023-000000000119', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000120', '40000000-0000-0000-0023-000000000011', 'Uma empresa de médio porte sofreu um ataque hacker e alguns de seus sistemas foram comprometidos. Depois de alguns dias, a equipe de tecnologia de informação (TI) dessa empresa conseguiu restabelecer os sistemas, tendo a gestora de TI apresentado um plano para a diretoria com o intuito de criar um setor especializado em segurança da informação para evitar novos ataques. Após a análise dos riscos e benefícios do plano, a diretoria aprovou a implantação do referido setor de segurança da informação. A partir do cenário descrito, avalie as asserções e a relação proposta entre elas.

I. A implantação de um setor de segurança da informação está associada ao desenvolvimento de uma política de segurança de informação que é um conjunto de normas, métodos e procedimentos utilizados para a manutenção da segurança da informação, devendo ser formalizada e divulgada a todos os usuários.
PORQUE 
II. A implantação de um sistema de gestão da segurança da informação (SGSI) preserva a confidencialidade, a integridade e a disponibilidade da informação, por meio de um processo de gestão de riscos, e fornece, para as partes interessadas, a confiança de que os riscos são adequadamente gerenciados, sendo importante que o SGSI esteja integrado aos processos da organização e à sua estrutura global. A respeito dessas asserções, assinale a opção correta.', 9, 'As duas asserções são verdadeiras, mas a descrição do SGSI não justifica a proposição sobre a política de segurança.

Fonte: Questão 30 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000596', '50000000-0000-0000-0023-000000000120', 'As asserções I e II são proposições verdadeiras, e a II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000597', '50000000-0000-0000-0023-000000000120', 'As asserções I e II são proposições verdadeiras, e a II não justifica a I.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000598', '50000000-0000-0000-0023-000000000120', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000599', '50000000-0000-0000-0023-000000000120', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000600', '50000000-0000-0000-0023-000000000120', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000121', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. O protocolo FTP trabalha na camada de aplicação do modelo OSI e possibilita que um usuário em um computador transfira, renomeie ou remova arquivos remotos. A implementação do protocolo FTP ocorre por meio de um programa, conhecido como servidor de FTP, sendo o programa ProFTPD um exemplo de sua utilização. SOARES, L. F. G.; LEMOS, G.; COLCHER, S. Redes de computadores: das LANS, MANS e WANS às redes ATM. Rio de Janeiro: Campus, 1995 (com adaptações).

A figura abaixo apresenta a análise de tráfego, por meio de um sniffer, de uma comunicação FTP entre a origem 192.168.56.1 e o destino 192.168.56.10, portanto, dentro de uma LAN.

Em relação ao protocolo FTP e a sua implementação, avalie as afirmativas.

I. Não há a necessidade de estabelecimento do handshake de três vias por se tratar de uma conexão TCP. 
II. Trata-se de um protocolo inseguro, pois não oferece criptografia, sendo recomendado a utilização de um protocolo mais seguro, como SFTP (Secure File Transfer Protocol).

III. A operação do FTP baseia-se no estabelecimento de duas conexões entre o cliente e o servidor, em que a primeira é a conexão de controle, usada para transferência de comandos, e a outra é uma conexão de transferência de dados. 
IV. O protocolo FTP permite somente um modo de transferência, o modo binário. É correto apenas o que se afirma em', 10, 'FTP padrão não criptografa o tráfego e utiliza conexões distintas para controle e dados; II e III estão corretas.

Fonte: Questão 11 – Enade 2014.', '/assets/question-t17-q01.png', 'Captura de 18 pacotes entre 192.168.56.1 e 192.168.56.10. Pacotes 1 a 3: SYN, SYN/ACK e ACK (handshake de três vias do TCP). Depois, FTP: resposta 220 ProFTPD 1.3.2c Server (Debian); Request USER estudante; 331 Password required; Request PASS estudante, com a senha visível em texto claro; 230 User estudante logged in; PORT 192,168,56,1,231,227; 200 PORT command successful; NLST; 150 Opening ASCII mode data connection; 226 Transfer complete.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000601', '50000000-0000-0000-0023-000000000121', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000602', '50000000-0000-0000-0023-000000000121', 'III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000603', '50000000-0000-0000-0023-000000000121', 'I e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000604', '50000000-0000-0000-0023-000000000121', 'II e III.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000605', '50000000-0000-0000-0023-000000000121', 'II e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000122', '40000000-0000-0000-0023-000000000011', 'Leia o texto a seguir. A solução de gerência padronizada mais usada no mundo chama-se Internet-Standard Network Management Framework. Essa solução é mais conhecida como Gerência SNMP (Simple Network Management Protocol). Esse modelo descreve não apenas o protocolo de gerenciamento, mas também um conjunto de regras que são usadas para definir as informações que podem ser utilizadas. Rose, T. M. The Simple Book: An Introduction to Network Management. 2. ed. Prentice-Hall, 1996 (com adaptações). Em relação aos protocolos de gerenciamento de rede, avalie as afirmativas.

I. O SNMP atua na camada 7 do modelo OSI. 
II. Apenas o SNMPv1 usa a noção de comunidades para estabelecer um grau de confiança entre os agentes e os gerentes, o SNMPv2 e o SNMPv3 utilizam um subsistema de segurança que fornece serviços de autenticação e privacidade baseados no usuário.

III. O SNMPv2 fornece gerenciamento de rede centralizado e distribuído incluindo aprimoramentos na sua estrutura e gerenciamento. 
IV. O SNMPv3 foi criado para solucionar as questões de segurança das versões anteriores, fornecendo acesso seguro às informações de gerenciamento por meio de autenticação e criptografia de pacotes. É correto apenas o que se afirma em', 11, 'SNMP atua na camada de aplicação; as afirmativas I, III e IV são consideradas corretas pelo material.

Fonte: Questão 19 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000606', '50000000-0000-0000-0023-000000000122', 'I e IV.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000607', '50000000-0000-0000-0023-000000000122', 'II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000608', '50000000-0000-0000-0023-000000000122', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000609', '50000000-0000-0000-0023-000000000122', 'I, II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000610', '50000000-0000-0000-0023-000000000122', 'I, III e IV.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000123', '40000000-0000-0000-0023-000000000011', 'O gerenciamento de redes inclui o fornecimento, integração e coordenação de hardware, software e elementos humanos para monitorar, testar, configurar, consultar, analisar e controlar a rede. Além disso, disponibiliza recursos para atender aos requisitos de desempenho, qualidade de serviço e operação em tempo real, dentro de um custo aceitável pela empresa. A figura a seguir ilustra um ambiente de Gerenciamento de Redes.

 

KUROSE, J. F.; ROSS, K. W. Redes de computadores e a internet: uma abordagem top-down. 5. ed. São Paulo: Addison Wesley, 2010 (com adaptações).

Considerando a utilização do protocolo SNMP (Simple Network Management Protocol) no gerenciamento de redes, avalie as asserções e a relação proposta entre elas.

I. O SNMP é o protocolo mais usado para transmitir informações e comandos entre a entidade gerenciadora e os agentes que os executam em nome da entidade, dentro de um dispositivo de rede gerenciado.
PORQUE 
II. Os agentes coletam informações por meio de objetos gerenciados que, juntos, formam um banco virtual de informações, conhecido como MIB (Management Information Base). Acerca dessas asserções, assinale a opção correta.', 12, 'As duas asserções são verdadeiras, mas a existência da MIB não justifica a proposição sobre a comunicação SNMP.

Fonte: Questão 22 – Enade 2014.', '/assets/question-t17-q03.png', 'Uma entidade gerenciadora, com seus dados, troca mensagens pelo protocolo de gerenciamento de rede com quatro agentes, cada um com seus dados, instalados em dispositivos gerenciados (computadores e roteadores) ligados à mesma rede.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000611', '50000000-0000-0000-0023-000000000123', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000612', '50000000-0000-0000-0023-000000000123', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000613', '50000000-0000-0000-0023-000000000123', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000614', '50000000-0000-0000-0023-000000000123', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000615', '50000000-0000-0000-0023-000000000123', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000124', '40000000-0000-0000-0023-000000000011', 'Em um cenário de administração de Servidores de Redes, um administrador realiza a publicação de um site no servidor web com a funcionalidade de vhost (virtual host) no arquivo de configuração do sistema operacional. Em seguida, ele cria o diretório e armazena nesse local todo o conteúdo necessário para o correto funcionamento do site. Após essas ações, no entanto, o administrador percebe que o site não está funcionando, mesmo após o reinício do daemon do serviço do servidor web. Considerando que o servidor de DNS (Domain Name System) está configurado corretamente, o procedimento pendente a ser realizado pelo administrador para o correto funcionamento do site é', 13, 'O servidor precisa ter permissão para acessar os arquivos usados pelo vhost.

Fonte: Questão 21 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000616', '50000000-0000-0000-0023-000000000124', 'habilitar a funcionalidade de DNS do vhost do site.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000617', '50000000-0000-0000-0023-000000000124', 'iniciar o daemon do serviço web em modo seguro.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000618', '50000000-0000-0000-0023-000000000124', 'verificar as permissões dos arquivos declarados no vhost.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000619', '50000000-0000-0000-0023-000000000124', 'habilitar a porta 80 para atender o vhost no arquivo de configuração.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000620', '50000000-0000-0000-0023-000000000124', 'adicionar a entrada NS no servidor de DNS apontando para o endereço do vhost do site.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000012', '10000000-0000-0000-0000-000000000004', 'Banco de questões — Parte 3');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000125', '40000000-0000-0000-0023-000000000012', 'Virtualização não é uma tecnologia nova e está presente desde o tempo dos primeiros sistemas de grande porte. Recentemente, o termo tornou-se onipresente em infraestrutura de TI, representando qualquer tipo de método de ofuscação, em que um processo de TI é removido do seu ambiente operacional físico, tornando-se virtual. Por isso, a virtualização pode ser aplicada a quase todas as partes de uma infraestrutura de TI. Sobre as diversas formas de virtualização de infraestrutura de TI é correto afirmar que', 1, 'A virtualização de armazenamento abstrai a localização física dos dispositivos para o sistema operacional.

Fonte: Questão 27 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000621', '50000000-0000-0000-0023-000000000125', 'a virtualização de switches implica em um controle direto das interfaces de rede de um equipamento hospedeiro por suas máquinas virtuais.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000622', '50000000-0000-0000-0023-000000000125', 'as Redes Locais Virtuais (VLANs) não podem ser consideradas exemplos de virtualização de rede, pois não permitem independência no acesso à rede.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000623', '50000000-0000-0000-0023-000000000125', 'o uso de servidores de terminais, um exemplo de virtualização de desktops, torna complexa a entrega de novas estações de trabalho e sua respectiva administração.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000624', '50000000-0000-0000-0023-000000000125', 'a virtualização de armazenamento trata da técnica na qual os discos de dados são abstraídos do sistema operacional que os utiliza, não importando onde estejam fisicamente instalados.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000625', '50000000-0000-0000-0023-000000000125', 'os valores maiores de manutenção e um tempo maior de indisponibilidade são custos associados à virtualização de servidores, e são mais elevados quando comparados ao modelo de servidores físicos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000126', '40000000-0000-0000-0023-000000000012', 'No mercado atual, é crescente a necessidade de preocupação com o uso racional de recursos naturais, descarte de lixo eletrônico, eficiência energética e outras temáticas ligadas ao conceito de sustentabilidade. As empresas de construção civil passaram a construir edifícios inteligentes que possuem melhor planejamento do consumo energético destinado a iluminação, elevadores, entre outros. No que se refere ao projeto de redes de dados nesses edifícios, não é diferente. Com o crescimento do conceito de TI Verde, torna-se essencial o uso de tecnologias que atendam essa nova necessidade. Uma delas envolve a consolidação de servidores (blades) de forma a reduzir o espaço físico nos racks de data centers, consequentemente reduzindo o consumo elétrico e o nível de calor produzido, o que implica diretamente na redução de consumo energético de aparelhos de ar condicionado e uma série de outros benefícios correlatos, além de possibilitar o gerenciamento centralizado, maior flexibilização de distribuição de recursos (CPU, memória e disco) e provisionamento de serviços. Nesse sentido, o que fundamentalmente tem permitido essa consolidação de servidores e a redução do consumo energético é', 2, 'A virtualização permite consolidar servidores virtuais em menos máquinas físicas, reduzindo o consumo energético.

Fonte: Questão 18 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000626', '50000000-0000-0000-0023-000000000126', 'a TI Verde.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000627', '50000000-0000-0000-0023-000000000126', 'a Virtualização.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000628', '50000000-0000-0000-0023-000000000126', 'a Governança de TI.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000629', '50000000-0000-0000-0023-000000000126', 'a Sustentabilidade Digital.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000630', '50000000-0000-0000-0023-000000000126', 'a BYOD ou Consumerização.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000127', '40000000-0000-0000-0023-000000000012', 'As empresas que utilizam as tecnologias da informação estão cada vez mais compromissadas com as questões de sustentabilidade e meio ambiente. As tecnologias convergentes visam, entre as diversas vantagens, a proporcionar economia nos custos, possibilitando às empresas praticarem um preço final competitivo, preservando o meio ambiente e mantendo o negócio sustentável. Nesse contexto, avalie as asserções a seguir e a relação proposta entre elas.

 

I. A tecnologia de VoIP é utilizada para substituir redes telefônicas convencionais portando o tráfego de voz para as redes de dados e proporcionando economia nos custos de telefonia da empresa.
PORQUE 
II. Sustentabilidade é a habilidade em manter alguma condição, ou seja, possibilitar que um processo exista e permaneça. A respeito dessas asserções, assinale a opção correta.', 3, 'As duas asserções são verdadeiras, porém a definição de sustentabilidade não explica a economia obtida com VoIP.

Fonte: Questão 24 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000631', '50000000-0000-0000-0023-000000000127', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000632', '50000000-0000-0000-0023-000000000127', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000633', '50000000-0000-0000-0023-000000000127', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000634', '50000000-0000-0000-0023-000000000127', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000635', '50000000-0000-0000-0023-000000000127', 'As asserções I e II são falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000128', '40000000-0000-0000-0023-000000000012', 'Em uma rede de computadores baseada na arquitetura TCP/IP, a camada de transporte fornece o serviço de comunicação fim a fim entre os processos de aplicações executadas em cada um dos hospedeiros. Do ponto de vista das aplicações, a comunicação lógica fim a fim significa que tudo se passa como se os hospedeiros que rodam os pares de processos estivessem conectados diretamente. A figura a seguir mostra o recorte de uma rede com três hospedeiros e quatro processos. Observe a existência de uma comunicação lógica entre os processos P1 e P3 e entre os processos P2 e P4.

KUROSE, J. F.; ROSS, K. W. Redes de computadores e a internet: uma abordagem top-down. 5. ed. São Paulo: Addison Wesley, 2010 (com adaptações). Com base na figura apresentada, assinale a opção correta.', 4, 'Multiplexação e demultiplexação separam os dados dos diferentes processos e os entregam à aplicação correspondente.

Fonte: Questão 11 – Enade 2017.', '/assets/question-t18-q01.png', 'Três hospedeiros com as camadas aplicação, transporte, rede, enlace de dados e física. O hospedeiro da esquerda executa P3, o do meio P1 e P2, e o da direita P4; cada processo usa um socket na camada de transporte. Linhas lógicas ligam P3 a P1 e P2 a P4 através da rede.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000636', '50000000-0000-0000-0023-000000000128', 'O processo P3 se conecta a P1 por meio de um número de porta UDP, que é um identificador exclusivo entre 0 e 1023.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000637', '50000000-0000-0000-0023-000000000128', 'No hospedeiro do meio, o serviço de multiplexação/demultiplexação fornecido pela camada de transporte garante a entrega dos dados ao processo de aplicação apropriado.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000638', '50000000-0000-0000-0023-000000000128', 'O endereço IP de destino contido no cabeçalho do protocolo TCP identifica o hospedeiro para o qual o segmento está sendo enviado e garante a comunicação fim a fim.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000639', '50000000-0000-0000-0023-000000000128', 'O protocolo de camada de transporte usado na comunicação entre os pares de processos é o TCP, que utiliza uma apresentação de três vias para estabelecer a comunicação fim a fim.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000640', '50000000-0000-0000-0023-000000000128', 'No protocolo de camada de transporte utilizado na comunicação entre os processos P2 e P4, cada segmento de dados enviado entre esses dois processos obterá uma confirmação de recebimento.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000129', '40000000-0000-0000-0023-000000000012', 'O protocolo IPv6 foi desenvolvido para substituir o IPv4, tendo sua implementação ocasionado várias mudanças importantes, como a capacidade de endereçamento expandida, o cabeçalho aprimorado de 40 bytes e a rotulação de fluxo e prioridade. Considerando essas informações, avalie as afirmativas a seguir, relativas à descrição dos campos de cabeçalho IPv6.

I. Em "endereço de origem" e "endereço de destino", cada campo possui 64 bits, tendo sido expandidos os 32 bits usados no IPv4. 
II. Em se tratando do cabeçalho IPv6, insere-se o valor 32 no campo "versão" de 4 bits que é usado para identificar a versão do protocolo IP.

III. O campo "próximo cabeçalho" identifica o protocolo ao qual os dados presentes no datagrama serão entregues, por exemplo, TCP ou UDP. 
IV. No IPv6, o campo "classe de tráfego" de 8 bits é semelhante ao campo "tipo de serviço" do IPv4, ambos utilizados para diferenciar os tipos de pacotes IP.

V. O valor do campo "limite de saltos" é decrementado em um para cada roteador que repassa o pacote; caso a contagem do limite de salto chegue a zero, o pacote será descartado.
É correto apenas o que se afirma em', 5, 'III, IV e V descrevem corretamente os campos IPv6. Os endereços têm 128 bits e a versão é 6.

Fonte: Questão 13 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000641', '50000000-0000-0000-0023-000000000129', 'II e IV.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000642', '50000000-0000-0000-0023-000000000129', 'I, II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000643', '50000000-0000-0000-0023-000000000129', 'I, III e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000644', '50000000-0000-0000-0023-000000000129', 'III, IV e V.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000645', '50000000-0000-0000-0023-000000000129', 'I, II, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000130', '40000000-0000-0000-0023-000000000012', 'Leia o texto a seguir.

O que é metaverso, conceito que deixou Zuckerberg obcecado?
De olho em uma transformação futurística da internet, o Facebook já investiu mais de US$ 50 milhões para construir ''universo virtual'' (24/11/2021)

O que é o metaverso?

Metaverso é um termo amplo. Geralmente, refere-se a ambientes de mundo virtual compartilhados que as pessoas podem acessar via internet. O termo pode se referir a espaços digitais que se tornam mais realistas com o uso de realidade virtual (RV) ou realidade aumentada (RA). Algumas pessoas também usam a palavra metaverso para descrever mundos de jogos, nos quais os usuários têm um personagem que pode andar e interagir com outros jogadores. Muitos livros e filmes de ficção científica, por exemplo, são ambientados em metaversos completos — mundos digitais alternativos que são indistinguíveis do mundo físico real. Mas isso ainda é ficção. Atualmente, a maioria dos espaços virtuais se parecem mais com o interior de um jogo de videogame do que com a vida real. O interesse acelerado neste mundo alternativo, porém, pode ser visto como resultado da pandemia covid-19. À medida que mais pessoas começaram a trabalhar e a frequentar a escola remotamente, aumentou a demanda por maneiras de tornar a interação online mais realista. O Facebook tem, hoje, mais de 10 mil funcionários focados na construção de dispositivos, como óculos de realidade aumentada, que ajudariam a acessar o metaverso da empresa. Na visão de Zuckerberg, esses dispositivos serão tão onipresentes quanto smartphones no futuro. Em setembro, a empresa anunciou um investimento de US$ 50 milhões para construir o metaverso: os recursos seriam usados ao longo de dois anos para garantir que as tecnologias do metaverso sejam "construídas de uma forma inclusiva e empoderadora".

Disponível em <https://www.terra.com.br/noticias/tecnologia/o-que-e-metaverso-conceito-que-deixou-zuckerberg-obcecado,d70358e652376e912b790a25f5f5a47alpwfw4og.html>. Acesso em 12 jan. 2022 (com adaptações).

Com base na leitura e nos seus conhecimentos, avalie as asserções e a relação proposta entre elas.

I. O metaverso é um ambiente digital imaginário, cópia exata do mundo físico real, em que as pessoas compartilham experiências.

PORQUE

II. No metaverso, são usadas tecnologias de realidade virtual e realidade aumentada que permitem que as pessoas façam interações online mais realistas.

A respeito dessas asserções, assinale a opção correta.', 6, 'A asserção I é falsa: o metaverso não é uma cópia exata do mundo físico real — o texto afirma que mundos indistinguíveis do real ainda são ficção e que a maioria dos espaços virtuais se parece mais com um videogame. A asserção II é verdadeira: segundo o texto, "o termo pode se referir a espaços digitais que se tornam mais realistas com o uso de realidade virtual (RV) ou realidade aumentada (RA)". Alternativa D.

Fonte: CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000646', '50000000-0000-0000-0023-000000000130', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000647', '50000000-0000-0000-0023-000000000130', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000648', '50000000-0000-0000-0023-000000000130', 'A asserção I é uma proposição verdadeira, e a asserção II é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000649', '50000000-0000-0000-0023-000000000130', 'A asserção I é uma proposição falsa, e a asserção II é uma proposição verdadeira.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000650', '50000000-0000-0000-0023-000000000130', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000131', '40000000-0000-0000-0023-000000000012', 'Leia o meme e o texto a seguir.

Disponível em <https://pt.dopl3r.com/memes/engra%C3%A7ado/as-pessoas-deveriam-antes-de-compartilhar-pesquisar-se-as-frases-atribuidasa-pessoasfamosas-realmente-pertencem-a-elas-d-pedro/102625/>. Acesso em 21 jul. 2021.

Fake news são notícias e informações falsas — ou modificadas — veiculadas na internet com o propósito de manipular pessoas e eventos. Elas também estão ligadas ao sensacionalismo, que visa a chamar a atenção e a obter “likes” para gerar lucro.
Segundo pesquisa do Instituto Reuters para o estudo do Jornalismo, as redes sociais são a maior fonte de notícias para os brasileiros. E isso só aumenta, já que o percentual de pessoas que usam as redes sociais como fonte de notícias foi de 47% em 2013 para 72% em 2016.
Isso mostra que a repercussão de uma notícia falsa pode atingir inúmeras pessoas em poucos minutos e acarretar prejuízos morais e até mesmo financeiros.
Algumas pessoas acreditam que as fake news prejudicam apenas pessoas públicas, mas isso não é uma regra. É o caso de uma mulher em São Paulo que foi espancada até a morte depois de ter sido acusada de sequestrar e matar crianças para fazer magia negra. Os boatos associavam seu nome e sua imagem ao crime; só após sua morte a verdade apareceu.
Outra situação envolvendo fake news foi a da vereadora Marielle Franco, que teve seu nome vinculado a mentiras com o intuito de desqualificar sua imagem. Uma das notícias foi a de que ela seria casada com um traficante e eleita por uma das maiores facções criminosas do país, o Comando Vermelho. Contudo, tais informações eram inverídicas.

COMO IDENTIFICAR NOTÍCIAS FALSAS
- Considere a fonte: clique fora da história para investigar o site, sua missão e contato.
- Leia mais: títulos chamam a atenção para obter cliques. Qual é a história completa?
- Verifique o autor: faça uma breve pesquisa sobre o autor. Ele é confiável? Ele existe mesmo?
- Fontes de apoio?: clique nos links. Verifique se a informação oferece apoio à história.
- Verifique a data: repostar notícias antigas não significa que sejam relevantes atualmente.
- Isso é uma piada?: caso seja muito estranho, pode ser uma sátira. Pesquise sobre o site e o autor.
- É preconceito?: avalie se seus valores próprios e crenças podem afetar seu julgamento.
- Consulte especialistas: pergunte a um bibliotecário ou consulte um site de verificação gratuito.
(IFLA – International Federation of Library Associations and Institutions. Tradução: Denise Cunha.)

Disponível em <https://foconoenem.com/fake-news-redacao-enem/>. Acesso em 20 jan. 2019.

Com base na leitura e nos seus conhecimentos, avalie as afirmativas.

I. O meme, para criticar a propagação de fake news, apoia-se, ironicamente, em uma citação falsa.
II. O meme e o texto apresentam discursos antagônicos, pois o primeiro mostra que as notícias falsas podem ser simples brincadeira.
III. O texto alerta para a necessidade de se checar a fonte das informações, pois as fake news podem trazer prejuízo à sociedade.

É correto o que se afirma apenas em', 7, 'Estão corretas I e III. A afirmativa I é correta: certamente a citação do meme não é de autoria de Dom Pedro, o que torna irônica a crítica às frases falsamente atribuídas. A II é incorreta: os discursos não são antagônicos, pois os dois textos criticam as fake news. A III é correta: o texto aponta problemas causados pela divulgação de notícias falsas e mostra formas de checar a veracidade das informações. Alternativa C.

Fonte: CQA/UNIP.', '/assets/question-fg24-q016.png', 'Meme com retrato pintado de Dom Pedro, de cabelos escuros e uniforme com dragonas douradas, e a frase: ''As pessoas deveriam, antes de compartilhar, pesquisar se as frases atribuídas a pessoas famosas realmente pertencem a elas. D. Pedro''.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000651', '50000000-0000-0000-0023-000000000131', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000652', '50000000-0000-0000-0023-000000000131', 'I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000653', '50000000-0000-0000-0023-000000000131', 'I e III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000654', '50000000-0000-0000-0023-000000000131', 'III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000655', '50000000-0000-0000-0023-000000000131', 'II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000132', '40000000-0000-0000-0023-000000000012', 'Leia o texto a seguir.

O último paradoxo da vida moderna: por que ficamos presos ao celular, mas odiamos falar por telefone?
Não deixe uma ligação rápida arruinar uma longa e confusa série de mensagens de WhatsApp
Sílvia Lopez – 01/06/2019

Para iniciar um texto, Hemingway dizia a si mesmo: “Escreva a frase mais verdadeira que você conhece”. Neste caso, seria: a psicóloga Cristina Pérez, do Siquia, respondeu por meio de mensagens de áudio às perguntas que lhe enviamos por e-mail. Essa curiosidade metajornalística não tem importância nem altera a qualidade de suas respostas, só ilustra a variedade e a fluidez de opções com as quais podemos nos comunicar hoje. Recebemos um e-mail? Respondemos com um áudio. Chegou um áudio de WhatsApp? Respondemos com um texto. Recebemos um telefonema? Não respondemos. Esperamos. Esperamos. E escrevemos: “Você me ligou? Não posso falar, é melhor me escrever”. O paradoxo do grande vício do século XXI é que estamos presos ao celular, mas temos fobia das ligações telefônicas.

Voto de silêncio
É uma tendência mais presente entre os mais jovens, mas comum em todas as faixas etárias: só na Espanha, o uso diário de aplicativos de mensagens instantâneas como WhatsApp, Telegram e Facebook Messenger é quase o dobro do uso de ligações por telefone fixo e celular, segundo o Relatório da Sociedade Digital na Espanha de 2018, da Fundação Telefónica. Não só preferimos as mensagens instantâneas aos telefonemas, como também preferimos essas mensagens a interagir com outras pessoas. Ou pelo menos foi o que 95,1% da população espanhola disse preferir (o cara a cara só tem 86,6% de popularidade). A ligação telefônica – que, até não muito tempo atrás, esperávamos com alegria ou tolerávamos com resignação, mas nunca evitávamos com uma rejeição universal – tornou-se uma presença intrusiva e incômoda, perturbadora e tirânica, mas por quê? “Uma das razões é que quando recebemos uma ligação, ela interrompe algo que estávamos fazendo, ou simplesmente não temos vontade de falar nesse momento”, explica a psicóloga Cristina Pérez. “Por outro lado, também exige de nós uma resposta imediata, ao contrário do que ocorre na comunicação escrita, que nos permite pensar bem no que queremos dizer. E a terceira razão seria o fato de não poder saber de antemão qual será a duração do telefonema”, acrescenta.

[…]

Disponível em <https://brasil.elpais.com/brasil/2019/06/01/tecnologia/1559392400_168692.html?utm_source=Facebook&ssm=FB_BR_CM&fbclid=IwAR0tUqfDyfynJW1aheWqEnGYU1GxGvsGbJmdxD63FnvmY-jCT7CAkjKswWs#Echobox=1625268988>. Acesso em 06 jul. 2021 (com adaptações). Trechos omitidos estão indicados por […].

Com base na leitura, avalie as afirmativas.

I. De acordo com a pesquisa, falar ao telefone ou encontrar alguém pessoalmente são ações indesejadas pela maioria da população.
II. O paradoxo apontado no texto refere-se ao fato de as pessoas alternarem diversos formatos de respostas às mensagens do dia a dia.
III. De acordo com a psicóloga, o telefonema apresenta, para muitas pessoas, a desvantagem de exigir uma resposta imediata e de interromper o que se está fazendo no momento.

É correto o que se afirma em', 8, 'Apenas a afirmativa III está correta. A I é incorreta porque, segundo a pesquisa citada, o "cara a cara" tem 86,6% de popularidade, ou seja, encontrar alguém pessoalmente não é indesejado pela maioria. A II é incorreta porque o paradoxo refere-se ao fato de as pessoas viverem conectadas, com o celular na mão, mas não quererem falar por meio dele. A III é correta: a psicóloga afirma que "uma das razões é que quando recebemos uma ligação, ela interrompe algo que estávamos fazendo", e que o telefonema "exige de nós uma resposta imediata". Alternativa B.

Fonte: CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000656', '50000000-0000-0000-0023-000000000132', 'I, II e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000657', '50000000-0000-0000-0023-000000000132', 'III, apenas.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000658', '50000000-0000-0000-0023-000000000132', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000659', '50000000-0000-0000-0023-000000000132', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000660', '50000000-0000-0000-0023-000000000132', 'I e II, apenas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000133', '40000000-0000-0000-0023-000000000012', 'Leia a charge e o trecho do ensaio a seguir.

Disponível em <http://angloguarulhos.com.br/temas-pos-verdade-e-manipulacao-das-redes-sociais/>. Acesso em 05 fev. 2018.
Observação. No primeiro quadrinho, vê-se uma caricatura do filósofo René Descartes (1596 - 1650) e a frase conhecida como a máxima do seu pensamento.

No campo das pós-verdades; ou quando o verde também é azul

Eduardo Marks de Marques

Até meados de novembro de 2016, se alguém me falasse em “pós-verdade”, talvez a minha referência mental imediata fosse ao trabalho realizado pelo Ministério da Verdade na Inglaterra (já nem tão) distópica criada por George Orwell em seu romance 1984. Esse ministério era responsável por promover ações de propaganda para a manutenção do partido no poder e, talvez mais sintomaticamente para os tempos em que vivemos, rever e reescrever a história para que ela sempre estivesse alinhada aos interesses presentes do poder. Para mim, “pós-verdade” era isso: transformar o passado a partir dos alinhamentos ideológicos do presente. No entanto, com a nomeação do termo como a palavra do ano pelos lexicógrafos do Oxford Dictionaries, me vi obrigado a rever uma série de posições. Conforme a definição, “pós-verdade” (...) denota circunstâncias nas quais os fatos objetivos são menos importantes em moldar a opinião pública do que apelos emocionais e crenças individuais. Ao ler tal definição, fiquei duplamente surpreso; primeiramente, porque ela consegue (...) resumir bem os últimos anos, ao menos no Ocidente. Quem frequenta as redes sociais como eu não consegue mais ignorar não só a polarização maniqueísta pela qual a sociedade está passando, mas também (e, quiçá, como sua causa e consequência ao mesmo tempo) essa tentativa voraz de transformar vivências e opiniões pessoais em experiência universal e senso comum. A pós-verdade surge para dar nome a essa prática humana assustadora, não para entendê-la e, eventualmente, domesticá-la, mas, sim, para validá-la. A pós-verdade é meta-pós-verdade em sua essência. Estamos perdendo a habilidade de refletir criticamente sobre a realidade que nos circunda e essa tentativa constante de transformar ontologia em epistemologia de forma direta é sua consequência mais maligna especialmente porque ela vem acompanhada de um complexo de Deus (...). Na língua japonesa, o kanji 青 pode referir-se ao mesmo tempo às cores azul e verde. O contexto faz com que saibamos a qual delas o ideograma aponta em determinado momento. A aceitação da polissemia faz com que haja harmonia em seu uso. Será que conseguiremos chegar a um estágio em que superemos as pós-verdades e consigamos voltar a conviver com dúvidas?
Disponível em <https://revistacult.uol.com.br/home/no-campo-das-pos-verdades-ou-quando-o-verde-tambem-e-azul/>. Acesso em 08 fev. 2018 (com adaptações).

Com base na leitura, avalie as afirmativas.

I. A charge valoriza a evolução do pensamento humano e a superação das ideias cartesianas, promovidas pelo acesso à informação que temos atualmente.
II. A charge e o texto indicam que a pós-verdade é marcada pela supressão da razão e da reflexão, substituídas pela mera crença.
III. De acordo com o texto, na era da pós-verdade, opiniões e crenças pessoais tendem a ser divulgadas como verdades universais e alimentam o senso comum.
IV. O autor espera que a pós-verdade seja superada e, assim, as pessoas reaprendam, por meio da razão, a separar o azul do verde, eliminando dúvidas e divergências.
É correto o que se afirma somente em', 9, 'Alternativa C. As afirmativas II e III são corretas: a pós-verdade é mostrada, no texto e na charge, como a crença sem reflexão ou comprovação; e, segundo o texto, as pessoas tendem a aceitar e a divulgar informações apenas porque acreditam nelas, sem usar o senso crítico. A afirmativa I é incorreta porque a charge critica o indivíduo contemporâneo que acredita em informações sem refletir sobre elas ou checá-las. A IV é incorreta porque o autor não defende a eliminação das dúvidas nem das divergências; ele propõe que o senso crítico e a reflexão superem a mera crença.

Fonte: Questão 32 – CQA/UNIP.', '/assets/question-fg24-q032.png', 'Charge de Shovel em dois quadros. Quadro "Verdade": caricatura de Descartes com a frase "Penso, logo existo.". Quadro "Pós-Verdade": um homem de expressão vazia com a frase "Acredito, logo estou certo.".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000661', '50000000-0000-0000-0023-000000000133', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000662', '50000000-0000-0000-0023-000000000133', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000663', '50000000-0000-0000-0023-000000000133', 'II e III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000664', '50000000-0000-0000-0023-000000000133', 'III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000665', '50000000-0000-0000-0023-000000000133', 'II e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000134', '40000000-0000-0000-0023-000000000012', 'Leia o texto e avalie as afirmativas a seguir.

O celular se torna uma arma dos cidadãos contra a impunidade
Raquel Seco

A polícia começou dizendo que o tiro que matou Carlos Augusto Braga na quinta-feira passada foi acidental. Poucas horas depois dos distúrbios no bairro da Lapa (São Paulo), desencadeados por uma operação contra a pirataria, a polícia se viu obrigada a retificar: o agente disparou contra a cabeça do vendedor ambulante de 30 anos quando este tentou tomar dele um spray de pimenta. Várias pessoas gravaram a cena. Os telefones celulares tornaram-se uma arma dos brasileiros contra a impunidade, especialmente das forças de segurança. A ONG Fórum Brasileiro de Segurança Pública registrou 1.890 mortes em operações policiais em 2012, atribuídas “rotineiramente” a tiroteios com grupos criminosos. O que aconteceria se ninguém tivesse filmado? Em 2013, 75,5% dos brasileiros com mais de 10 anos de idade tinham um telefone celular, 5% a mais que no ano anterior, segundo pesquisa do Instituto Brasileiro de Geografia e Estatística. Em 2012, Paulo Batista do Nascimento, de 25 anos, morreu em São Paulo depois de ser atingido por vários disparos da polícia. Um vizinho filmou-o sendo retirado de casa sob a acusação de ter participado em um assalto. Em dado momento, um policial se posiciona para atirar. Ouve-se um disparo e, quando a câmera volta a mostrar a rua, a viatura está indo embora. Os quatro policiais acusados foram absolvidos no mês passado. Em fevereiro, o país ficou chocado com a imagem de um adolescente agredido e acorrentado a um poste no Rio de Janeiro. Alguns vizinhos o castigaram por supostos roubos no bairro e produziram uma imagem especialmente dolorosa para uma nação que pôs fim à escravidão em 1888. Yvonne Bezerra de Melo, a mulher de 66 anos que alertou as autoridades, recebeu uma enxurrada de insultos nas redes sociais por ajudar “um delinquente”. Cláudia Silva Ferreira, faxineira de 38 anos, morreu em 16 de março deste ano atingida por uma bala perdida em uma favela do Rio de Janeiro. A viatura policial que a levava para o hospital arrastou seu corpo pendurado no porta-malas por 250 metros. Um motorista gravou tudo. O escândalo foi enorme. Seis policiais acusados de matá-la já haviam retornado ao trabalho em julho, embora em funções longe das ruas, de acordo com o jornal O Globo. Há algumas semanas, em um centro comercial de São Paulo, a polícia abordou dois jovens negros por suspeitar que tinham roubado uma loja de roupas. Até chegar o momento em que a dona do comércio defendeu os dois, confirmando que haviam pagado por tudo o que tinham na sacola. Dezenas de pessoas gravaram a cena para deixar claro o que estava acontecendo, enquanto uma multidão se reuniu para gritar em defesa dos jovens. Os garotos e o pai deles denunciaram o comportamento da polícia. A onda de linchamentos na América Latina também chegou ao Brasil. Em abril, durante a febre de execuções populares, o sociólogo José de Souza Martins dizia ao EL PAÍS: “Três anos atrás, eram três ou quatro por semana. Depois das manifestações de junho (de 2013), passaram a uma média de uma tentativa por dia. Hoje temos mais de uma tentativa por dia”. Um jovem de 24 anos foi espancado até a morte por vizinhos dentro do hospital onde era examinado para determinar se ele havia estuprado um menor. Uma pessoa filmou dezenas de pessoas invadindo o centro médico. No total, 24 pessoas estão sendo investigadas. […]
Disponível em <http://brasil.elpais.com/brasil/2014/09/21/sociedad/1411333593_390676.html>. Acesso em 24 set. 2014 (com adaptações). Trechos omitidos estão indicados por […].

I. As imagens captadas por celulares, de acordo com o texto, podem ser uma arma para os cidadãos se defenderem da arbitrariedade do poder público.
II. De acordo com o texto, os celulares têm contribuído para a redução da violência no Brasil.
III. As imagens gravadas serviram de prova em 1.890 mortes ocorridas em operações policiais em 2012.
É correto o que se afirma apenas em', 10, 'Alternativa A. Somente a afirmativa I é correta: o texto cita vários casos em que o registro com o celular serviu de prova para revelar crimes e arbitrariedades do poder estatal. A II é incorreta porque o texto não cita redução da violência, muito menos provocada pelo celular; apenas indica o celular como ferramenta de defesa dos cidadãos. A III é incorreta porque o número 1.890 refere-se às mortes ocorridas em operações policiais em 2012, e não a casos em que imagens serviram de prova.

Fonte: Questão 75 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000666', '50000000-0000-0000-0023-000000000134', 'I.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000667', '50000000-0000-0000-0023-000000000134', 'I e II.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000668', '50000000-0000-0000-0023-000000000134', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000669', '50000000-0000-0000-0023-000000000134', 'I e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000670', '50000000-0000-0000-0023-000000000134', 'II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000135', '40000000-0000-0000-0023-000000000012', 'Leia os quadrinhos e o texto a seguir.

Disponível em <https://www.facebook.com/tirasarmandinho/photos>. Acesso em 30 nov. 2014.

O Mito da Caverna, ou Alegoria da Caverna, foi escrito pelo filósofo Platão e está contido em “A República”, no livro VII. Na alegoria, narra-se o diálogo de Sócrates com Glauco e Adimato. É um dos textos mais lidos no mundo filosófico. A história narra a vida de alguns homens que nasceram e cresceram dentro de uma caverna e ficavam voltados para o fundo dela. Ali contemplavam uma réstia de luz que refletia sombras no fundo da parede. Esse era o seu mundo. Certo dia, um dos habitantes resolveu voltar-se para o lado de fora da caverna e logo ficou cego devido à claridade da luz. E, aos poucos, vislumbrou outro mundo com natureza, cores, “imagens” diferentes do que estava acostumado a “ver”. Voltou para a caverna para narrar o fato aos seus amigos, mas eles não acreditaram nele e, revoltados com a “mentira”, mataram-no. Com essa alegoria, Platão divide o mundo em duas realidades: a sensível, que se percebe pelos sentidos, e a inteligível (o mundo das ideias). O primeiro é o mundo da imperfeição, e o segundo encontraria toda a verdade possível para o homem. Assim, o ser humano deveria procurar o mundo da verdade para que conseguisse atingir o bem maior para sua vida. Em nossos dias, muitas são as cavernas em que nos envolvemos e pensamos ser a realidade absoluta.
Disponível em <http://filosofia.uol.com.br>. Acesso em 30 nov. 2014 (com adaptações).

Com base na leitura, avalie as afirmativas.

I. O personagem da charge afirma que vivemos na caverna de Platão porque ele não tem acesso às modernas tecnologias.
II. A referência ao mito da caverna de Platão alude ao fato de que a vida virtual, por meio dos modernos aparelhos, é intensa hoje.
III. Os quadrinhos enaltecem os modernos aparelhos como forma de ter acesso a informações, uma vez que o personagem pôde aprender filosofia por meio da internet.
IV. A expressão “caverna de Platão” na tirinha tem sentido positivo e enaltece a sociedade tecnológica contemporânea.
É correto o que se afirma somente em', 11, 'Alternativa D. Somente a afirmativa II é correta: o personagem aplica o conceito filosófico à atualidade, em que a virtualidade é intensa e a realidade é conhecida, muitas vezes, pelas imagens virtuais. A I é incorreta porque a referência ao mito indica que vivemos em um mundo de "reflexos" que confundimos com a realidade. A III é incorreta porque não há intenção de enaltecer os aparelhos, mas de evidenciar que as pessoas vivem de forma virtual. A IV é incorreta porque a expressão "caverna de Platão" indica que as pessoas vivem no "mundo das sombras", sem enaltecer a sociedade tecnológica.

Fonte: Questão 80 – CQA/UNIP.', '/assets/question-fg24-q080.png', 'Tirinha de Armandinho em três quadros: um menino aponta o celular do amigo e diz "Esse celular é do tempo das cavernas!"; Armandinho responde "E daí?" e depois "Nós somos do tempo das cavernas!"; no último quadro, completa: "Vivemos na caverna de Platão!".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000671', '50000000-0000-0000-0023-000000000135', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000672', '50000000-0000-0000-0023-000000000135', 'II e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000673', '50000000-0000-0000-0023-000000000135', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000674', '50000000-0000-0000-0023-000000000135', 'II.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000675', '50000000-0000-0000-0023-000000000135', 'I e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000136', '40000000-0000-0000-0023-000000000012', 'Leia a charge a seguir.

Disponível em <http://blogs.odiario.com/wilteixeira/wp-content/uploads/sites/36/2010/08/cartum02blog.jpg>. Acesso em 03 ago. 2015.

Com base na leitura, avalie as afirmativas.

I. O objetivo da charge é enaltecer o modo como a internet contribui para a construção do conhecimento dos jovens.
II. Na charge, sugere-se que o contato com as redes sociais pode, muitas vezes, fazer com que as pessoas percam o contato com o mundo real.
III. O personagem da charge reconhece, no mundo real, aquilo que aprendeu na realidade virtual, o que indica o papel educativo da internet atualmente.
É correto o que se afirma somente em', 12, 'Alternativa B. Somente a afirmativa II é correta: a charge retrata a alienação do jovem que só vive no mundo digital e tenta associar, de forma equivocada, os elementos do mundo real ao que conhece na rede. A I é incorreta porque a charge não enaltece a internet como meio de conhecimento, já que ilustra o não reconhecimento de um pássaro por um jovem da era digital. A III é incorreta porque o reconhecimento feito pelo personagem é equivocado: a charge brinca com o nome da rede social e o termo em inglês que se refere ao pio dos pássaros.

Fonte: Questão 87 – CQA/UNIP.', '/assets/question-fg24-q087.png', 'Charge "Juventude digital": um jovem aponta para um pássaro azul no chão e grita "Olha, mãe! Um Twitter".');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000676', '50000000-0000-0000-0023-000000000136', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000677', '50000000-0000-0000-0023-000000000136', 'II.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000678', '50000000-0000-0000-0023-000000000136', 'III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000679', '50000000-0000-0000-0023-000000000136', 'I e II.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000680', '50000000-0000-0000-0023-000000000136', 'I e III.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000013', '10000000-0000-0000-0000-000000000005', 'Banco de questões — Parte 1');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000137', '40000000-0000-0000-0023-000000000013', 'Uma indústria de alimentos compra sementes de vários fornecedores. No recebimento das cargas, as sementes passam por uma operação de classificação por cor, em uma esteira adquirida do fabricante MAQ, equipada com sensores e software de processamento de imagens. Na etapa seguinte do processo, as sementes são separadas em lotes, pelo critério de tamanho, e são, então, empacotadas. A separação dos lotes é realizada por um mecanismo robótico, controlado por computador e que, pelo fato de sofrer contínuo desgaste, necessita ser substituído a cada 1.000 horas de uso. Durante a última troca, em razão da indisponibilidade do equipamento produzido pela empresa MAQ, a indústria instalou, com sucesso, um equipamento robótico similar.

Considerando o processo descrito, julgue os itens a seguir, relacionados aos fatores de qualidade.

I. As operações de classificação e separação de sementes se interrelacionam e não podem falhar, pois essa falha acarretaria prejuízos. O atributo de qualidade correspondente a essas operações, e que deve ser observado pelo software, é a interoperabilidade.
II. Caso o responsável pela instalação do sistema robotizado não tenha encontrado dificuldade em fazê-lo comunicar-se com o equipamento de outra marca, é correto concluir que o sistema que controla o robô é portável.
III. A maneira como ocorre a interação com o sistema computacional sugere que alguns requisitos, como ergonomia, sejam observados na interface. Por isso, é correto concluir que o software utilizado pela indústria contempla o fator denominado usabilidade.

Assinale a opção correta.', 1, 'Apenas o item III está certo. O item I é incorreto: operações que não podem falhar correspondem ao atributo confiabilidade, e não à interoperabilidade (capacidade de dois sistemas se comunicarem adequadamente). O item II é incorreto: a substituição do robô por equipamento de outra marca não caracteriza portabilidade, pois o ambiente é mantido; é o novo robô que tem interface compatível com o sistema atual. O item III é correto: a ergonomia de software trata das capacidades e limites humanos no projeto de interfaces e faz parte do fator de qualidade usabilidade. Logo, apenas um item está certo (alternativa A).

Fonte: Questão 18 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000681', '50000000-0000-0000-0023-000000000137', 'Apenas um item está certo.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000682', '50000000-0000-0000-0023-000000000137', 'Apenas os itens I e II estão certos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000683', '50000000-0000-0000-0023-000000000137', 'Apenas os itens I e III estão certos.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000684', '50000000-0000-0000-0023-000000000137', 'Apenas os itens II e III estão certos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000685', '50000000-0000-0000-0023-000000000137', 'Todos os itens estão certos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000138', '40000000-0000-0000-0023-000000000013', 'Com relação a conceitos de orientação a objetos, julgue os itens.

I. As variáveis ou métodos declarados com modificador de acesso private só são acessíveis a métodos da classe em que são declarados.
II. Uma classe deve possuir uma única declaração de método construtor.
III. Uma instância de uma classe abstrata herda atributos e métodos de sua superclasse direta.
IV. O polimorfismo permite substituir a lógica condicional múltipla (lógica switch ou faça caso).

São corretos apenas os itens', 2, 'O item I é correto: essa é a definição do modificador private — os membros só são acessíveis à própria classe, e nem subclasses os acessam. O item II é incorreto: além do construtor padrão, uma classe pode ter inúmeros construtores. O item III é incorreto: classes abstratas só podem ser herdadas, nunca instanciadas, logo não existe instância de classe abstrata. O item IV é correto: praticamente qualquer switch pode ser substituído por polimorfismo, em que classes derivadas da mesma superclasse respondem de forma especializada ao mesmo método, decidido em tempo de execução. Corretos apenas I e IV (alternativa C).

Fonte: Questão 32 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000686', '50000000-0000-0000-0023-000000000138', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000687', '50000000-0000-0000-0023-000000000138', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000688', '50000000-0000-0000-0023-000000000138', 'I e IV.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000689', '50000000-0000-0000-0023-000000000138', 'II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000690', '50000000-0000-0000-0023-000000000138', 'II e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000139', '40000000-0000-0000-0023-000000000013', 'Após atuar como programador em uma empresa de desenvolvimento de software por aproximadamente 10 anos, um funcionário que se destacou por nunca atrasar um cronograma foi nomeado gerente de projetos. Ao assumir o primeiro projeto, o funcionário foi informado que sua principal responsabilidade era a realização da entrega conforme o cronograma estabelecido no contrato. Para o gerenciamento de tempo, o gerente de projetos irá utilizar o PMBOK. Considerando essa situação, é correto afirmar que o gerente de projetos deverá coordenar processos de', 3, 'No PMBOK, os processos necessários para entregar o projeto no prazo pertencem ao Gerenciamento de Tempo: definição das atividades, sequenciamento das atividades, estimativa de recursos e de duração das atividades, desenvolvimento do cronograma e controle do cronograma (alternativa B). As demais alternativas listam processos de outras áreas: Qualidade (A), Escopo (C), Custos (D) e Aquisições (E).

Fonte: Questão 33 – Enade 2008.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000691', '50000000-0000-0000-0023-000000000139', 'planejamento, garantia e controle da qualidade.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000692', '50000000-0000-0000-0023-000000000139', 'definição e sequenciamento de atividades, estimativa de recursos e duração da atividade, desenvolvimento e controle do cronograma.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000693', '50000000-0000-0000-0023-000000000139', 'planejamento, definição, verificação e controle do escopo.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000694', '50000000-0000-0000-0023-000000000139', 'estimativa de custos, realização do orçamento e controle de custos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000695', '50000000-0000-0000-0023-000000000139', 'planejamento de compra e contratações, seleção de fornecedores e encerramento do contrato.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000140', '40000000-0000-0000-0023-000000000013', 'Eclipse, Netbeans, Jdeveloper são exemplos de ambientes integrados de desenvolvimento, chamados de IDE, que têm por objetivo facilitar o desenvolvimento de softwares, provendo maior produtividade e gerenciamento de projetos. A especificação JavaBeans foi criada para ser um padrão de desenvolvimento de componentes que possam ser facilmente usados por outros desenvolvedores em diferentes IDE. Com relação ao tema, avalie as asserções e a relação proposta entre elas.

I. Seja para o Netbeans ou para o Eclipse, é possível adquirir componentes de terceiros que facilitem a implementação do seu projeto

PORQUE

II. Como o código desses componentes está em linguagem intermediária, ou seja, independente da arquitetura de um computador real, só é necessário que a máquina virtual esteja instalada no computador onde o aplicativo será executado e a máquina virtual será a responsável pela interpretação do código para a linguagem de máquina do computador em execução. Acerca dessas asserções, assinale a alternativa correta.', 4, 'Ambas são verdadeiras, mas a portabilidade pela máquina virtual não justifica a aquisição de componentes de terceiros.

Fonte: Questão 16 - Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000696', '50000000-0000-0000-0023-000000000140', 'As duas asserções são proposições verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000697', '50000000-0000-0000-0023-000000000140', 'As duas asserções são proposições verdadeiras, e a segunda não justifica a primeira.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000698', '50000000-0000-0000-0023-000000000140', 'A primeira asserção é uma proposição verdadeira, e a segunda é uma proposição falsa.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000699', '50000000-0000-0000-0023-000000000140', 'A primeira asserção é uma proposição falsa, e a segunda é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000700', '50000000-0000-0000-0023-000000000140', 'As duas asserções são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000141', '40000000-0000-0000-0023-000000000013', 'O paradigma de programação orientado a objetos tem sido largamente utilizado no desenvolvimento de sistemas. Considerando o conceito de herança, avalie as afirmativas.

I. Herança é uma propriedade que facilita a implementação de reuso.

II. Quando uma subclasse é criada, ela herda todas as características da superclasse, não podendo possuir propriedades e métodos próprios.

III. Herança múltipla é uma propriedade na qual uma superclasse possui diversas subclasses.

IV. Extensão é uma das formas de se implementar herança. É correto apenas o que se afirma em', 5, 'Herança facilita o reuso e pode ser implementada por extensão. Subclasses podem ter características próprias; herança múltipla envolve mais de uma superclasse.

Fonte: Questão 21 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000701', '50000000-0000-0000-0023-000000000141', 'I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000702', '50000000-0000-0000-0023-000000000141', 'III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000703', '50000000-0000-0000-0023-000000000141', 'I e IV.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000704', '50000000-0000-0000-0023-000000000141', 'II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000705', '50000000-0000-0000-0023-000000000141', 'II e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000142', '40000000-0000-0000-0023-000000000013', 'Nos anos 1970, os sistemas executavam em mainframes com aplicativos escritos em linguagens estruturadas e com todas as funcionalidades em um único módulo, com grande quantidade de linhas de código. Acessos a bancos de dados não relacionais, regras de negócios e tratamento de telas para terminais "burros" ficavam no mesmo programa. Posteriormente, uma importante mudança ocorreu: a substituição dos terminais "burros" por microcomputadores, permitindo que todo o tratamento da interface, e de algumas regras de negócios, passassem a ser feitas nas estações clientes. Surgiam as aplicações cliente-servidor. A partir dos anos 1990 até os dias atuais, as mudanças foram mais radicais, os bancos de dados passaram a ser relacionais e distribuídos. As linguagens passaram a ser orientadas a objetos, cuja modelagem encapsula dados e oferece funcionalidades através de métodos. A interface passou a ser web. Vive-se a era das aplicações em três camadas. Considerando a evolução da arquitetura de software de sistemas de informação, conforme citado no texto acima, avalie as seguintes afirmações:

I. A separação dos sistemas em três camadas lógicas torna os sistemas mais complexos, requerendo pessoal mais especializado.

II. A separação dos sistemas em três camadas lógicas torna os sistemas mais flexíveis, permitindo que as partes possam ser alteradas de forma independente.

III. A separação dos sistemas em três camadas lógicas aumentou o acoplamento, dificultando a manutenção. É correto o que se afirma em', 6, 'I e II são corretas. A divisão em camadas exige maior especialização e facilita alterações independentes, diminuindo o acoplamento.

Fonte: Questão 18 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000706', '50000000-0000-0000-0023-000000000142', 'II, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000707', '50000000-0000-0000-0023-000000000142', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000708', '50000000-0000-0000-0023-000000000142', 'I e II, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000709', '50000000-0000-0000-0023-000000000142', 'I e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000710', '50000000-0000-0000-0023-000000000142', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000143', '40000000-0000-0000-0023-000000000013', 'Leia o texto a seguir. O barramento é o elemento de conexão entre todos os componentes do computador, como memória, CPU e dispositivos de entrada e saída. O barramento de dados é o meio por onde serão trafegados os dados. O barramento de endereços transporta a informação do endereço do dispositivo que poderá acessar o barramento de dados; e o barramento de controle serve para determinar o sentido do fluxo de dados (se os dados são de entrada ou saída da CPU), e se os dados devem ser destinados à memória ou aos dispositivos de I/O e também para controlar o clock no barramento. STALLINGS, W. Arquitetura e Organização de Computadores. 8 ed. São Paulo: Pearson Prentice Hall, 2010 (com adaptações).

Considerando um computador com um barramento de dados de 4 bits e barramento de endereços de 3 bits, ele poderá endereçar, respectivamente, quantas posições de memória e quantos dispositivos de I/O?', 7, 'Três bits de endereço permitem 2³ = 8 posições de memória ou oito dispositivos de entrada e saída.

Fonte: Questão 27 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000711', '50000000-0000-0000-0023-000000000143', '4 e 4.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000712', '50000000-0000-0000-0023-000000000143', '4 e 8.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000713', '50000000-0000-0000-0023-000000000143', '8 e 3.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000714', '50000000-0000-0000-0023-000000000143', '8 e 4.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000715', '50000000-0000-0000-0023-000000000143', '8 e 8.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000144', '40000000-0000-0000-0023-000000000013', 'Leia o texto a seguir. UML é uma linguagem padrão para desenvolver e documentar projetos de software e permite que desenvolvedores visualizem os produtos de seus trabalhos em diagramas padronizados. Ela surgiu como uma proposta de ser uma linguagem para modelagem de dados que usava diversos artefatos para representar o modelo de negócio e um desses artefatos é o diagrama de classes. PRESSMAN, R.S. Engenharia de software. 6. ed. Porto Alegre: Bookman, 2006 (com adaptações).

Se um projeto não tem a documentação apropriada ou se está com a documentação desatualizada, uma opção é a engenharia reversa que possibilita mapear códigos para diagramas UML. A seguir, é apresentado um código na linguagem de programação JAVA.

1 package default;
2
3 public class Funcionario extends Pessoa {
4 private double salario;
5
6 public Funcionario(int rg, String nome,
7 double salario) {
8 super(rg, nome);
9 this.salario = salario;
10 }
11 public double getSalario() {
12 return salario;
13
14 }
15 public double obterSalario(double
16 percentualAcrescimo) {
17 double salarioReajustado = salario +
18 salario * percentualAcrescimo / 100;
19 return salarioReajustado;
20
21 }
22 public double obterSalario(double
23 adicional, double desconto){
24 return this.getSalario() + adicional-desconto;
25
26 }
27 }
Utilizando a engenharia reversa nesse trecho de código, o diagrama UML de classes correspondente é', 8, 'O material indica A: Pessoa é generalização de Funcionario e o diagrama contempla o construtor e as duas sobrecargas de obterSalario.

Fonte: Questão 29 – Enade 2014.', '/assets/question-t07-q06.png', 'Cinco diagramas de classes UML, um por alternativa, com as classes Pessoa e Funcionario. O conteúdo de cada diagrama está descrito no texto da alternativa correspondente.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000716', '50000000-0000-0000-0023-000000000144', 'Classe Pessoa, com compartimento de atributos vazio, operação +Pessoa(rg:int,nome:String). Linha contínua de Funcionario a Pessoa com triângulo vazado apontando para Pessoa. Classe Funcionario, com compartimento de atributos vazio e operações:
+Funcionario(rg:int,nome:String,salario:double)
+getSalario(): double
+obterSalario(adicional:double,desconto:double): double
+obterSalario(percentualAcrescimo:double): double.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000717', '50000000-0000-0000-0023-000000000144', 'Classe Pessoa, com compartimento de atributos vazio, operação +Pessoa(rg:int,nome:String). Linha contínua simples entre Pessoa e Funcionario, sem triângulo. Classe Funcionario, com compartimento de atributos vazio e operações:
+Funcionario(rg:int,nome:String,salario:double)
+getSalario(): double
+obterSalario(adicional:double,desconto:double): double
+obterSalario(percentualAcrescimo:double): double.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000718', '50000000-0000-0000-0023-000000000144', 'Classe Pessoa, com compartimento de atributos vazio, operação +Funcionario(rg:int,nome:String). Linha contínua de Funcionario a Pessoa com triângulo vazado apontando para Pessoa. Classe Funcionario, com compartimento de atributos vazio e operações:
+Funcionario(rg:int,nome:String,salario:double)
+getSalario(): double
+obterSalario(adicional:double,desconto:double): double
+obterSalario(percentualAcrescimo:double): double.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000719', '50000000-0000-0000-0023-000000000144', 'Classe Pessoa, com compartimento de atributos vazio, operação +Pessoa(rg:int,nome:String). Linha contínua de Funcionario a Pessoa com triângulo vazado apontando para Pessoa. Classe Funcionario, com compartimento de atributos vazio e operações:
+Funcionario(rg:int,nome:String,salario:double)
+getSalario(): double
+obterSalario(adicional:double,desconto:double): double.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000720', '50000000-0000-0000-0023-000000000144', 'Classe Pessoa, com compartimento de atributos vazio e compartimento de operações vazio. Linha contínua de Funcionario a Pessoa com triângulo vazado apontando para Pessoa. Classe Funcionario, com compartimento de atributos vazio e operações:
+Funcionario(rg:int,nome:String,salario:double)
+getSalario(): double
+obterSalario(percentualAcrescimo:double): double
+obterSalario(adicional:double,desconto:double): double.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000145', '40000000-0000-0000-0023-000000000013', 'Analise o fluxograma a seguir.

Em relação à execução de testes de caixa branca sobre este fluxograma, avalie as afirmativas a seguir.

I. Os caminhos 1-2-3-4-5, 1-2-3-4-6, 1-2-3-7-9, 1-2-3-7-8-9 formam um conjunto de caminhos de execução independentes.
II. O cálculo de complexidade ciclomática fornece a quantidade de caminhos independentes a testar.
III. Testes sobre caminhos independentes podem ser executados em programas procedurais, mas não podem ser executados em programas orientados a objetos.

É correto o que se afirma em', 9, 'Segundo o material, I e II são corretas; testes de caminhos independentes também se aplicam a programas orientados a objetos.

Fonte: Questão 31 – Enade 2014.', '/assets/question-t08-q01.png', 'Fluxo: Início → 1 → 2 → decisão 3. De 3, segue para decisão 4 ou decisão 7. De 4, segue para 5 ou 6. De 7, segue para 9 ou decisão 8. De 8, segue para 9 ou 5. Os nós 5, 6 e 9 levam ao Fim.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000721', '50000000-0000-0000-0023-000000000145', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000722', '50000000-0000-0000-0023-000000000145', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000723', '50000000-0000-0000-0023-000000000145', 'I e II, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000724', '50000000-0000-0000-0023-000000000145', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000725', '50000000-0000-0000-0023-000000000145', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000146', '40000000-0000-0000-0023-000000000013', 'O gerenciamento de projetos de sistemas é essencial para a engenharia de software. Um mau gerenciamento acarreta atraso na entrega do programa, custo maior do que o programado e falha no atendimento de requisitos. O quadro a seguir representa de forma hipotética algumas tarefas de um projeto de desenvolvimento de software. Esse quadro mostra as atividades, sua duração e as respectivas interdependências.

Tarefa | Duração (dias) | Dependências
T1 | 5 | -
T2 | 8 | T1
T3 | 2 | T2
T4 | 4 | -
T5 | 2 | T3, T4
T6 | 4 | -
T7 | 3 | T5

Com base na análise do quadro, o tempo mínimo necessário para terminar o projeto é de', 10, 'O caminho crítico T1, T2, T3, T5 e T7 soma 5 + 8 + 2 + 2 + 3 = 20 dias.

Fonte: Questão 34 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000726', '50000000-0000-0000-0023-000000000146', '13 dias.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000727', '50000000-0000-0000-0023-000000000146', '15 dias.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000728', '50000000-0000-0000-0023-000000000146', '16 dias.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000729', '50000000-0000-0000-0023-000000000146', '20 dias.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000730', '50000000-0000-0000-0023-000000000146', '28 dias.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000147', '40000000-0000-0000-0023-000000000013', 'O Rational Unified Process (RUP) é subdividido em fases, que indicam a ênfase que é dada ao projeto em um dado instante, e em fluxos de trabalho, que definem os grupos de atividades a serem realizadas ao longo das fases. Considerando que no desenvolvimento de software utilizam-se técnicas de análise e projeto orientado a objetos e que as atividades sejam distribuídas de acordo com o RUP, o momento em que devem ser elaborados os diagramas de classes e de interação entre os objetos do sistema é', 11, 'Na elaboração, o fluxo de análise e design concentra o esforço de organização da arquitetura, incluindo diagramas de classes e de interação.

Fonte: Questão 24 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000731', '50000000-0000-0000-0023-000000000147', 'na fase de concepção, no fluxo de modelagem de negócios.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000732', '50000000-0000-0000-0023-000000000147', 'na fase de elaboração, no fluxo de análise e design.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000733', '50000000-0000-0000-0023-000000000147', 'na fase de concepção, no fluxo de análise e design.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000734', '50000000-0000-0000-0023-000000000147', 'na fase de elaboração, no fluxo de requisitos.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000735', '50000000-0000-0000-0023-000000000147', 'na fase de concepção, no fluxo de requisitos.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000148', '40000000-0000-0000-0023-000000000013', 'Leia o texto a seguir.

Às vezes, garantia de qualidade significa simplesmente a definição de procedimentos, processos e padrões que visam reforçar que a qualidade de software seja atingida. Em outros casos, a garantia de qualidade também inclui todo o gerenciamento de configuração, atividades de verificação e validação aplicados após o produto ter sido entregue por uma equipe de desenvolvimento.
SOMMERVILLE, I. Engenharia de software. 9. ed. São Paulo: Pearson, 2011. p.455.

Qualquer alteração inserida no processo de desenvolvimento de software aumenta a amplitude de erros e tende a descaracterizar o projeto inicialmente planejado, afetando a qualidade do produto ou serviço. O controle e a garantia da qualidade de software visam satisfazer as necessidades dos stakeholders; assegurar que os requisitos dos usuários sejam atendidos pelas especificações dos produtos ou serviços; definir os processos para que o desenvolvimento do sistema atenda esses requisitos; gerenciar versões, mudanças, releases e a construção do sistema. A fim de assegurar a garantia da qualidade do software é indispensável definir um processo para controlar a documentação elaborada durante o processo de desenvolvimento. Considerando essa situação, avalie as afirmativas.

I. As técnicas de verificação e validação de software estabelecem a confiança de que o sistema que esteja sendo desenvolvido é adequado ao seu propósito.
II. A gerência de configuração provê pontos de controle sobre os artefatos produzidos e modificados por diferentes recursos.
III. O gerenciamento de mudanças deve documentar a detecção de bugs e problemas introduzidos após a construção de uma nova versão do software.
IV. Faz parte das atribuições da equipe de garantia de qualidade examinar se os testes do sistema proporcionam cobertura dos requisitos e manter registros adequados do processo de teste.
V. A revisão de software tem por objetivo armazenar os documentos num repositório central.

É correto apenas o que se afirma em', 12, 'I, II e IV são corretas. O gerenciamento de mudanças é contínuo, e revisões visam identificar problemas e melhorias, não apenas armazenar documentos.

Fonte: Questão 33 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000736', '50000000-0000-0000-0023-000000000148', 'I, II e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000737', '50000000-0000-0000-0023-000000000148', 'I, II e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000738', '50000000-0000-0000-0023-000000000148', 'I, III e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000739', '50000000-0000-0000-0023-000000000148', 'II, IV e V.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000740', '50000000-0000-0000-0023-000000000148', 'III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000149', '40000000-0000-0000-0023-000000000013', 'A gerência de configuração de software, também chamada de gerência de mudança e configuração é o processo que mantém atualizadas as informações dos elementos de configuração. A esse respeito, avalie as afirmativas.

I. A auditoria de software é um processo que consiste em verificar se a linha de base foi atendida ou se os requisitos do sistema foram atendidos.
II. A linha de base é o marco de referência, a partir do qual serão feitos os controles de mudança, e pode ser a versão 1.0 de um software.
III. Um item de configuração é um elemento unitário, que compõe aquele software e deve ser gerenciado.

É correto o que se afirma em', 13, 'II e III são corretas. A auditoria também verifica processos e padrões de engenharia, tendo escopo mais amplo que o descrito em I.

Fonte: Questão 30 – Enade 2014.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000741', '50000000-0000-0000-0023-000000000149', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000742', '50000000-0000-0000-0023-000000000149', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000743', '50000000-0000-0000-0023-000000000149', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000744', '50000000-0000-0000-0023-000000000149', 'II e III, apenas.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000745', '50000000-0000-0000-0023-000000000149', 'I, II e III.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000014', '10000000-0000-0000-0000-000000000005', 'Banco de questões — Parte 2');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000150', '40000000-0000-0000-0023-000000000014', 'A álgebra booleana apresenta um operador unário ~, conhecido como NÃO, e os operadores binários * e +, conhecidos como E e OU, respectivamente. A tabela verdade é utilizada para validar uma fórmula composta de operadores da álgebra booleana. A seguir, é apresentada a tabela verdade para as proposições p, q e r diante da fórmula G, em que V representa uma proposição verdadeira e F uma proposição falsa.

p | q | r | G
V | V | V | V
V | V | F | F
V | F | V | F
V | F | F | F
F | V | V | V
F | V | F | V
F | F | V | V
F | F | F | V

Considerando as informações contidas na tabela acima e a ordem de precedência dos operadores booleanos, a fórmula G apresenta a mesma tabela verdade da proposição', 1, 'A expressão ~p + q * r reproduz a tabela: é verdadeira quando p é falsa ou quando q e r são verdadeiras.

Fonte: Questão 10 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000746', '50000000-0000-0000-0023-000000000150', 'p + ~q * r', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000747', '50000000-0000-0000-0023-000000000150', 'p + q * ~r', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000748', '50000000-0000-0000-0023-000000000150', '~p + q * r', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000749', '50000000-0000-0000-0023-000000000150', '~p + ~q * r', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000750', '50000000-0000-0000-0023-000000000150', '~p + q * ~r', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000151', '40000000-0000-0000-0023-000000000014', 'No desenvolvimento de um sistema de automação para um clube recreativo, serão implementados módulos para o departamento administrativo, tais como os módulos de cadastro de associados e de gestão de mensalidades. Na construção desses módulos, algumas regras de negócio serão aplicadas conforme o diagrama abaixo.

Com base nesse diagrama, avalie as afirmativas.

I. Haverá somente 12 mensalidades para cada associado, ou seja, as mensalidades do associado não poderão ultrapassar os 12 meses do ano.
II. Não existem associados sem mensalidades, nem mensalidades sem associado a elas relacionado.
III. Alterando-se o valor da mensalidade definido para cada tipo de associado cadastrado, o sistema automaticamente altera os valores das mensalidades geradas anteriormente.
IV. Poderão existir tipos de associados que não terão nenhum associado relacionado a eles. É correto apenas o que se afirma em', 2, 'As multiplicidades indicam uma ou mais mensalidades por associado e permitem tipos sem associados; II e IV são corretas.

Fonte: Questão 11 – Enade 2017.', '/assets/question-t09-q02.png', 'Três classes com atributos privados. Tipo_Associado: codigo:int, descricao:string, valorMensalidade:currency. Associado: codigo:int, nome:string, endereco:string, telefone:string. Mensalidade: codigo:int, anomesreferencia:string, valormensalidade:currency, datavencimento:date, valorpago:currency, datapagamento:date. A associação Tipo_Associado—Associado tem 1 junto a Tipo_Associado e 0..* junto a Associado; Associado—Mensalidade tem 1 junto a Associado e 1..* junto a Mensalidade.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000751', '50000000-0000-0000-0023-000000000151', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000752', '50000000-0000-0000-0023-000000000151', 'I e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000753', '50000000-0000-0000-0023-000000000151', 'II e IV.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000754', '50000000-0000-0000-0023-000000000151', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000755', '50000000-0000-0000-0023-000000000151', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000152', '40000000-0000-0000-0023-000000000014', 'Leia o texto a seguir. A engenharia de requisitos, do ponto de vista do processo de software, é uma ação de engenharia de software importante, que se inicia durante a atividade de comunicação e continua na de modelagem. Ela deve ser adaptada às necessidades do processo, do projeto, do produto e das pessoas que estão realizando o trabalho. PRESSMAN, R. S. Engenharia de software: uma abordagem profissional. 8. ed. Porto Alegre: AMGH, 2016 (com adaptações).

Considere os requisitos, a seguir, de um sistema para uma universidade, na qual se pretenda gerenciar o setor acadêmico.

- R1: o sistema deve permitir que cada professor realize o lançamento de notas das turmas nas quais lecionou;
- R2: o sistema deverá ser desenvolvido de forma a possibilitar seu transporte para outro sistema operacional em, no máximo, sessenta dias;
- R3: o sistema deve permitir que um estudante realize a sua matrícula nas disciplinas oferecidas em semestre letivo;
- R4: o sistema atualiza a nota do estudante, permitindo sua visualização, em até dois segundos depois do momento que o professor a registra;
- R5: o sistema deve permitir que o auxiliar de serviços acadêmicos realize o cadastro de um estudante em não mais do que dez minutos de orientação. Nessa situação, representam descrições de requisitos não funcionais apenas os requisitos', 3, 'R2, R4 e R5 especificam, respectivamente, portabilidade, tempo de resposta e facilidade de aprendizagem, características não funcionais.

Fonte: Questão 12 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000756', '50000000-0000-0000-0023-000000000152', 'R1, R2 e R3.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000757', '50000000-0000-0000-0023-000000000152', 'R1, R2 e R5.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000758', '50000000-0000-0000-0023-000000000152', 'R1, R3 e R4.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000759', '50000000-0000-0000-0023-000000000152', 'R2, R4 e R5.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000760', '50000000-0000-0000-0023-000000000152', 'R3, R4 e R5.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000153', '40000000-0000-0000-0023-000000000014', 'Na área de desenvolvimento de software, prazos, custos e qualidade são questões que demandam gerenciamento, para que se evitem atrasos, estouros orçamentários e sistemas que não atendam aos requisitos. Sobre o modelo CMMI, avalie as asserções e a relação proposta entre elas.

I. O CMMI fornece diretrizes para a melhoria dos processos e habilidades organizacionais, incluindo o ciclo de vida de produtos e serviços, que abrange as fases de concepção, desenvolvimento, aquisição, entrega e manutenção.
PORQUE
II. As empresas brasileiras estão aderindo programas de fomento à melhoria da qualidade de software, por meio da aplicação do modelo de maturidade CMMI, que é mais direcionado às pequenas e médias empresas, apesar de também ser um modelo aplicável em grandes organizações, sejam elas públicas ou sejam elas privadas. A respeito dessas asserções, assinale a opção correta.', 4, 'O CMMI orienta a melhoria de processos, mas não é direcionado especificamente às pequenas e médias empresas.

Fonte: Questão 13 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000761', '50000000-0000-0000-0023-000000000153', 'As asserções I e II são proposições verdadeiras, e a asserção II justifica a I.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000762', '50000000-0000-0000-0023-000000000153', 'As asserções I e II são proposições verdadeiras, e a asserção II não justifica a I.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000763', '50000000-0000-0000-0023-000000000153', 'A asserção I é uma proposição verdadeira, e a II é uma proposição falsa.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000764', '50000000-0000-0000-0023-000000000153', 'A asserção I é uma proposição falsa, e a II é uma proposição verdadeira.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000765', '50000000-0000-0000-0023-000000000153', 'As asserções I e II são proposições falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000154', '40000000-0000-0000-0023-000000000014', 'O seguinte diagrama de classe representa a modelagem de um serviço de transferência de materiais entre funcionários de uma empresa.

Considerando o diagrama de classe apresentado, avalie as afirmativas.

I. A classe Funcionario é abstrata.
II. Uma RequisicaoTransferencia só existe se estiver vinculada a um Material.
III. A classe Funcionario, em razão de sua associação, possui um atributo do tipo RequisicaoTransferencia.
IV. Em uma implementação da classe RequisicaoTransferencia, é necessário adicionar um atributo simples do tipo Material. É correto o que se afirma em', 5, 'Somente II é correta no material: a composição e a multiplicidade exigem material vinculado à requisição; a associação com Funcionario é unidirecional.

Fonte: Questão 16 – Enade 2017.', '/assets/question-t09-q05.png', 'Funcionario, com nome:string privado e nome da classe sem itálico; RequisicaoTransferencia, com dataRequisicao:date privado; Material, com descricao:string e preco:double privados. Duas setas sólidas partem de RequisicaoTransferencia para Funcionario, com os papéis privados origem e destino; há 1 junto à origem. Uma linha com losango preenchido junto a RequisicaoTransferencia e seta para Material tem o papel privado material, 0..1 junto à requisição e 1..* junto ao material.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000766', '50000000-0000-0000-0023-000000000154', 'II, apenas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000767', '50000000-0000-0000-0023-000000000154', 'I e II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000768', '50000000-0000-0000-0023-000000000154', 'III e IV, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000769', '50000000-0000-0000-0023-000000000154', 'I, III e IV, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000770', '50000000-0000-0000-0023-000000000154', 'I, II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000155', '40000000-0000-0000-0023-000000000014', 'Após a implantação de um sistema em ambiente de produção, ele passa para a fase de manutenção dentro do ciclo de vida do desenvolvimento de software. Os sistemas geralmente necessitam de diversos tipos de manutenção durante sua existência. Considerando a etapa de manutenção no processo de desenvolvimento de software, avalie as afirmativas.

I. A fase de manutenção é uma parte explícita do modelo em cascata do processo de desenvolvimento de software.
II. A atualização do sistema para inserir customizações é considerada um tipo de manutenção.
III. A depuração do programa é um processo específico da fase de desenvolvimento e um tipo de manutenção.
IV. O acréscimo de novas funções a um sistema existente, sem perturbar sua operação, é considerado um tipo de manutenção.
V. A manutenção do sistema está relacionada ao aumento do ciclo de vida do software. É correto apenas o que se afirma em', 6, 'I, II, IV e V são corretas. A depuração não é exclusiva de uma fase: pode ser empregada no desenvolvimento e na manutenção.

Fonte: Questão 17 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000771', '50000000-0000-0000-0023-000000000155', 'I e III.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000772', '50000000-0000-0000-0023-000000000155', 'IV e V.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000773', '50000000-0000-0000-0023-000000000155', 'I, II e III.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000774', '50000000-0000-0000-0023-000000000155', 'I, II, IV e V.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000775', '50000000-0000-0000-0023-000000000155', 'II, III, IV e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000156', '40000000-0000-0000-0023-000000000014', 'O quadro a seguir apresenta um exemplo de documentação de caso de uso Encerrar Conta para um Sistema de Controle Bancário.

Encerrar Conta
Ator principal: Cliente
Atores secundários: Funcionário
Resumo: Este caso de uso descreve as etapas necessárias para que um cliente encerre uma conta.
Pré-condições: É necessário existir uma conta ativa.
Pós-condições: Nenhuma

Fluxo principal
Ações do ator:
1. Solicitar encerramento de conta fornecendo o seu número.
Ações do sistema:
2. Executar caso de uso Emitir Saldo.
3. Encerrar a conta.
Restrições/validações:
1. A conta só pode ser encerrada pelo seu titular.
2. A conta só pode ser encerrada se o seu saldo estiver zerado.

Fluxo alternativo I – saldo positivo
Ações do ator:
Ações do sistema:
1. Executar caso de uso Realizar Saque.

Fluxo alternativo II – saldo negativo
Ações do ator:
1. Fornecer valor para depósito.
Ações do sistema:
2. Executar caso de uso Realizar Depósito.

Fluxo Alternativo III – manutenção do Cadastro de Cliente
Ações do ator:
Ações do sistema:
1. Se for a única conta do cliente, atualizar seu cadastro, tornando-o inativo. Executar o caso de uso Manter Cliente.

Com base no quadro apresentado, assinale a opção na qual o diagrama corresponde a documentação descrita para o caso de uso Encerrar Conta usando associação de extensão com restrição e ponto de extensão.', 7, 'A alternativa E apresenta as restrições de saldo e os pontos de extensão coerentes com o caso de uso.

Fonte: Questão 20 – Enade 2017.', '/assets/question-t09-q08.png', 'Cinco diagramas identificados por A, B, C, D e E. As relações, os pontos de extensão e as anotações de cada figura estão transcritos integralmente nas respectivas alternativas.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000776', '50000000-0000-0000-0023-000000000156', 'Diagrama com Cliente associado a Encerrar Conta, Emitir Saldo, Realizar saque e Realizar depósito; Funcionário associado a Encerrar Conta; Encerrar Conta inclui Emitir Saldo; Manter Cliente, Realizar saque e Realizar depósito estendem Encerrar Conta. Encerrar Conta lista os pontos de extensão Saldo negativo e Saldo positivo. A extensão Realizar saque tem a restrição “Se o saldo for negativo”; Realizar depósito tem “Se o saldo for positivo”.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000777', '50000000-0000-0000-0023-000000000156', 'Diagrama com Cliente associado a Encerrar Conta, Emitir Saldo, Realizar saque e Realizar depósito; Funcionário associado a Encerrar Conta; Encerrar Conta inclui Emitir Saldo; Manter Cliente, Realizar saque e Realizar depósito estendem Encerrar Conta. O compartimento extension points de Encerrar Conta está vazio. A extensão Realizar saque tem a restrição “Se o saldo for negativo”; Realizar depósito tem “Se o saldo for positivo”.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000778', '50000000-0000-0000-0023-000000000156', 'Diagrama com Cliente associado a Encerrar Conta, Emitir Saldo, Realizar saque e Realizar depósito; Funcionário associado a Encerrar Conta; Encerrar Conta inclui Emitir Saldo; Manter Cliente, Realizar saque e Realizar depósito estendem Encerrar Conta. O compartimento extension points de Encerrar Conta está vazio. As anotações das extensões Realizar saque e Realizar depósito contêm apenas “saldo”.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000779', '50000000-0000-0000-0023-000000000156', 'Diagrama com Cliente associado a Encerrar Conta, Emitir Saldo, Realizar saque e Realizar depósito; Funcionário associado a Encerrar Conta; Encerrar Conta inclui Emitir Saldo; Manter Cliente, Realizar saque e Realizar depósito estendem Encerrar Conta. Encerrar Conta lista os pontos de extensão Saldo negativo e Saldo positivo. As anotações das extensões Realizar saque e Realizar depósito contêm apenas “saldo”.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000780', '50000000-0000-0000-0023-000000000156', 'Diagrama com Cliente associado a Encerrar Conta, Emitir Saldo, Realizar saque e Realizar depósito; Funcionário associado a Encerrar Conta; Encerrar Conta inclui Emitir Saldo; Manter Cliente, Realizar saque e Realizar depósito estendem Encerrar Conta. Encerrar Conta lista os pontos de extensão Saldo negativo e Saldo positivo. A extensão Realizar saque tem a restrição “Se o saldo for positivo”; Realizar depósito tem “Se o saldo for negativo”.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000157', '40000000-0000-0000-0023-000000000014', 'O método do caminho crítico identifica a sequência de atividades a que o gerente de projetos deve dar mais atenção, porque, caso uma delas atrase, todo o projeto estará atrasado. A tabela a seguir apresenta a estrutura de atividades de um projeto.

Atividade | Atividade predecessora | Duração (dias)
A | -- | 3
B | A | 5
C | -- | 12
D | -- | 4
E | D | 2
F | D | 5
G | F | 7
H | E e G | 8
I | B | 11
J | C, H e I | 3

Com base nas informações apresentadas na tabela, avalie as afirmativas.

I. | O caminho crítico é composto pelas atividades A, B, I e J.
II. | O caminho crítico tem 27 dias.
III. | A atividade H faz parte do caminho crítico.
IV. | O projeto em pauta possui dois caminhos críticos.

É correto apenas o que se afirma em', 8, 'O caminho crítico é D, F, G, H e J, com duração de 27 dias; somente II e III são corretas.

Fonte: Questão 14 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000781', '50000000-0000-0000-0023-000000000157', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000782', '50000000-0000-0000-0023-000000000157', 'I e IV.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000783', '50000000-0000-0000-0023-000000000157', 'II e III.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000784', '50000000-0000-0000-0023-000000000157', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000785', '50000000-0000-0000-0023-000000000157', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000158', '40000000-0000-0000-0023-000000000014', 'Leia o texto a seguir. Os modelos de processo foram propostos para trazer ordem ao caos existente na área de desenvolvimento de software. A história mostra que esses modelos trouxeram considerável contribuição no trabalho da engenharia de software. PRESSMAN, R. S. Engenharia de software: uma abordagem profissional. 8. ed. Porto Alegre: AMGH, 2016 (com adaptações).

A respeito dos modelos de processo, avalie as afirmativas.

I. São atividades do modelo incremental: especificação, desenvolvimento e validação.
II. No modelo espiral, a fase de modelagem é responsável, entre outras atividades, pela estimativa, cronograma e análise de risco.
III. O modelo em cascata sugere uma abordagem sequencial e sistemática para o desenvolvimento de software, iniciando na especificação de requisitos e finalizando com a entrega do software concluído. É correto o que se afirma em', 9, 'I e III são corretas. Estimativas, cronograma e análise de risco pertencem ao planejamento, não à modelagem, no modelo espiral.

Fonte: Questão 21 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000786', '50000000-0000-0000-0023-000000000158', 'II, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000787', '50000000-0000-0000-0023-000000000158', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000788', '50000000-0000-0000-0023-000000000158', 'I e II, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000789', '50000000-0000-0000-0023-000000000158', 'I e III, apenas.', true, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000790', '50000000-0000-0000-0023-000000000158', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000159', '40000000-0000-0000-0023-000000000014', 'Um desenvolvedor de software recém-formado foi contratado para a implementação de um projeto em uma empresa e, em reunião, recebeu várias explicações sobre como a gerência de configuração funcionava. Considerando essa situação, avalie as afirmativas, referentes às informações dadas ao desenvolvedor.

I. Inicialmente, para ter acesso à base de desenvolvimento, o profissional deve realizar uma operação de checkout para baixar os arquivos do projeto que estão armazenados no servidor.
II. Na situação em que mais de um desenvolvedor estiver modificando um mesmo documento, ao se tentar realizar uma operação de commit, pode ser necessário realizar uma operação de tag(release) para resolução do conflito entre a versão local e a versão mais recente no repositório, caso algum desenvolvedor tenha submetido uma mudança no documento previamente.
III. No desenvolvimento de um novo caso de uso, em que diversos arquivos sejam modificados, é recomendada a criação de uma ramificação (branch).
IV. A versão estável é o ramo principal de desenvolvimento, que segue do começo do desenvolvimento até o momento presente. É correto apenas o que se afirma em', 10, 'I e III são corretas. Conflitos são resolvidos por merge, e a versão estável não se confunde com o ramo contínuo de desenvolvimento.

Fonte: Questão 22 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000791', '50000000-0000-0000-0023-000000000159', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000792', '50000000-0000-0000-0023-000000000159', 'I e III.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000793', '50000000-0000-0000-0023-000000000159', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000794', '50000000-0000-0000-0023-000000000159', 'I, III e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000795', '50000000-0000-0000-0023-000000000159', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000160', '40000000-0000-0000-0023-000000000014', 'Um software com defeito pode ser consequência de problemas no levantamento dos requisitos, uma vez que o requisito pode ser ambíguo porque o cliente não estava convicto de sua real necessidade ou porque a equipe o interpretou mal e registrou uma especificação de forma incorreta. Por esses motivos, as verificações, as validações e os testes são fundamentais para se certificar da qualidade do software resultante. Considerando esse contexto, avalie as afirmativas.

I. O teste funcional certifica se o software desempenha as funções especificadas nos requisitos.
II. O teste de desempenho valida a conformidade da especificação do processo de desenvolvimento de software.
III. O teste de aceitação é realizado pelo cliente a fim de validar se aquilo que foi implementado é o que foi solicitado.
IV. O teste de instalação, invariavelmente, é executado no local determinado pelo cliente para instalação do software.

V. As técnicas de verificação e validação de software asseguram que o sistema que está sendo desenvolvido seja adequado ao seu propósito.
É correto apenas o que se afirma em', 11, 'I, III e V são corretas. Desempenho trata da performance do software; testes de instalação podem ocorrer em uma réplica do ambiente final.

Fonte: Questão 23 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000796', '50000000-0000-0000-0023-000000000160', 'I e IV.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000797', '50000000-0000-0000-0023-000000000160', 'I, III e V.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000798', '50000000-0000-0000-0023-000000000160', 'II, III e V.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000799', '50000000-0000-0000-0023-000000000160', 'II, IV e V.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000800', '50000000-0000-0000-0023-000000000160', 'I, II, III e V.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000161', '40000000-0000-0000-0023-000000000014', 'Nas décadas de 1970 e 1980, muitos sistemas corporativos foram desenvolvidos com a linguagem Cobol, utilizando o Sistema Gerenciador de Banco de dados ADABAS e arquivos indexados do tipo ISAM e VISAM. Alguns desses produtos de implementação foram, ou estão sendo, descontinuados pelos seus fabricantes. Por isso, o trabalho de reengenharia desses sistemas, utilizando linguagens mais modernas, como Python, Java ou mesmo C++, associadas com sistemas de banco de dados mais atuais, apresenta-se como uma boa oportunidade de negócios. Considerando esse cenário, avalie as afirmativas.

I. A dificuldade de reengenharia de sistemas antigos deve-se ao fato de que, na maioria das vezes, o desenvolvedor definia o sistema e esse já era o próprio processo da organização.
II. O custo de alteração para modernização de uma linha de código em Cobol é alto, por isso, fazer a manutenção desses sistemas é menos dispendioso.
III. Uma estratégia de conversão dos referidos sistemas para uma linguagem orientada a objetos é definir uma estrutura de classes e métodos e realizar o refatoramento do código. É correto o que se afirma em', 12, 'Segundo o material, todas as afirmativas são corretas: sistemas legados trazem dificuldades de reengenharia, custos de migração e oportunidades de refatoramento orientado a objetos.

Fonte: Questão 24 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000801', '50000000-0000-0000-0023-000000000161', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000802', '50000000-0000-0000-0023-000000000161', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000803', '50000000-0000-0000-0023-000000000161', 'I e II, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000804', '50000000-0000-0000-0023-000000000161', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000805', '50000000-0000-0000-0023-000000000161', 'I, II e III.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000162', '40000000-0000-0000-0023-000000000014', 'Para que se realize a multiplicação de probabilidades com maior facilidade, foi desenvolvida, utilizando-se o padrão MVC (Model-View-Controller), uma calculadora que pode ser configurada de dois modos: comum e probabilista. No primeiro, as multiplicações ocorrem de forma ordinária. No segundo, as multiplicações são feitas utilizando-se uma fórmula específica. A classe a seguir, escrita na linguagem Java, define o método multiplica. Ele é executado quando o botão da multiplicação é pressionado, e recebe como parâmetro os valores que o usuário deseja usar na operação, além de possuir uma variável de instância do tipo CalculadoraController. O método alteraModo é encarregado de alterar a instância para a qual essa variável faz referência conforme o modo selecionado pelo usuário. A instância interage com as partes do model apropriadas à solicitação realizada pelo usuário. Quando o usuário deseja usar o modo probabilista, a variável modo tem o valor 1, caso contrário, ela tem o valor 0.

public class Calculadora {
private CalculadoraController c;
private int modo;
public double multiplica (double[] valores) {
return c.multiplica (valores);
}
public void alteraModo () {
if ( modo == 1)
c = new ProbabilistaController();
else
c = new OrdinarioController();
}
}
O diagrama de classe que se segue mostra a hierarquia de controllers definida para a implementação da calculadora descrita. A hierarquia de classes de controle representa uma família de algoritmos intercambiáveis, por isso, o comportamento dos componentes da view, a cada instante, pode ser dinamicamente alterado, bastando trocar o tipo da instância referenciada pela variável c.

Considerando esse cenário, avalie as afirmativas.

I. A hierarquia exibida ilustra o uso do padrão de projetos Strategy.
II. O padrão composto MVC define a existência de um único controller e, portanto, a solução proposta não caracteriza o uso desse padrão.
III. O método multiplica da classe Calculadora chama o método multiplica de CalculadoraController, o que caracteriza uma conversão de interfaces e, portanto, o uso do padrão de projetos Adapter. É correto o que se afirma em', 13, 'Somente I é correta: os algoritmos intercambiáveis caracterizam Strategy; MVC admite mais de um controller e não ocorre conversão de interfaces.

Fonte: Questão 26 – Enade 2017.', '/assets/question-t10-q07.png', 'CalculadoraController aparece acima de ProbabilistaController e OrdinarioController. Duas linhas com setas partem das classes inferiores para CalculadoraController. Cada uma das três classes lista a operação pública multiplica(valores: double[]): double; a operação da classe superior está em itálico.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000806', '50000000-0000-0000-0023-000000000162', 'I, apenas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000807', '50000000-0000-0000-0023-000000000162', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000808', '50000000-0000-0000-0023-000000000162', 'I e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000809', '50000000-0000-0000-0023-000000000162', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000810', '50000000-0000-0000-0023-000000000162', 'I, II e III.', false, 5);
INSERT INTO assessments(id, course_id, title) VALUES ('40000000-0000-0000-0023-000000000015', '10000000-0000-0000-0000-000000000005', 'Banco de questões — Parte 3');
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000163', '40000000-0000-0000-0023-000000000015', 'A área de desenvolvimento de software está se tornando cada vez mais complexa. Para lidar com essa realidade, os desenvolvedores contam com linguagens de programação baseadas no paradigma de orientação a objetos, cujos pilares são abstração, encapsulamento, herança e polimorfismo. No código a seguir, observa-se a implementação de classes relacionadas.

public abstract class Impressora {
String nome;
Impressora() {}
Impressora(String n) {
this.nome = n;
}
public void imprimir() {}
}
public class Laser extends Impressora {
public Laser() {}
public void imprimir() {
System.out.println(“Imprimindo na Laser”);
}
}
class Matricial extends Impressora {
public Matricial () {}
public void imprimir() {
System.out.println(“Imprimindo na Matricial”);
}
}
public class JatoDeTinta extends Impressora {
public JatoDeTinta() {}
public void imprimir(){
System.out.println(“Imprimindo na Jato de tinta”);
}
}

public class Main {
public static void main(String args[]) {
Impressora imp[] = new Impressora[3];
imp[0] = new Laser();
imp[1] = new JatoDeTinta();
imp[2] = new Matricial();
for(int i = imp.length -1; i >= 0; i--){
imp[i].imprimir();
}
}
}
Com base nas informações do texto e no código apresentado, avalie as afirmativas a seguir.

I. A execução do código, via classe Main, resulta na seguinte saída:
Imprimindo na Laser
Imprimindo na Matricial
Imprimindo na Jato de tinta
II. O código faz uso da técnica denominada polimorfismo.
III. O código não será compilado, pois o vetor imp foi instanciado por meio da classe abstrata Impressora.
É correto o que se afirma em', 1, 'Somente II é correta: há polimorfismo; a impressão ocorre na ordem Matricial, Jato de tinta e Laser, e o vetor contém referências, sem instanciar a classe abstrata.

Fonte: Questão 30 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000811', '50000000-0000-0000-0023-000000000163', 'II, apenas.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000812', '50000000-0000-0000-0023-000000000163', 'III, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000813', '50000000-0000-0000-0023-000000000163', 'I e II, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000814', '50000000-0000-0000-0023-000000000163', 'I e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000815', '50000000-0000-0000-0023-000000000163', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000164', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir. Os requisitos de um sistema consistem nas descrições daquilo que o sistema deve fazer, dos serviços que o sistema oferece e das restrições ao seu funcionamento. Esses requisitos refletem as necessidades específicas dos clientes do sistema, como controlar um dispositivo, realizar um pedido ou encontrar informações. O processo de descobrir, analisar, documentar e verificar esses serviços e restrições é denominado engenharia de requisitos. SOMMERVILLE,
I. Engenharia de software. 9. ed. São Paulo: Pearson, 2011 (com adaptações).

Tendo o texto como referência, avalie as atribuições listadas abaixo, no que se refere à etapa de especificação de requisitos em projetos de software.

I. Identificar as expectativas e necessidades dos stakeholders com relação ao software a ser desenvolvido.
II. Distribuir os requisitos em categorias, explorar as relações entre eles e classificar sua importância para os stakeholders.
III. Produzir um documento de especificação de requisitos, de forma que todos os stakeholders possam entendê-lo.
IV. Examinar a especificação do software para assegurar que todos os requisitos foram definidos sem inconsistências. São atribuições na etapa de especificação de requisitos os itens', 2, 'As quatro atividades fazem parte da especificação: identificar necessidades, classificar e priorizar requisitos, documentá-los e verificar inconsistências.

Fonte: Questão 28 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000816', '50000000-0000-0000-0023-000000000164', 'I e III, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000817', '50000000-0000-0000-0023-000000000164', 'I e IV, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000818', '50000000-0000-0000-0023-000000000164', 'II e III, apenas.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000819', '50000000-0000-0000-0023-000000000164', 'II e IV, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000820', '50000000-0000-0000-0023-000000000164', 'I, II, III e IV.', true, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000165', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir. Conforme ilustrado na figura apresentada, se os requisitos não forem levantados e documentados adequadamente, o projeto não terá sucesso. A inclusão de boas práticas na execução das fases da engenharia de requisitos (elicitação, análise e negociação, documentação, validação e gerenciamento) pode contribuir significativamente para a obtenção de um software que atenda as expectativas e necessidades do cliente. SOMMERVILLE, I. A. N., RANSOM, J. An Empirical Study of Industrial Requirements Engineering Process Assessment and Improvement. Journal ACM Transactions on Software Engineering and Methodology, 14(1), p.85-117, 2005 (com adaptações).

Disponível em <http://www.projectcartoon.com>. Acesso em 05 jul. 2017 (com adaptações).

Nesse contexto, as atividades referentes à fase de análise e negociação de requisitos são:', 3, 'Análise e negociação envolvem classificar e priorizar requisitos, além de identificar e resolver conflitos.

Fonte: Questão 20 – Enade 2017.', '/assets/question-t12-q06.png', 'Três quadros de uma árvore e um balanço. “Como o cliente explicou”: três tábuas horizontais, uma acima da outra, suspensas por cordas de um galho. “Como o líder de projeto entendeu”: uma tábua presa por cordas dos dois lados do tronco, que atravessa a área do assento. “O que o cliente realmente necessitava”: um pneu pendurado por uma corda em um galho.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000821', '50000000-0000-0000-0023-000000000165', 'priorizar requisitos; classificar requisitos; planejar conflitos e resolvê-los.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000822', '50000000-0000-0000-0023-000000000165', 'criar um sumário de requisitos; definir termos especializados; rastrear requisitos.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000823', '50000000-0000-0000-0023-000000000165', 'registrar fonte de requisitos; procurar domínios de restrição; modelar casos de uso.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000824', '50000000-0000-0000-0023-000000000165', 'rastrear requisitos; definir políticas de mudança de requisitos; introduzir ferramentas de apoio.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000825', '50000000-0000-0000-0023-000000000165', 'escrever um manual de usuário; organizar inspeções de requisitos; desenvolver caso de teste preliminar.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000166', '40000000-0000-0000-0023-000000000015', 'O uso das técnicas de BPM (Business Process Management) visa à melhoria contínua do desempenho e à busca de resultados consistentes e alinhados aos objetivos estratégicos da empresa, sejam os processos automatizados ou não, e seus benefícios incluem o aumento de produtividade e a redução de erros, custos e desperdício. Considerando as ferramentas de TI que contribuem para a eficácia da implementação de BPM nas organizações, avalie as afirmativas a seguir, em relação às oportunidades de melhoria nos processos de negócio.

I. A utilização de SOA (Service Oriented Architecture) contribui para a criação de sistemas corporativos que se adaptam aos requisitos de BPM.
II. Para a implementação de softwares que respeitem a sintaxe BPM, deve-se ter acesso ao código fonte para identificar o padrão de armazenamento de dados.
III. A ferramenta de BPM chamada BAM (Business Activity Monitoring) é utilizada para a modelagem de processos e o gerenciamento de dados.
IV. A utilização de BPMS (Business Process Management Systems) permite gerar aplicações e fornecer suporte à execução de operações de negócio. É correto apenas o que se afirma em', 4, 'I e IV são corretas: SOA ajuda a integrar sistemas e BPMS apoia a execução de processos. BAM monitora atividades, não é ferramenta de modelagem e gerenciamento de dados.

Fonte: Questão 25 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000826', '50000000-0000-0000-0023-000000000166', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000827', '50000000-0000-0000-0023-000000000166', 'I e IV.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000828', '50000000-0000-0000-0023-000000000166', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000829', '50000000-0000-0000-0023-000000000166', 'I, II e III.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000830', '50000000-0000-0000-0023-000000000166', 'II, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000167', '40000000-0000-0000-0023-000000000015', 'O sistema de numeração, inserido na arquitetura e no funcionamento dos computadores, sempre foi muito utilizado na área computacional e pode ser escrito em diferentes bases numéricas, como: binária, octal, decimal ou hexadecimal. Durante a execução dos programas, a Unidade Central de Processamento (CPU) trabalha com os dados e instruções convertidos para dois estados distintos: 0 (zero) e 1 (um), que podem ser entendidos como “com energia” e “sem energia”, a chamada linguagem binária ou 0 e 1. Durante o processamento dos dados, as instruções e os dados são armazenados no formato binário na memória principal do computador. A CPU, trabalhando com dados no formato binário, aumenta sua capacidade e velocidade no processamento dos dados.
Alguns exemplos dos dados, representados em diferentes bases, são utilizados nos sistemas computacionais diariamente: o endereçamento IP dos computadores em uma rede são configurados na base decimal pontuada se for o IPv4, exemplo: 192.168.70.10; o número do endereço MAC-Address da placa de rede do computador é hexadecimal, exemplo: 00-15-5D-01-F2-00; já o sistema octal foi muito utilizado na computação, como uma alternativa mais compacta do sistema binário, na programação em linguagem de máquina.
Os profissionais que atuam na área da Tecnologia da Informação (TI) precisam constantemente interpretar, fazer cálculos ou converter dados entre as bases binária, decimal, octal ou hexadecimal. A tabela abaixo mostra os dígitos, a notação e alguns exemplos nas bases numéricas: 2, 8, 10 e 16.

Sistema na Base | Dígitos utilizados | Notação e exemplos
Binário – base 2 | 0, 1 | (1001)₂; (11011)₂
Octal – base 8 | 0, 1, 2, 3, 4, 5, 6, 7 | (27)₈; (35)₈; (16)₈
Decimal – base 10 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 | (45)₁₀; (120)₁₀
Hexadecimal – base 16 | 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, A, B, C, D, E, F | (1A)₁₆; (48)₁₆; (1E2)₁₆

STALLINGS, W. Arquitetura e Organização de Computadores. São Paulo: Pearson Education do Brasil, 2017 (com adaptações).

Fazendo a conversão da soma de: (1001)₂ + (15)₈ + (FF)₁₆, qual é o número equivalente na base decimal?', 5, 'Os numerais correspondem a 9, 13 e 255 em decimal, cuja soma é 277.

Fonte: Questão 27 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000831', '50000000-0000-0000-0023-000000000167', '(188)₁₀', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000832', '50000000-0000-0000-0023-000000000167', '(215)₁₀', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000833', '50000000-0000-0000-0023-000000000167', '(277)₁₀', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000834', '50000000-0000-0000-0023-000000000167', '(316)₁₀', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000835', '50000000-0000-0000-0023-000000000167', '(345)₁₀', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000168', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir. Arquitetura de software é uma representação que permite analisar a efetividade do projeto no entendimento dos requisitos declarados. Durante a fase de concepção da arquitetura, podem-se considerar alternativas de arquitetura em um estágio em que mudanças ainda são realizadas com menor esforço, diminuindo riscos associados à construção do software ainda na fase inicial. PRESSMAN, R. S. Engenharia de Software: uma abordagem profissional. 8. ed. Porto Alegre: AMGH, 2016 (com adaptações).

A respeito dos estilos e padrões arquiteturais contidos na engenharia de software, avalie as afirmativas.

I. Em arquiteturas orientadas a objetos, a comunicação entre os componentes do software é realizada por intermédio da troca de mensagens. 
II. As arquiteturas monolíticas consistem de um sistema dividido em pequenas partes, possibilitando que estas tenham sua manutenção, execução e evolução individual. 
III. No padrão arquitetural Modelo-Visão-Controle (MVC), a camada de Modelo armazena as interações realizadas no Controle, podendo ser apresentados/manipulados posteriormente na Visão. 
IV. Nas arquiteturas microsserviços, o software possui componentes altamente acoplados, dificultando a manutenção. É correto apenas o que se afirma em', 6, 'Segundo o material, I e III são corretas; monólitos não são serviços independentes e microsserviços não devem ser altamente acoplados.

Fonte: Questão 19 – Enade 2021.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000836', '50000000-0000-0000-0023-000000000168', 'I e III.', true, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000837', '50000000-0000-0000-0023-000000000168', 'II e III.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000838', '50000000-0000-0000-0023-000000000168', 'II e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000839', '50000000-0000-0000-0023-000000000168', 'I, II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000840', '50000000-0000-0000-0023-000000000168', 'I, III e IV.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000169', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir. Um erro comum que se observa nas abordagens da Internet das Coisas (Internet of things – IoT) é o desenvolvimento de um produto sem uma visão clara de geração de valor. É comum os desenvolvedores não terem a clareza do real valor a ser gerado aos usuários finais, concebendo um produto sem o seu valor agregado. Nesse sentido, para abertura de negócios inovadores, é essencial compreender o surgimento de novos negócios baseados em IoT e como essa revolução criará oportunidades. Disponível em <http://www.convergenciadigital.com.br>. Acesso em 27 jul. 2017 (com adaptações)

Com base nesse contexto, avalie as afirmativas.

I. Para que a IoT possa gerar valor aos negócios, é necessário considerar questões relacionadas a problemas da interoperabilidade de plataformas. 
II. O IoT permite uma independência da infraestrutura de telecomunicação e os seus projetos exigem o uso de novas tecnologias, como as impressoras 3D. 
III. A tríade composta pela criação de novos mercados digitais, gestão de risco e melhorias de eficiência é a chave para a transformação de modelos de negócios atuais a partir da revolução da IoT. É correto o que se afirma em', 7, 'O material considera I e III corretas: interoperabilidade e transformação dos modelos de negócios são relevantes à IoT.

Fonte: Questão 33 – Enade 2017.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000841', '50000000-0000-0000-0023-000000000169', 'I, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000842', '50000000-0000-0000-0023-000000000169', 'II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000843', '50000000-0000-0000-0023-000000000169', 'I e III, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000844', '50000000-0000-0000-0023-000000000169', 'II e III, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000845', '50000000-0000-0000-0023-000000000169', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000170', '40000000-0000-0000-0023-000000000015', 'Leia o texto e o infográfico a seguir.

Nióbio e grafeno: admiráveis materiais de um mundo novo

O uso do grafeno e do nióbio tem impulsionado o avanço tecnológico no mundo e aumenta a demanda por esses materiais. O Brasil, pioneiro nas pesquisas com ambos, ocupa posição de destaque no cenário mundial. O grafeno é composto de nanopartículas de carbono e tem propriedades como alta resistência, flexibilidade, transparência e elevada capacidade de conduzir eletricidade e calor. O Brasil detém 90% do mercado mundial, o que sugere grande potencial de exploração do material pelo país.

Material que não pode ser encontrado na natureza, o grafeno foi sintetizado pela primeira vez em 2004. Dois anos depois, pesquisadores da UFMG foram os primeiros a processar o grafeno por meio da esfoliação mecânica do grafite. A partir daí, começaram a desenvolver outros métodos de produção do grafeno e, em 2010, o material começou a ser sintetizado por meio da esfoliação química do grafite, processo que favorece a obtenção de maiores quantidades. Quem conta essa história é o professor Marcos Pimenta, do Departamento de Física da UFMG (...), que pesquisa a mistura de grafeno e nanotubos de carbono com diversos tipos de materiais, a fim de melhorar as suas capacidades mecânicas. Os nanotubos de carbono são obtidos quando o grafeno é enrolado em cilindros nanométricos. “Um nanotubo de carbono é 100 mil vezes menor, em espessura, que um fio de cabelo”, compara Pimenta.

Disponível em <https://ufmg.br/comunicacao/noticias/niobio-e-grafeno-admiraveis-materiais-de-um-mundo-novo>. Acesso em 05 fev. 2022 (com adaptações).

Potencialidades de uso do grafeno

POTENCIALIDADES DE USO
- Turbinar a internet: há estudos que mostram capacidade de tornar a internet até cem vezes mais rápida.
- Bateria de celular: há estudos que mostram que o uso do grafeno pode fazer baterias que carregarão em até 30 segundos.
- Embalar alimentos: um papel antibacteriano e que é permeável só à água foi criado com grafeno na Universidade de Xangai, na China.
- Camisinhas: devido à sua impermeabilidade, o grafeno está sendo usado para fazer preservativos, em estudos financiados pela Fundação Bill Gates.
- Isolar tumores: em testes realizados com animais na Polônia, o grafeno teve bons resultados no combate ao glioma (tipo de tumor no cérebro e na espinha).
- Saúde dos dentes: estudo na Princeton University, nos EUA, prevê a criação de um sensor de grafeno em formato de "tatuagem" para monitorar a saúde bucal.
- Transmissão FM: na Universidade de Columbia, nos EUA, engenheiros usaram grafeno para desenvolver o menor transmissor de Frequência Modulada (FM) de que se tem notícia.
- Dessalinizar água: para tornar água do mar potável.
- Acelerar chips: a IBM está usando grafeno e silício combinados para desenvolver um novo tipo de chip mais potente.
- Sequenciar DNA: pesquisadores da universidade de Harvard e do MIT desenvolveram um novo método para sequenciar o material genético usando água, grafeno e eletricidade.

Disponível em <https://demin.ufmg.br/tcc/00007.pdf>. Acesso em 05 fev. 2022.

Com base na leitura, avalie as afirmativas.

I. O grafeno é o único material natural que reúne as características necessárias para ser usado pela medicina no enfrentamento de sérios problemas de saúde, como no caso do câncer.
II. O grafeno é um material que apresenta aplicação em diversas áreas, como a odontologia e as telecomunicações.
III. Embora o grafeno seja fruto de uma tecnologia recente, o Brasil é uma das lideranças mundiais na pesquisa e na produção desse material.

É correto o que se afirma em', 8, 'Estão corretas II e III. A afirmativa I é incorreta porque o grafeno não é um material natural: como explica o texto, ele é sintetizado. A II é correta porque o infográfico mostra várias aplicações do material, entre elas "turbinar a internet" e melhorar a "saúde dos dentes". A III é correta porque, segundo o texto, o Brasil detém 90% do mercado mundial, o que sugere grande potencial de exploração do material pelo país. Alternativa C.

Fonte: CQA/UNIP.', '/assets/question-fg24-q004.png', 'Infográfico ''Potencialidades de uso do grafeno'': à esquerda, hexágonos ligados com ícones (globo, celular, embalagem, dente, gotas); ao lado, quadros com as aplicações transcritas no enunciado.');
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000846', '50000000-0000-0000-0023-000000000170', 'III, apenas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000847', '50000000-0000-0000-0023-000000000170', 'I e II, apenas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000848', '50000000-0000-0000-0023-000000000170', 'II e III, apenas.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000849', '50000000-0000-0000-0023-000000000170', 'I, apenas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000850', '50000000-0000-0000-0023-000000000170', 'I, II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000171', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir.

Energia solar contra a escuridão do Amazonas
Brasil gera com placas fotovoltaicas apenas 0,02% da produção total de eletricidade
Heriberto Araújo – 08 mai. 2016.

A visão romantizada da Amazônia convida a pensar num lugar idílico em que a pegada humana esteja entre as menores do planeta. Mas a vida na maior reserva natural é dura para o homem, como Daniel Everett narrou em seu clássico Don’t Sleep, There are Snakes (Não durma, há serpentes, sem tradução para o português). Comunidades inteiras vivem completamente desconectadas, e não apenas nas profundezas da selva, mas sim nas movimentadas margens dos rios — únicas vias de comunicação, num ambiente em que a eletricidade é um bem desejado, escasso e administrado a conta-gotas. “No Estado do Amazonas há mais de dois milhões de pessoas sem eletricidade de qualidade”, explica Otacílio Soares Brito, membro do Instituto de Desenvolvimento Sustentável Mamirauá. “A enorme área da floresta torna inviável a criação de uma rede de distribuição, e os povoados só conseguem produzir eletricidade das 6 às 10 da noite, com geradores a gasolina fornecidos pelo Governo. Depois dessa hora acaba tudo: luz, refrigeração e lazer”, relata do município amazônico de Tefé. O Instituto Mamirauá está desenvolvendo um projeto para fornecer eletricidade por meio de painéis solares a dezenas de comunidades amazônicas de pescadores e camponeses, com o objetivo de melhorar suas condições de vida, segundo Soares Brito. […] A revolução solar que alguns especialistas preveem para o Brasil durante a próxima década, após a implementação em 1º de março de novas regras que permitem, pela primeira vez, a geração distribuída de energia e sua ligação às redes de distribuição, trará consequências principalmente para os grandes centros urbanos. Depois de três anos de secas históricas e consequentes apagões, que evidenciaram a excessiva dependência do Brasil de seu sistema hidroelétrico, que gera cerca de 70% da eletricidade consumida, milhões de brasileiros poderão se tornar agora prosumidores, neologismo que reflete o novo paradigma sob o qual parece avançar a geração de eletricidade: o consumidor é o produtor de pelo menos uma parte de sua demanda. “Estamos diante do início de uma revolução, porque pela primeira vez a sociedade brasileira pode participar diretamente da criação de uma nova matriz energética”, diz Rodrigo Sauaia, presidente da Associação Brasileira de Energia Fotovoltaica (Absolar). […] A Absolar estima que, se fossem instalados painéis solares em todas as residências do país, a produção de energia abasteceria mais que o dobro da totalidade da demanda dos domicílios brasileiros. Os especialistas indicam que a região brasileira menos exposta à irradiação solar tem potencial para gerar pelo menos 25% mais energia que a região mais favorecida na Alemanha, país que já gera cerca de 7% de sua eletricidade com placas fotovoltaicas.
Disponível em <http://brasil.elpais.com/brasil/2016/04/29/ciencia/1461915967_041451.html>. Acesso em 10 jun. 2016 (com adaptações). Trechos omitidos estão indicados por […].

Com base na leitura, avalie as afirmativas.

I. O novo paradigma da geração de energia elétrica é o de que o próprio consumidor produza 30% da sua demanda, tornando-se proconsumidor.
II. De acordo com a estimativa da Absolar, a instalação de painéis solares em todas as residências do país faria com que a produção brasileira de energia superasse a alemã em 18%.
III. O projeto desenvolvido pelo Instituto Mamirauá tem como foco comunidades da Amazônia, onde há aproximadamente dois milhões de pessoas sem acesso à energia elétrica de qualidade.
IV. O principal problema da Amazônia é a seca, que afeta sua produção hidrelétrica e, por isso, a energia solar é uma boa alternativa.
Assinale a alternativa correta.', 9, 'Alternativa C. Somente a afirmativa III é correta: o texto informa que, na região amazônica, há mais de 2 milhões de pessoas sem energia elétrica de qualidade, e o objetivo do Instituto Mamirauá é melhorar as condições de vida dessas comunidades com painéis solares. A I é incorreta porque o texto diz que o proconsumidor produz parte da energia que consome, sem determinar porcentagem. A II é incorreta porque o texto compara o potencial de geração por irradiação solar (pelo menos 25% a mais que a região alemã mais favorecida), não a produção dos dois países. A IV é incorreta porque o texto não afirma que a seca seja o principal problema da Amazônia.

Fonte: Questão 67 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000851', '50000000-0000-0000-0023-000000000171', 'Todas as afirmativas são corretas.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000852', '50000000-0000-0000-0023-000000000171', 'Apenas as afirmativas I e II são corretas.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000853', '50000000-0000-0000-0023-000000000171', 'Apenas a afirmativa III é correta.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000854', '50000000-0000-0000-0023-000000000171', 'Apenas as afirmativas II, III e IV são corretas.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000855', '50000000-0000-0000-0023-000000000171', 'Nenhuma afirmativa é correta.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000172', '40000000-0000-0000-0023-000000000015', 'Leia o texto de Antonio Candido e avalie as afirmativas a seguir.

Em comparação a eras passadas, chegamos a um máximo de racionalidade técnica e de domínio sobre a natureza. Isso permite imaginar a possibilidade de resolver grande número de problemas materiais do homem, quem sabe inclusive o da alimentação. No entanto, a irracionalidade do comportamento é também máxima, servida frequentemente pelos mesmos meios que deveriam realizar os desígnios da racionalidade. Assim, com a energia atômica podemos ao mesmo tempo gerar força criadora e destruir a vida pela guerra; com o incrível progresso industrial aumentamos o conforto até alcançar níveis nunca sonhados, mas excluímos dele as grandes massas que condenamos à miséria.
CANDIDO, Antonio. Direito à Literatura in: Vários Escritos.

I. O autor considera irracionais as tecnologias modernas.
II. O autor destaca as contradições materiais do nosso tempo, afirmando que a racionalidade técnica não implica o fim das desigualdades sociais.
III. O autor afirma que a racionalidade técnica, com o domínio sobre a natureza, é suficiente para resolver os problemas da humanidade.
IV. O autor enaltece a evolução tecnológica, uma vez que ela melhora as condições de vida da população, possibilitando confortos nunca antes imaginados.
É correto o que se afirma somente em', 10, 'Alternativa B. Somente a afirmativa II é correta: o autor afirma que o progresso industrial aumenta o conforto de uns, mas exclui grandes massas, condenadas à miséria. A I é incorreta porque o autor considera que, ao mesmo tempo em que temos o máximo de racionalidade técnica, vivemos o máximo de irracionalidade do comportamento humano. A III é incorreta porque a racionalidade técnica permite imaginar a resolução de grandes problemas materiais, mas o autor não diz que ela seja suficiente. A IV é incorreta porque o autor não enaltece o progresso industrial e destaca que nem todos usufruem dos confortos da evolução tecnológica.

Fonte: Questão 86 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000856', '50000000-0000-0000-0023-000000000172', 'I e II.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000857', '50000000-0000-0000-0023-000000000172', 'II.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000858', '50000000-0000-0000-0023-000000000172', 'III e IV.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000859', '50000000-0000-0000-0023-000000000172', 'II e IV.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000860', '50000000-0000-0000-0023-000000000172', 'II e III.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000173', '40000000-0000-0000-0023-000000000015', 'Leia o texto a seguir, trecho de “O direito à literatura”, do professor Antonio Candido.

E aí entra o problema dos que lutam para que isso aconteça, ou seja: entra o problema dos direitos humanos. Por quê? Porque pensar em direitos humanos tem um pressuposto: reconhecer que aquilo que consideramos indispensável para nós é também indispensável para o próximo. Esta me parece a essência do problema, inclusive no plano estritamente individual, pois é necessário um grande esforço de educação e autoeducação a fim de reconhecermos sinceramente este postulado. Na verdade, a tendência mais funda é achar que os nossos direitos são mais urgentes do que os do próximo. Nesse ponto, as pessoas são frequentemente vítimas de uma curiosa obnubilação. Elas afirmam que o próximo tem direito, sem dúvida, a certos bens fundamentais, como casa, comida, instrução, saúde, coisas que ninguém bem formado admite hoje em dia que sejam privilégio de minorias, como são no Brasil. Mas será que pensam que seu semelhante pobre teria direito a ler Dostoievski ou ouvir os quartetos de Beethoven? Apesar das boas intenções no outro setor, talvez isto não lhes passe pela cabeça. E não por mal, mas somente porque quando arrolam os seus direitos não estendem todos eles ao semelhante. Ora, o esforço para incluir o semelhante no mesmo elenco de bens que reivindicamos está na base da reflexão sobre os direitos humanos.
Disponível em <http://www.escolamobile.com.br/emedio/vereda/arquivos/portugues/3cport_etc_01.pdf>. Acesso em 19 jun. 2015.

Com base na leitura, analise as asserções e assinale a alternativa correta.

I. As pessoas que reconhecem os direitos humanos à saúde, à moradia e à alimentação também estendem aos mais pobres o direito à arte.
PORQUE
II. O reconhecimento de que os bens indispensáveis para nós são também necessários aos outros é fundamental para a discussão dos direitos humanos.', 11, 'Alternativa C. A asserção I é falsa: o autor afirma que mesmo pessoas que reconhecem os direitos humanos à saúde, à educação e à moradia não veem como necessidade básica o acesso à arte e à literatura. A asserção II é verdadeira: de acordo com o texto, reconhecer que nossas necessidades não são maiores nem mais urgentes do que as dos outros é pressuposto básico para a discussão dos direitos humanos.

Fonte: Questão 96 – CQA/UNIP.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000861', '50000000-0000-0000-0023-000000000173', 'As asserções I e II são verdadeiras, e a segunda justifica a primeira.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000862', '50000000-0000-0000-0023-000000000173', 'As asserções I e II são verdadeiras, e a segunda não justifica a primeira.', false, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000863', '50000000-0000-0000-0023-000000000173', 'A asserção I é falsa, e a II é verdadeira.', true, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000864', '50000000-0000-0000-0023-000000000173', 'A asserção I é verdadeira, e a II é falsa.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000865', '50000000-0000-0000-0023-000000000173', 'As asserções I e II são falsas.', false, 5);
INSERT INTO questions(id, assessment_id, prompt, position, explanation, image_path, image_alt) VALUES ('50000000-0000-0000-0023-000000000174', '40000000-0000-0000-0023-000000000015', '(Enade 2011). A definição de desenvolvimento sustentável mais usualmente utilizada é a que procura atender às necessidades atuais sem comprometer a capacidade das gerações futuras. O mundo assiste a um questionamento crescente de paradigmas estabelecidos na economia e também na cultura política. A crise ambiental no planeta, quando traduzida na mudança climática, é uma ameaça real ao pleno desenvolvimento das potencialidades dos países. O Brasil está em uma posição privilegiada para enfrentar os enormes desafios que se acumulam. Abriga elementos fundamentais para o desenvolvimento: parte significativa da biodiversidade e da água doce existentes no planeta; grande extensão de terras cultiváveis; diversidade étnica e cultural e rica variedade de reservas naturais. O campo do desenvolvimento sustentável pode ser conceitualmente dividido em três componentes: sustentabilidade ambiental, sustentabilidade econômica e sustentabilidade sociopolítica.

Nesse contexto, o desenvolvimento sustentável pressupõe', 12, 'Alternativa B. O desenvolvimento sustentável, considerado em um contexto de mudanças de paradigmas, requer a inclusão de novas variáveis e a atualização de critérios e instrumentos avaliativos. A é incorreta porque o texto não se refere à desaceleração do desenvolvimento econômico e político; C, porque o texto não afirma que os recursos naturais são ilimitados; D, porque o texto não afirma que o desenvolvimento sustentável gera estagnação econômica e tecnológica; E, porque o texto não coloca a distribuição homogênea das reservas naturais como requisito.

Fonte: Questão 101 – Enade 2011.', NULL, NULL);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000866', '50000000-0000-0000-0023-000000000174', 'a preservação do equilíbrio global e do valor das reservas de capital natural, o que não justifica a desaceleração do desenvolvimento econômico e político de uma sociedade.', false, 1);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000867', '50000000-0000-0000-0023-000000000174', 'a redefinição de critérios e instrumentos de avaliação de custo-benefício que reflitam os efeitos socioeconômicos e os valores reais do consumo e da preservação.', true, 2);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000868', '50000000-0000-0000-0023-000000000174', 'o reconhecimento de que, apesar de os recursos naturais serem ilimitados, deve ser traçado um novo modelo de desenvolvimento econômico para a humanidade.', false, 3);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000869', '50000000-0000-0000-0023-000000000174', 'a redução do consumo das reservas naturais com a consequente estagnação do desenvolvimento econômico e tecnológico.', false, 4);
INSERT INTO question_options(id, question_id, text, is_correct, position) VALUES ('60000000-0000-0000-0023-000000000870', '50000000-0000-0000-0023-000000000174', 'a distribuição homogênea das reservas naturais entre as nações e as regiões em nível global e regional.', false, 5);

INSERT INTO schema_versions(version) VALUES (23);
COMMIT;
