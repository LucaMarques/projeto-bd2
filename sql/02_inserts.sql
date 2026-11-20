-- Povoamento de tabelas

Insert into Usuario(nome_usuario, email_usuario, senha_usuario) VALUES
	('Mariana Farias', 'marianafariasb@gmail.com', 'teste123'),
    ('Lucas Lopes', 'lucaslopes@gmail.com', 'teste124'),
    ('Ana Silva', 'anasilva@gmail.com', 'teste125'),
    ('Pedro Santos', 'pedrosantos@gmail.com', 'teste126'),
    ('Julia Costa', 'juliacosta@gmail.com', 'teste127'),
    ('Carlos Oliveira', 'carlosoliveira@gmail.com', 'teste128'),
    ('Beatriz Lima', 'beatrizlima@gmail.com', 'teste129'),
    ('Rafael Souza', 'rafaelsouza@gmail.com', 'teste130'),
    ('Gabriel Alves', 'gabrielalves@gmail.com', 'teste131'),
    ('Larissa Martins', 'larissamartins@gmail.com', 'teste132');


Insert into Telefone(telefone, codigo_usuario) VALUES
	('83999990001', 1),
    ('83999990002', 1),
    ('83999990003', 2),
    ('83999990004', 3),
    ('83999990005', 4),
    ('83999990006', 5),
    ('83999990007', 6),
    ('83999990008', 7),
    ('83999990009', 8),
    ('83999990010', 9),
    ('83999990011', 10);

Insert into Competicao(nome_competicao, limite_registro_retroativo, data_inicio, data_fim, regras_penalidade, codigo_usuario) VALUES
	('Desafio 30 Dias de Leitura', 2, '2026-07-01', '2026-07-30', 5, 1),
    ('Vida Saudável', 1, '2026-08-01', '2026-08-31', 10, 2),
    ('Rotina Produtiva', 3, '2026-09-01', '2026-09-30', 5, 3),
    ('Desafio Sem Açúcar', 1, '2026-10-01', '2026-10-21', 15, 4),
    ('Foco nos Estudos', 2, '2026-11-01', '2026-11-30', 8, 5);

INSERT INTO Participacao(codigo_usuario, codigo_competicao, status_de_participacao, data_entrada) VALUES
    -- Usuários da competição 1
	(1, 1, TRUE,  '2026-07-01'),
    (2, 1, TRUE,  '2026-07-01'),
    (3, 1, TRUE,  '2026-07-02'),
    (4, 1, FALSE, '2026-07-03'),
	
	 -- Usuários da competição 2
    (2, 2, TRUE,  '2026-08-01'),
    (4, 2, TRUE,  '2026-08-01'),
    (5, 2, TRUE,  '2026-08-02'),
    (6, 2, TRUE,  '2026-08-03'),
	
 	-- Usuários da competição 3
    (3, 3, TRUE,  '2026-09-01'),
    (6, 3, TRUE,  '2026-09-02'),
    (7, 3, TRUE,  '2026-09-03'),
    (8, 3, TRUE,  '2026-09-04'),
	
	-- Usuários da competição 4
    (4, 4, TRUE,  '2026-10-01'),
    (8, 4, TRUE,  '2026-10-01'),
    (9, 4, TRUE,  '2026-10-02'),
	
	-- Usuários da competição 5
    (5, 5, TRUE,  '2026-11-01'),
    (7, 5, TRUE,  '2026-11-01'),
    (9, 5, TRUE,  '2026-11-02'),
    (10, 5, TRUE, '2026-11-03');

Insert into Notificacao(descricao_notificacao, codigo_competicao) VALUES
	-- Notificação da competição 1
	('A competição começará em breve', 1),
	('Não esqueça de registrar seu progresso diário.', 1),
    ('A competição será encerrada amanhã.', 1),
	
	-- Notificação da competição 2
    ('O desafio Vida Saudável foi iniciado.', 2),
    ('Registre os hábitos realizados hoje.', 2),
    ('Você está na metade do desafio Vida Saudável.', 2),
	
	-- Notificação da competição 3
    ('A competição Rotina Produtiva começará amanhã.', 3),
    ('Confira as tarefas pendentes da sua rotina.', 3),
	
	-- Notificação da competição 4
    ('O desafio Sem Açúcar foi iniciado.', 4),
    ('Evite alimentos com açúcar durante o desafio.', 4),
	
	-- Notificação da competição 5
    ('A competição Foco nos Estudos foi iniciada.', 5),
    ('Registre suas horas de estudo diariamente.', 5);

Insert into Recebimento(codigo_notificacao, codigo_usuario, data_criacao) VALUES
	 -- Notificações da competição 1
    (1, 1, '2026-06-28'),
    (1, 2, '2026-06-28'),
    (1, 3, '2026-06-28'),
    (1, 4, '2026-06-28'),
    (2, 1, '2026-07-05'),
    (2, 2, '2026-07-05'),
    (2, 3, '2026-07-05'),
    (2, 4, '2026-07-05'),
    (3, 1, '2026-07-29'),
    (3, 2, '2026-07-29'),
    (3, 3, '2026-07-29'),
    (3, 4, '2026-07-29'),

    -- Notificações da competição 2
    (4, 2, '2026-08-01'),
    (4, 4, '2026-08-01'),
    (4, 5, '2026-08-01'),
    (4, 6, '2026-08-01'),
    (5, 2, '2026-08-10'),
    (5, 4, '2026-08-10'),
    (5, 5, '2026-08-10'),
    (5, 6, '2026-08-10'),
    (6, 2, '2026-08-15'),
    (6, 4, '2026-08-15'),
    (6, 5, '2026-08-15'),
    (6, 6, '2026-08-15'),

    -- Notificações da competição 3
    (7, 3, '2026-08-31'),
    (7, 6, '2026-08-31'),
    (7, 7, '2026-08-31'),
    (7, 8, '2026-08-31'),
    (8, 3, '2026-09-10'),
    (8, 6, '2026-09-10'),
    (8, 7, '2026-09-10'),
    (8, 8, '2026-09-10'),

    -- Notificações da competição 4
    (9, 4, '2026-10-01'),
    (9, 8, '2026-10-01'),
    (9, 9, '2026-10-01'),
    (10, 4, '2026-10-08'),
    (10, 8, '2026-10-08'),
    (10, 9, '2026-10-08'),

    -- Notificações da competição 5
    (11, 5, '2026-11-01'),
    (11, 7, '2026-11-01'),
    (11, 9, '2026-11-01'),
    (11, 10, '2026-11-01'),
    (12, 5, '2026-11-10'),
    (12, 7, '2026-11-10'),
    (12, 9, '2026-11-10'),
    (12, 10, '2026-11-10');

Insert into Habito(nome_habito, descricao_habito, codigo_competicao) VALUES
    -- Competição 1: leitura
    ('Ler livro de ficção', 'Realizar a leitura de um livro de ficção durante a semana.', 1),
    ('Ler livro técnico', 'Realizar a leitura de um livro técnico ou de programação.', 1),
    ('Ler romance', 'Realizar a leitura de um romance durante a semana.', 1),
    ('Ler livro de fantasia', 'Realizar a leitura de um livro de fantasia durante a semana.', 1),
	
    -- Competição 2: vida saudável
    ('Beber água', 'Consumir pelo menos dois litros de água diariamente.', 2),
    ('Dormir cedo', 'Dormir antes das vinte e três horas.', 2),
    ('Caminhada diária', 'Realizar uma caminhada leve durante o dia.', 2),
    ('Treino de musculação', 'Realizar treino de força durante o dia.', 2),
    ('Alongamento matinal', 'Fazer alongamento ao acordar.', 2),

    -- Competição 3: produtividade
    ('Evitar redes sociais', 'Evitar redes sociais durante o horário de trabalho ou estudo.', 3),
    ('Concluir tarefas prioritárias', 'Concluir as principais tarefas definidas para o dia.', 3),

    -- Competição 4: sem açúcar
    ('Não consumir refrigerante', 'Não consumir refrigerantes durante o desafio.', 4),
    ('Não consumir doces', 'Evitar o consumo de doces.', 4),

    -- Competição 5: estudos
    ('Estudar diariamente', 'Estudar pelo menos duas horas por dia.', 5),
    ('Resolver exercícios da disciplina', 'Resolver exercícios práticos da matéria.', 5),
    ('Revisar anotações', 'Revisar as anotações feitas durante o estudo.', 5);

Insert into Leitura(codigo_habito, nome_livro, horas_lidas) VALUES 
	(1, 'Percy Jackson: O ladrão de raios', 4.0),
	(2, 'Código Limpo', 3.2),
	(3, 'A culpa é das estrelas', 1.3),
	(4, 'Harry Potter e a pedra filosofal', 5.1);

Insert into Categoria_exercicio(nome_categoria, descricao_categoria) VALUES
    ('Cardio', 'Exercícios voltados ao condicionamento cardiovascular.'),
    ('Musculação', 'Exercícios de força e resistência muscular.'),
    ('Alongamento', 'Exercícios de flexibilidade e mobilidade.'),
    ('Esportes', 'Atividades esportivas em geral.');

Insert into Exercicio(codigo_habito, horas_exercitadas) VALUES
    (7, 1.0),
    (8, 1.5),
    (9, 0.5);

Insert into Classificacao_exercicio(codigo_habito, codigo_categoria) VALUES
    (7, 1),
    (8, 2),
    (9, 3);

Insert into Controle_diario(data, status, registro_retroativo, descricao_comprovacao, imagem_comprovacao, qtd_habitos_cumpridos, pontos_participante, codigo_usuario, codigo_competicao) VALUES
    -- Competição 1
    ('2026-07-02', TRUE, FALSE, 'Leitura registrada no primeiro dia.', NULL, 3, 30, 1, 1),
    ('2026-07-02', TRUE, FALSE, 'Leitura parcial realizada.', NULL, 2, 20, 2, 1),
    ('2026-07-03', TRUE, TRUE, 'Registro feito no dia seguinte.', 'comprovantes/leitura_ana.jpg', 1, 10, 3, 1),

    -- Competição 2
    ('2026-08-02', TRUE, FALSE, 'Hábitos saudáveis cumpridos.', 'comprovantes/vida_saudavel_lucas.jpg', 4, 40, 2, 2),
    ('2026-08-02', TRUE, FALSE, 'Caminhada feita pela manhã.', NULL, 2, 20, 4, 2),
    ('2026-08-03', TRUE, TRUE, 'Registro retroativo por esquecimento.', NULL, 1, 10, 5, 2),
    ('2026-08-03', FALSE, FALSE, 'Dia inválido por ausência de comprovação.', NULL, 0, 0, 6, 2),

    -- Competição 3
    ('2026-09-02', TRUE, FALSE, 'Tarefas principais concluídas.', NULL, 2, 20, 3, 3),
    ('2026-09-02', TRUE, FALSE, 'Redes sociais evitadas durante o estudo.', NULL, 1, 10, 6, 3),

    -- Competição 4
    ('2026-10-02', TRUE, FALSE, 'Não consumi refrigerante nem doces.', 'comprovantes/sem_acucar_pedro.jpg', 2, 20, 4, 4),
    ('2026-10-03', TRUE, FALSE, 'Consumi doce no período da tarde.', NULL, 1, 10, 8, 4),

    -- Competição 5
    ('2026-11-02', TRUE, FALSE, 'Estudo diário cumprido.', NULL, 1, 10, 5, 5),
    ('2026-11-03', TRUE, FALSE, 'Estudo e exercícios revisados.', 'comprovantes/estudos_beatriz.jpg', 2, 20, 7, 5),
    ('2026-11-04', TRUE, TRUE, 'Não consegui por problema pessoal.', NULL, 0, 0, 10, 5);

Insert into Execucao_habito(codigo_habito, codigo_controle_diario, habito_foi_realizado) VALUES
    -- Controle 1
    (1, 1, TRUE),
    (2, 1, TRUE),
    (3, 1, FALSE),
    (4, 1, TRUE),

    -- Controle 2
    (1, 2, TRUE),
    (2, 2, TRUE),
    (3, 2, FALSE),
    (4, 2, FALSE),

    -- Controle 3
    (1, 3, TRUE),
    (2, 3, FALSE),
    (3, 3, FALSE),
    (4, 3, FALSE),

    -- Controle 4
    (5, 4, TRUE),
    (6, 4, TRUE),
    (7, 4, TRUE),
    (8, 4, FALSE),
    (9, 4, TRUE),

    -- Controle 5
    (5, 5, TRUE),
    (6, 5, FALSE),
    (7, 5, TRUE),
    (8, 5, FALSE),
    (9, 5, FALSE),

    -- Controle 6
    (5, 6, TRUE),
    (6, 6, FALSE),
    (7, 6, FALSE),

    -- Controle 7
    (5, 7, FALSE),
    (6, 7, FALSE),
    (7, 7, FALSE),

    -- Controle 8
    (10, 8, TRUE),
    (11, 8, TRUE),

    -- Controle 9
    (10, 9, TRUE),
    (11, 9, FALSE),

    -- Controle 10
    (12, 10, TRUE),
    (13, 10, TRUE),

    -- Controle 11
    (12, 11, TRUE),
    (13, 11, FALSE),

    -- Controle 12
    (14, 12, TRUE),

    -- Controle 13
    (14, 13, TRUE),
    (15, 13, TRUE),

    -- Controle 14
    (14, 14, FALSE),
    (15, 14, FALSE);

Insert into Justificativa(descricao_justificativa, codigo_controle_diario) VALUES
    ('Internet caiu', 3),
    ('Esqueci de registrar', 6),
    ('Problema pessoal', 14);

Insert into Falha(qtd_habitos_nao_realizados, pontos_perdidos, codigo_controle_diario, data_falha) VALUES
    (1, 10, 1, '2026-07-02'),
    (2, 20, 2, '2026-07-02'),
    (3, 30, 3, '2026-07-03'),
    (1, 10, 4, '2026-08-02'),
    (3, 30, 5, '2026-08-02'),
    (2, 20, 6, '2026-08-03'),
    (3, 30, 7, '2026-08-03'),
    (1, 10, 9, '2026-09-02'),
    (1, 10, 11, '2026-10-03'),
    (2, 20, 14, '2026-11-04');
    
Insert into Penalidade(nome_penalidade, descricao_penalidade) VALUES
    ('Perda de pontos', 'Usuário perde pontos na classificação da competição.'),
    ('Tarefa extra', 'Usuário deve realizar uma tarefa extra como compensação.'),
    ('Aviso preventivo de perda de pontos', 'Usuário recebe alerta que a proxima falha resultará em perda de pontos.');
    
Insert into Sancao(codigo_penalidade, codigo_falha) VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (1, 5),
    (2, 6),
    (3, 7),
    (1, 10);

Update Usuario
Set nome_usuario = 'Mariana Oliveira'
Where codigo_usuario = 1;

Update Competicao
Set limite_registro_retroativo = 5
Where codigo_competicao = 1;

Update Participacao
Set status_de_participacao = FALSE
Where codigo_usuario = 2 and codigo_competicao = 1;

Update Habito
Set descricao_habito = 'Realizar leitura durante 30 minutos diariamente'
Where codigo_habito = 1;

Delete from Telefone
Where codigo_telefone = 3;

Delete from Categoria_exercicio
Where codigo_categoria = 4;

Delete from Justificativa
Where codigo_justificativa = 2;