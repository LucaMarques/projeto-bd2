-- Projeto de Sistemas de controle de hábitos

-- Criação de tabelas do projeto com constraints(pk, fk, null, unique, check)
Create table Usuario(
		codigo_usuario SERIAL NOT NULL,
		nome_usuario VARCHAR(50) NOT NULL,
		email_usuario VARCHAR(50) NOT NULL,
		senha_usuario VARCHAR(60) NOT NULL,
		CONSTRAINT pk_usuario PRIMARY KEY(codigo_usuario),
		CONSTRAINT uq_usuario_email UNIQUE(email_usuario)
);

Create table Telefone(
		codigo_telefone SERIAL NOT NULL,
		telefone VARCHAR(15) NOT NULL,
		codigo_usuario INTEGER NOT NULL,
		CONSTRAINT pk_telefone PRIMARY KEY(codigo_telefone),
		CONSTRAINT fk_telefone_usuario FOREIGN KEY(codigo_usuario) REFERENCES usuario,
		CONSTRAINT uq_telefone_numero UNIQUE(telefone),
        CONSTRAINT ck_telefone_tamanho CHECK (char_length(telefone) BETWEEN 10 AND 15)
);

Create table Competicao(
		codigo_competicao SERIAL NOT NULL,
		nome_competicao VARCHAR(50) NOT NULL,
		limite_registro_retroativo INTEGER NOT NULL,
		data_inicio DATE NOT NULL,
		data_fim DATE NOT NULL, 
		regras_penalidade INTEGER NOT NULL,
		codigo_usuario INTEGER NOT NULL,
		CONSTRAINT pk_competicao PRIMARY KEY(codigo_competicao),
		CONSTRAINT fk_competicao_usuario FOREIGN KEY(codigo_usuario) REFERENCES usuario,
		CONSTRAINT ck_competicao_datas CHECK (data_fim > data_inicio),
		CONSTRAINT ck_competicao_regras_penalidades CHECK (regras_penalidade >= 0),
		CONSTRAINT ck_competicao_registro_retroativo CHECK (limite_registro_retroativo >= 0)
);

Create table Participacao(
		codigo_usuario INTEGER NOT NULL,
		codigo_competicao INTEGER NOT NULL,
		status_de_participacao BOOLEAN NOT NULL,
		data_entrada DATE NOT NULL,
		CONSTRAINT pk_participacao PRIMARY KEY(codigo_usuario, codigo_competicao),
		CONSTRAINT fk_participacao_usuario FOREIGN KEY(codigo_usuario) REFERENCES usuario,
		CONSTRAINT fk_participacao_competicao FOREIGN KEY(codigo_competicao) REFERENCES competicao
);

Create table Notificacao(
		codigo_notificacao SERIAL NOT NULL, 
		descricao_notificacao VARCHAR(100) NOT NULL, 
		codigo_competicao INTEGER NOT NULL,
		CONSTRAINT pk_notificacao PRIMARY KEY(codigo_notificacao),
		CONSTRAINT fk_notificacao_competicao FOREIGN KEY(codigo_competicao) REFERENCES competicao
);

Create table Recebimento(
		codigo_notificacao INTEGER NOT NULL,
		codigo_usuario INTEGER NOT NULL, 
		data_criacao DATE NOT NULL,
		CONSTRAINT pk_recebimento PRIMARY KEY(codigo_notificacao, codigo_usuario),
		CONSTRAINT fk_recebimento_notificacao FOREIGN KEY(codigo_notificacao) REFERENCES notificacao,
		CONSTRAINT fk_recebimento_usuario FOREIGN KEY(codigo_usuario) REFERENCES usuario
);

Create table Habito(
		codigo_habito SERIAL NOT NULL,
		nome_habito VARCHAR(50) NOT NULL, 
		descricao_habito VARCHAR(100) NOT NULL,
		codigo_competicao INTEGER NOT NULL, 
		CONSTRAINT pk_habito PRIMARY KEY(codigo_habito),
		CONSTRAINT fk_habito_competicao FOREIGN KEY(codigo_competicao) REFERENCES competicao,
		CONSTRAINT uq_habito_nome_competicao UNIQUE(nome_habito, codigo_competicao)
);

Create table Leitura(
		codigo_habito INTEGER NOT NULL,
		nome_livro VARCHAR(50) NOT NULL, 
		horas_lidas REAL NOT NULL,
		CONSTRAINT pk_leitura PRIMARY KEY(codigo_habito),
		CONSTRAINT fk_leitura_habito FOREIGN KEY(codigo_habito) REFERENCES Habito(codigo_habito),
		CONSTRAINT ck_leitura_horas_lidas CHECK (horas_lidas >= 0)
);

Create table Categoria_exercicio(
		codigo_categoria SERIAL NOT NULL,
		nome_categoria VARCHAR(50) NOT NULL,
		descricao_categoria VARCHAR(100),
		CONSTRAINT pk_categoria_exercicio PRIMARY KEY(codigo_categoria),
		CONSTRAINT uq_categoria_exercicio_nome UNIQUE(nome_categoria)
);

Create table Exercicio(
		codigo_habito INTEGER NOT NULL,
		horas_exercitadas REAL NOT NULL,
		CONSTRAINT pk_exercicio PRIMARY KEY(codigo_habito),
		CONSTRAINT fk_exercicio_habito FOREIGN KEY(codigo_habito) REFERENCES Habito(codigo_habito),
		CONSTRAINT ck_exercicio_horas CHECK (horas_exercitadas >= 0)
);

Create table Classificacao_exercicio(
		codigo_habito INTEGER NOT NULL,
		codigo_categoria INTEGER NOT NULL,
		CONSTRAINT pk_classificacao_exercicio PRIMARY KEY(codigo_habito, codigo_categoria),
		CONSTRAINT fk_classificacao_exercicio_habito FOREIGN KEY(codigo_habito) REFERENCES Exercicio(codigo_habito),
		CONSTRAINT fk_classificacao_exercicio_categoria FOREIGN KEY(codigo_categoria) REFERENCES Categoria_exercicio(codigo_categoria)
);

Create table Controle_diario(
		codigo_controle_diario SERIAL NOT NULL,
		data DATE NOT NULL,
		status BOOLEAN NOT NULL,
		registro_retroativo BOOLEAN NOT NULL,
		descricao_comprovacao VARCHAR(100) NOT NULL,
		imagem_comprovacao VARCHAR(255),
		qtd_habitos_cumpridos INTEGER NOT NULL,
		pontos_participante INTEGER NOT NULL,
		codigo_usuario INTEGER NOT NULL,
		codigo_competicao INTEGER NOT NULL,
		CONSTRAINT pk_controle_diario PRIMARY KEY(codigo_controle_diario),
		CONSTRAINT fk_controle_diario_participacao FOREIGN KEY(codigo_usuario, codigo_competicao) REFERENCES Participacao(codigo_usuario, codigo_competicao),
		CONSTRAINT uq_controle_usuario_competicao_data UNIQUE(codigo_usuario, codigo_competicao, data),
		CONSTRAINT ck_controle_qtd_habitos CHECK (qtd_habitos_cumpridos >= 0),
		CONSTRAINT ck_controle_pontos CHECK (pontos_participante >= 0)
);

Create table Execucao_habito(
		codigo_habito INTEGER NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		habito_foi_realizado BOOLEAN NOT NULL,
		CONSTRAINT pk_execucao_habito PRIMARY KEY(codigo_habito, codigo_controle_diario),
		CONSTRAINT fk_execucao_habito_habito FOREIGN KEY(codigo_habito) REFERENCES Habito(codigo_habito),
		CONSTRAINT fk_execucao_habito_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario)
);

Create table Justificativa(
		codigo_justificativa SERIAL NOT NULL,
		descricao_justificativa VARCHAR(100) NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		CONSTRAINT pk_justificativa PRIMARY KEY(codigo_justificativa),
		CONSTRAINT uq_justificativa_controle UNIQUE(codigo_controle_diario),
		CONSTRAINT fk_justificativa_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario)
);

Create table Falha(
		codigo_falha SERIAL NOT NULL,
		qtd_habitos_nao_realizados INTEGER NOT NULL,
		pontos_perdidos INTEGER NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		data_falha DATE NOT NULL,
		CONSTRAINT pk_falha PRIMARY KEY(codigo_falha),
		CONSTRAINT uq_falha_controle UNIQUE(codigo_controle_diario),
		CONSTRAINT fk_falha_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario),
		CONSTRAINT ck_falha_qtd CHECK (qtd_habitos_nao_realizados > 0),
		CONSTRAINT ck_falha_pontos CHECK (pontos_perdidos >= 0)
);

Create table Penalidade(
		codigo_penalidade SERIAL NOT NULL,
		nome_penalidade VARCHAR(50) NOT NULL,
		descricao_penalidade VARCHAR(100) NOT NULL,
		CONSTRAINT pk_penalidade PRIMARY KEY(codigo_penalidade),
		CONSTRAINT uq_penalidade_nome UNIQUE(nome_penalidade)
);

Create table Sancao(
		codigo_penalidade INTEGER NOT NULL,
		codigo_falha INTEGER NOT NULL,
		CONSTRAINT pk_sancao PRIMARY KEY(codigo_penalidade, codigo_falha),
		CONSTRAINT fk_sancao_penalidade FOREIGN KEY(codigo_penalidade) REFERENCES Penalidade(codigo_penalidade),
		CONSTRAINT fk_sancao_falha FOREIGN KEY(codigo_falha) REFERENCES Falha(codigo_falha)
);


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
	('Foco nos Estudos', 2, '2026-11-01', '2026-12-03', 8, 5);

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

-- (Atualiza o nome da participante de código 1.)
-- Updates
Update Usuario
Set nome_usuario = 'Mariana Oliveira'
Where codigo_usuario = 1;

-- (Amplia para cinco dias o prazo de registro retroativo da competição 1.)
Update Competicao
Set limite_registro_retroativo = 5
Where codigo_competicao = 1;

-- (Desativa a participação do usuário 2 na competição 1, preservando seu histórico.)
Update Participacao
Set status_de_participacao = FALSE
Where codigo_usuario = 2 and codigo_competicao = 1;

-- (Define a meta diária de leitura do hábito 1.)
Update Habito
Set descricao_habito = 'Realizar leitura durante 30 minutos diariamente'
Where codigo_habito = 1;

-- (Exclui o telefone de código 3 sem remover o usuário.)
-- Deletes
Delete from Telefone
Where codigo_telefone = 3;

-- (Exclui a categoria de exercício de código 4.)
Delete from Categoria_exercicio
Where codigo_categoria = 4;

-- (Exclui a justificativa de código 2 sem apagar o controle diário.)
Delete from Justificativa
Where codigo_justificativa = 2;

-- (Confere os dados das tabelas após as inserções, atualizações e exclusões.)
Select * from Usuario;
Select * from Telefone;
Select * from Competicao;
Select * from Participacao;
Select * from Recebimento;
Select * from Notificacao;
Select * from Habito;
select * from Leitura;
select * from Categoria_exercicio;
Select * from Exercicio;
Select * from Classificacao_exercicio;
Select * from Controle_diario;
Select * from Execucao_habito;
Select * from Justificativa;
Select * from Falha;
Select * from Penalidade;
Select * from Sancao;

-- Letra a - iii
-- (Lista o nome dos usuários e a descrição das notificações que eles receberam entre '31/08/2026' e '31/10/2026')
Select u.nome_usuario, n.descricao_notificacao
From usuario u join recebimento r on u.codigo_usuario = r.codigo_usuario
			   join notificacao n on r.codigo_notificacao = n.codigo_notificacao
Where r.data_criacao between '2026-08-31' AND '2026-10-31';

-- (Lista os nomes dos participantes ativos, as competições às quais estão vinculados e suas respectivas datas de entrada.)
Select u.nome_usuario, c.nome_competicao, p.data_entrada
From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
			   join competicao c on p.codigo_competicao = c.codigo_competicao
Where p.status_de_participacao = TRUE;

-- (Lista os controles diários registrados retroativamente, apresentando o usuário, a competição, a data e a comprovação.)
Select u.nome_usuario AS "Usuário", c.nome_competicao AS "Competição", cd.data AS "Data informada", cd.descricao_comprovacao AS "Comprovação"
From Usuario u Join Controle_diario cd On u.codigo_usuario = cd.codigo_usuario
               Join Competicao c On cd.codigo_competicao = c.codigo_competicao
Where cd.registro_retroativo = TRUE;

-- (Lista os hábitos que nunca foram executados em nenhum controle diário)
Select h.nome_habito AS "Hábito nunca realizado"
From habito h left outer join execucao_habito eh on eh.codigo_habito = h.codigo_habito
                                             and eh.habito_foi_realizado = TRUE
Where eh.codigo_habito IS NULL;

-- (Lista os participantes e a quantidade de controles diários em cada competição, incluindo quem ainda não registrou atividades) 
Select u.nome_usuario AS "Usuário", c.nome_competicao AS "Competição", COUNT(cd.codigo_controle_diario) AS "Quantidade de registros"
From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
               join competicao c on p.codigo_competicao = c.codigo_competicao
               left outer join controle_diario cd on cd.codigo_usuario = p.codigo_usuario
                                                   and cd.codigo_competicao = p.codigo_competicao
Group by u.codigo_usuario, u.nome_usuario, c.codigo_competicao, c.nome_competicao
Order by c.codigo_competicao, u.nome_usuario;

-- (Calcula o total de horas exercitadas agrupado por categoria de exercício que possui um total superior a 10 horas)
Select ce.nome_categoria AS "Categoria de exercício", SUM(e.horas_exercitadas) AS "Total de horas dos exercícios"
From categoria_exercicio ce join classificacao_exercicio c on ce.codigo_categoria = c.codigo_categoria
			   join exercicio e on e.codigo_habito = c.codigo_habito
Group by ce.codigo_categoria, ce.nome_categoria
Having SUM(e.horas_exercitadas) > 10
Order by SUM(e.horas_exercitadas) DESC;

-- (Lista os usuários que mais perderam mais de 5 pontos por falhas acumuladas, apresentando total de falhas e o total de pontos perdidos.)
Select u.nome_usuario, COUNT(f.codigo_falha) AS "Total falhas", SUM(f.pontos_perdidos) AS "Total de pontos perdidos"
From usuario u join controle_diario c on u.codigo_usuario = c.codigo_usuario
			   join falha f on f.codigo_controle_diario = c.codigo_controle_diario
Group by u.codigo_usuario, u.nome_usuario
Having SUM(f.pontos_perdidos) > 5
Order by u.codigo_usuario, u.nome_usuario;

-- (Une usuários participantes da competição 1 com usuários criadores de competições.)
Select u.nome_usuario AS "Usuário"
From Usuario u Join Participacao p On u.codigo_usuario = p.codigo_usuario
Where p.codigo_competicao = 1
Union
Select u.nome_usuario AS "Usuário"
From Usuario u Join Competicao c On u.codigo_usuario = c.codigo_usuario
Order by "Usuário";

-- (Consulta os nomes dos usuários que possuem registros diários com pontuação superior à média da competição.)
Select u.nome_usuario
From usuario u
Where u.codigo_usuario in (
		Select cd.codigo_usuario
		From controle_diario cd
		Where cd.pontos_participante > (
			Select AVG(cd2.pontos_participante)
			From controle_diario cd2
			Where cd2.codigo_competicao = cd.codigo_competicao
	)
);

-- (Lista os usuários que possuem pelo menos uma falha registrada em alguma competição, usando subconsulta não correlacionada)
Select u.nome_usuario AS "Usuário", u.email_usuario AS "Email"
From usuario u
Where u.codigo_usuario in (
        Select cd.codigo_usuario
        From controle_diario cd join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
)
Order by u.nome_usuario;

-- (Consulta a quantidade de hábitos de exercício por categoria)
WITH total_exercicios AS (
	Select codigo_categoria, COUNT(codigo_habito) AS quantidade
	From classificacao_exercicio
	Group by codigo_categoria
)
Select ce.nome_categoria, t.quantidade
From categoria_exercicio ce join total_exercicios t on ce.codigo_categoria = t.codigo_categoria
Order by t.quantidade desc;

-- (Calcula as quantidades de realizações e não realizações e o percentual de cumprimento de cada hábito entre as execuções registradas)
WITH resumo_habitos AS (
    Select codigo_habito, COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    From execucao_habito
    Group by codigo_habito
)
Select c.nome_competicao AS "Competição", h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
From habito h join competicao c on c.codigo_competicao = h.codigo_competicao
              left outer join resumo_habitos r on r.codigo_habito = h.codigo_habito
Order by c.codigo_competicao, h.nome_habito;

-- Letra B
/*
Lista os hábitos que nunca foram realizados em nenhum controle diário.
A consulta original utiliza LEFT OUTER JOIN para identificar hábitos sem registros de realização. 
Na reescrita, utiliza-se not exists para verificar se não existe nenhum registro de execução com o hábito marcado como realizado (TRUE). 
Dessa forma utilizando not exists, a consulta mantém o mesmo resultado, 
utilizando uma estratégia SQL diferente e tornando a verificação mais direta.
*/
Select h.nome_habito as "Hábito nunca realizado"
From habito h
Where not exists (
    Select h.nome_habito 
    From execucao_habito eh
    Where eh.codigo_habito = h.codigo_habito and eh.habito_foi_realizado = True
);

-- Reescrita da consulta de usuários com falhas (2.a.iii).
-- A original usa IN. EXISTS verifica se há uma falha em algum controle do usuário,
-- sem repetir o usuário quando ele tem mais de uma falha.
Select u.nome_usuario AS "Usuário", u.email_usuario AS "Email"
From usuario u
Where exists (
    Select 1
    From controle_diario cd
    Join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
    Where cd.codigo_usuario = u.codigo_usuario
)
Order by u.nome_usuario;

-- Letra c

-- Facilita a busca das notificações recebidas por determinado usuário e pode auxiliar nas junções com a tabela usuario.
Create index idx_recebimento_usuario on recebimento(codigo_usuario);

-- Facilita a busca das notificações recebidas em determinado intervalo de datas, auxiliando na filtragem da consulta 1.
Create index idx_recebimento_data on recebimento(data_criacao);

-- Facilita a busca dos hábitos vinculados a determinada competição.
Create index idx_habito_competicao on habito(codigo_competicao);

-- Auxilia no acesso às colunas utilizadas no agrupamento e no cálculo da quantidade de hábitos realizados e não realizados.
Create index idx_execucao_habito_realizado on execucao_habito(codigo_habito, habito_foi_realizado);

-- Facilita o cálculo da média de pontuação dos registros diários de uma competição. O índice composto utiliza o código da
-- competição como filtro e disponibiliza os pontos utilizados no cálculo da média.
Create index idx_controle_competicao_pontos on controle_diario(codigo_competicao, pontos_participante);

-- Facilita a busca das execuções associadas a determinado controle diário, pois a chave primária composta começa
-- pela coluna codigo_habito.
Create index idx_execucao_controle on execucao_habito(codigo_controle_diario);

-- letra c
/*
Antes da criação dos índices, o PostgreSQL utilizou Hash Join para relacionar as tabelas e Seq Scan para percorrer os registros,
apresentando custo estimado de 191.23..2346.05 e tempo de execução de 10,316 ms.
Após a criação do índice idx_recebimento_data, o PostgreSQL passou a utilizar Bitmap Index Scan e Bitmap Heap Scan na tabela recebimento.
O custo estimado passou para 432.20..1328.48, com tempo de execução de 8,711 ms.
Houve uma redução de aproximadamente 43,37% no custo total estimado e de 15,56% no tempo de execução.
Após a criação do segundo índice, idx_recebimento_usuario, o plano de execução permaneceu igual, com tempo de execução de 7,723 ms.
Entretanto, o segundo índice não foi utilizado, e a redução adicional do tempo pode estar relacionada ao aproveitamento dos dados em cache.
Conclui-se que o índice sobre data_criacao foi mais adequado para a consulta, pois atende diretamente à condição de filtragem.
*/
Explain
Select u.nome_usuario, n.descricao_notificacao
From usuario u join recebimento r on u.codigo_usuario = r.codigo_usuario
			   join notificacao n on r.codigo_notificacao = n.codigo_notificacao
Where r.data_criacao between '2026-08-31' AND '2026-10-31';

Explain analyze
Select u.nome_usuario, n.descricao_notificacao
From usuario u join recebimento r on u.codigo_usuario = r.codigo_usuario
			   join notificacao n on r.codigo_notificacao = n.codigo_notificacao
Where r.data_criacao between '2026-08-31' AND '2026-10-31';

/*
Antes da criação dos índices, o PostgreSQL utilizou Seq Scan, Parallel Seq Scan, Partial HashAggregate, Finalize GroupAggregate
e Hash Join para calcular e relacionar os registros de execução dos hábitos, finalizando com uma ordenação (Sort).
O custo estimado foi de 6028.86..6042.02, com tempo de execução de 95,769 ms.
Após a criação dos índices idx_habito_competicao e idx_execucao_habito_realizado, o plano de execução manteve
as mesmas operações e o mesmo custo estimado, com tempo de execução de 80,654 ms.
Apesar da redução de aproximadamente 15,78% no tempo de execução, não é possível atribuí-la diretamente aos índices, pois eles
não foram utilizados no plano de execução.
Como a consulta realiza agrupamentos e cálculos sobre todos os registros da tabela execucao_habito, sem uma condição
de filtragem, o otimizador considerou a varredura sequencial paralela mais vantajosa.
*/
Explain
WITH resumo_habitos AS (
    SELECT codigo_habito,
           COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    FROM execucao_habito
    GROUP BY codigo_habito
)
SELECT c.nome_competicao AS "Competição",
       h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
FROM habito h
JOIN competicao c ON c.codigo_competicao = h.codigo_competicao
LEFT OUTER JOIN resumo_habitos r ON r.codigo_habito = h.codigo_habito
ORDER BY c.codigo_competicao, h.nome_habito;

Explain analyze
WITH resumo_habitos AS (
    SELECT codigo_habito,
           COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    FROM execucao_habito
    GROUP BY codigo_habito
)
SELECT c.nome_competicao AS "Competição",
       h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
FROM habito h
JOIN competicao c ON c.codigo_competicao = h.codigo_competicao
LEFT OUTER JOIN resumo_habitos r ON r.codigo_habito = h.codigo_habito
ORDER BY c.codigo_competicao, h.nome_habito;


/*
Antes da criação do índice composto, o PostgreSQL utilizou Nested Loop Semi Join, Index Scan e uma subconsulta com Aggregate
e Seq Scan para calcular a média de pontuação de cada competição.
O custo estimado foi de 0.29..6596853.99, com tempo de execução de 54.653,990 ms.
A subconsulta correlacionada foi executada 3.904 vezes, realizando varreduras sequenciais na tabela controle_diario.
Após a criação do índice composto idx_controle_competicao_pontos, o PostgreSQL passou a utilizar Index Only Scan na subconsulta,
permitindo localizar os registros da competição e acessar os valores utilizados no cálculo da média.
O custo estimado passou para 0.29..128799.91, com tempo de execução de 409,247 ms.
Houve uma redução de aproximadamente 98,05% no custo total estimado e de 99,25% no tempo de execução.
A quantidade de acessos aos buffers compartilhados também foi reduzida de 2.043.819 para 25.635.
Conclui-se que o índice composto contribuiu significativamente para a otimização da consulta, reduzindo o custo de acesso
aos registros utilizados pela subconsulta correlacionada.
*/
Explain
SELECT u.nome_usuario
FROM usuario u
WHERE u.codigo_usuario IN (
    SELECT cd.codigo_usuario
    FROM controle_diario cd
    WHERE cd.pontos_participante > (
        SELECT AVG(cd2.pontos_participante)
        FROM controle_diario cd2
        WHERE cd2.codigo_competicao = cd.codigo_competicao
    )
);

EXPLAIN analyze
SELECT u.nome_usuario
FROM usuario u
WHERE u.codigo_usuario IN (
    SELECT cd.codigo_usuario
    FROM controle_diario cd
    WHERE cd.pontos_participante > (
        SELECT AVG(cd2.pontos_participante)
        FROM controle_diario cd2
        WHERE cd2.codigo_competicao = cd.codigo_competicao
    )
);

-- Letra d
-- (Cria uma view que lista os hábitos de leitura com quantidade de horas lidas superior a zero, permitindo inserções que respeitem essa condição.)
Create or replace view
	leituraV("Código hábito", "Nome do livro", "Horas lidas") 
	AS Select codigo_habito, nome_livro, horas_lidas
		From leitura
		Where horas_lidas > 0
		With check option;

Select * From leituraV;

-- (Cria uma view que apresenta o ranking dos participantes das competições que possuem controles diários registrados, exibindo a data de entrada,
-- a quantidade de hábitos realizados e não realizados, os pontos conquistados, os pontos perdidos e a pontuação final, em ordem decrescente
-- de pontuação final.)
Create or replace view 
	ranking_competicaoV(
		"Nome do participante", "Nome da competicao", "Data de entrada na competição", "Quantidade de hábitos realizados", 
		"Quantidade de hábitos não realizados", "Total de pontos conquistados", "Total de pontos perdidos",
		"Pontuação final")
	AS Select u.nome_usuario, c.nome_competicao, p.data_entrada, SUM(cd.qtd_habitos_cumpridos), 
				SUM(f.qtd_habitos_nao_realizados), SUM(cd.pontos_participante), 
				SUM(f.pontos_perdidos), SUM(cd.pontos_participante) - COALESCE(SUM(f.pontos_perdidos), 0)
		From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
						join competicao c on p.codigo_competicao = c.codigo_competicao
						join controle_diario cd on cd.codigo_competicao = p.codigo_competicao
    						and cd.codigo_usuario = p.codigo_usuario
						left join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
		Group by u.codigo_usuario, c.codigo_competicao, p.data_entrada
		Order By SUM(cd.pontos_participante) - COALESCE(SUM(f.pontos_perdidos), 0) desc;

Select * From ranking_competicaoV;

-- (Cria uma view que apresenta o desempenho individual dos participantes em cada competição, incluindo aqueles que ainda não possuem registros
-- de atividades. Exibe a situação da participação, a quantidade de dias registrados, a data do último registro, os hábitos realizados e não
-- realizados, o percentual de cumprimento, os dias com falhas, os pontos conquistados, os pontos perdidos e a pontuação final.)
Create or replace view
    desempenho_participanteV(
        "Código do usuário", "Nome do participante", "Código da competição", "Nome da competição",
        "Participação ativa", "Dias registrados", "Último registro", "Hábitos realizados",
        "Hábitos não realizados", "Percentual de cumprimento", "Dias com falha",
        "Pontos conquistados", "Pontos perdidos", "Pontuação final")
    AS WITH resumo_controles AS (
        Select cd.codigo_usuario, cd.codigo_competicao, COUNT(*) AS dias_registrados,
               MAX(cd.data) AS ultimo_registro, SUM(cd.pontos_participante) AS pontos_conquistados,
               COUNT(f.codigo_falha) AS dias_com_falha, COALESCE(SUM(f.pontos_perdidos), 0) AS pontos_perdidos
        From controle_diario cd left outer join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
        Group by cd.codigo_usuario, cd.codigo_competicao
    ), resumo_execucoes AS (
        Select cd.codigo_usuario, cd.codigo_competicao, COUNT(*) AS total_registros,
               SUM(CASE WHEN eh.habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS realizados,
               SUM(CASE WHEN eh.habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS nao_realizados
        From controle_diario cd join execucao_habito eh on eh.codigo_controle_diario = cd.codigo_controle_diario
        Group by cd.codigo_usuario, cd.codigo_competicao
    )
    Select u.codigo_usuario, u.nome_usuario, c.codigo_competicao, c.nome_competicao,
           p.status_de_participacao, COALESCE(rc.dias_registrados, 0), rc.ultimo_registro,
           COALESCE(re.realizados, 0), COALESCE(re.nao_realizados, 0),
           ROUND(100.0 * re.realizados / NULLIF(re.total_registros, 0), 2),
           COALESCE(rc.dias_com_falha, 0), COALESCE(rc.pontos_conquistados, 0), COALESCE(rc.pontos_perdidos, 0),
           COALESCE(rc.pontos_conquistados, 0) - COALESCE(rc.pontos_perdidos, 0)
    From participacao p join usuario u on u.codigo_usuario = p.codigo_usuario
                        join competicao c on c.codigo_competicao = p.codigo_competicao
                        left outer join resumo_controles rc on rc.codigo_usuario = p.codigo_usuario
                                                            and rc.codigo_competicao = p.codigo_competicao
                        left outer join resumo_execucoes re on re.codigo_usuario = p.codigo_usuario
                                                            and re.codigo_competicao = p.codigo_competicao;

Select * From desempenho_participanteV
Order by "Código da competição", "Pontuação final" DESC, "Código do usuário";

-- Letra e 
-- (Cria um novo usuário denominado coordenador_competicao, com permissão de login, caso ainda não exista.)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'coordenador_competicao') THEN
        EXECUTE 'CREATE ROLE coordenador_competicao WITH LOGIN';
    END IF;
END
$$;

-- (Concede ao usuário coordenador_competicao permissão de acesso aos objetos do esquema public.)
GRANT USAGE ON SCHEMA public TO coordenador_competicao;

-- (Concede ao usuário coordenador_competicao privilégio de inserção sobre a view leituraV.)
GRANT INSERT ON leituraV TO coordenador_competicao;

-- (Concede ao usuário coordenador_competicao privilégios de consulta sobre as views de ranking e desempenho.)
GRANT SELECT ON ranking_competicaoV, desempenho_participanteV TO coordenador_competicao;

-- (Lista os privilégios concedidos ao usuário coordenador_competicao sobre tabelas e views.)
SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.table_privileges
WHERE grantee = 'coordenador_competicao'
ORDER BY table_schema, table_name, privilege_type;

-- Letra f
-- (Cria uma função que calcula o total de pontos conquistados por um participante em determinada competição, utilizando
-- um cursor para percorrer seus registros diários.)
-- Justificativa: permite consultar os pontos perdidos por falhas,
-- sem multiplicar os valores pelas sanções associadas.
Create or replace function calcular_pontuacao_competicao(p_cod_usuario INTEGER, p_cod_competicao INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$ 
DECLARE
	vcursor_controle CURSOR FOR
		Select pontos_participante
		From controle_diario
		Where codigo_usuario = p_cod_usuario and codigo_competicao = p_cod_competicao;
	pontos INTEGER;
	total INTEGER := 0;
	vcont RECORD;
    v_cod_usuario INTEGER;
    v_cod_competicao INTEGER;
BEGIN
    BEGIN 
        Select codigo_usuario
        Into strict v_cod_usuario
        From usuario
        Where codigo_usuario = p_cod_usuario;
    EXCEPTION 
        WHEN NO_DATA_FOUND THEN
            RAISE EXCEPTION 'Erro: Usuário não encontrado.';
        WHEN OTHERS THEN 
            RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
    END;

    BEGIN 
        Select codigo_competicao
        Into strict v_cod_competicao
        From competicao
        Where codigo_competicao = p_cod_competicao;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN 
            RAISE EXCEPTION 'Erro: Competição não encontrada.';
        WHEN OTHERS THEN 
            RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
    END;

	For vcont IN vcursor_controle LOOP
		pontos := vcont.pontos_participante;
		total := total + pontos;
	END LOOP;

	Raise notice 'Pontuação total do usuário: %', total;

	RETURN total;

EXCEPTION 
    WHEN NUMERIC_VALUE_OUT_OF_RANGE THEN
        RAISE EXCEPTION 'Erro: pontuação ultrapassou o limite permitido para INTEGER.';
	WHEN OTHERS THEN 
		RAISE EXCEPTION 'Erro ao calcular pontuação: %', SQLERRM;
END$$;

-- Função com SUM para calcular os pontos perdidos pelo participante na competição 
-- Justificativa: exibir a perda individual de pontos por falhas, sem multiplicá-la pelas sanções associadas.
-- Participação existente sem falhas retorna zero; participação inexistente emite aviso e retorna NULL.
Create or replace function calcular_pontos_perdidos_competicao(usuario INTEGER, competicao INTEGER)
RETURNS BIGINT
LANGUAGE plpgsql
AS $$
DECLARE
    total BIGINT;
BEGIN
    IF NOT EXISTS (
        Select 1
        From participacao p
        Where p.codigo_usuario = usuario and p.codigo_competicao = competicao
    ) THEN
        RAISE EXCEPTION 'Erro: usuário não participa desta competição.'
            USING ERRCODE = 'P1003';
    END IF;

    Select COALESCE(SUM(f.pontos_perdidos), 0) INTO total
    From controle_diario cd join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
    Where cd.codigo_usuario = usuario and cd.codigo_competicao = competicao;

    RETURN total;
EXCEPTION
    WHEN SQLSTATE 'P1003' THEN
        RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
        RETURN NULL;
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
END$$;

Select calcular_pontos_perdidos_competicao(1, 1);


-- (Cria uma função que calcula o percentual de cumprimento dos hábitos de um participante em determinada competição.)
-- Justificativa: permite acompanhar o desempenho individual do participante, considerando as execuções registradas.
Create or replace function calcular_percentual_cumprimento(usuario INTEGER, competicao INTEGER)
RETURNS NUMERIC
LANGUAGE plpgsql
AS $$
DECLARE
    percentual NUMERIC;
BEGIN
    IF NOT EXISTS (
        Select 1
        From participacao p
        Where p.codigo_usuario = usuario and p.codigo_competicao = competicao
    ) THEN
        RAISE EXCEPTION 'Erro: usuário não participa desta competição.'
            USING ERRCODE = 'P1003';
    END IF;

    Select ROUND(100.0 * SUM(CASE WHEN eh.habito_foi_realizado = TRUE THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(*), 0), 2) INTO percentual
    From controle_diario cd join execucao_habito eh on eh.codigo_controle_diario = cd.codigo_controle_diario
    Where cd.codigo_usuario = usuario and cd.codigo_competicao = competicao;

    RETURN percentual;
EXCEPTION
    WHEN SQLSTATE 'P1003' THEN
        RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
        RETURN NULL;
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
END$$;

Select calcular_percentual_cumprimento(1, 1);


-- (Cria uma procedure que registra uma notificação de determinada competição e associa seu recebimento a um participante ativo.)
-- Justificativa: permite enviar notificações individualmente, verificando a existência do usuário, da competição e sua participação.
Create or replace procedure enviar_notificacao(
    p_descricao VARCHAR,
    p_cod_competicao INTEGER,
    p_cod_usuario INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_notificacao INTEGER;
    v_status BOOLEAN;
    v_cod_usuario INTEGER;
    v_cod_competicao INTEGER;
BEGIN
    BEGIN
        BEGIN
            Select codigo_usuario
            Into strict v_cod_usuario
            From usuario
            Where codigo_usuario = p_cod_usuario;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE NOTICE 'Erro: Usuário não encontrado.' USING ERRCODE = SQLSTATE;
                RETURN;
            WHEN OTHERS THEN
                RAISE NOTICE 'Erro inesperado: %', SQLERRM USING ERRCODE = SQLSTATE;
                RETURN;
        END;

        BEGIN
            Select codigo_competicao
            Into strict v_cod_competicao
            From competicao
            Where codigo_competicao = p_cod_competicao;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE NOTICE 'Erro: Competição não encontrada.' USING ERRCODE = SQLSTATE;
                RETURN;
            WHEN OTHERS THEN
                RAISE NOTICE 'Erro inesperado: %', SQLERRM USING ERRCODE = SQLSTATE;
                RETURN;
        END;

        Select p.status_de_participacao INTO v_status
        From participacao p
        Where p.codigo_usuario = p_cod_usuario
          and p.codigo_competicao = p_cod_competicao;

        IF NOT FOUND OR v_status IS NOT TRUE THEN
            RAISE EXCEPTION 'Usuário não participa ativamente da competição.' USING ERRCODE = 'P1003';
        END IF;

        Insert into notificacao (descricao_notificacao, codigo_competicao) values (p_descricao, p_cod_competicao)
        Returning codigo_notificacao into v_notificacao;

        Insert into recebimento (codigo_notificacao, codigo_usuario, data_criacao) values (v_notificacao, p_cod_usuario, CURRENT_DATE);

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'Erro: registro duplicado.' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Erro: usuário ou competição inválido.' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN not_null_violation THEN
            RAISE NOTICE 'Erro: campo obrigatório não informado!' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN check_violation THEN
            RAISE NOTICE 'Erro: alguma restrição CHECK foi violada!' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN SQLSTATE 'P1003' THEN
            RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN others THEN
            RAISE NOTICE 'Erro ao enviar notificação: %', SQLERRM USING ERRCODE = SQLSTATE;
            RETURN;
    END;

    COMMIT;
    RAISE NOTICE 'Notificação enviada com sucesso.';
END$$;


-- CALL enviar_notificacao('Lembrete para registrar os hábitos', 1, 1);

-- (Cria uma procedure que registra o controle diário de um participante, incluindo as execuções dos hábitos da competição e a atualização
-- da quantidade de hábitos cumpridos e da pontuação conquistada.)
-- Justificativa: centraliza o registro das atividades diárias, garantindo a consistência entre o controle diário e as execuções
-- dos hábitos. Cada hábito cumprido corresponde a 10 pontos.
CREATE OR REPLACE PROCEDURE registrar_controle_diario(
    p_codigo_usuario INTEGER,
    p_codigo_competicao INTEGER,
    p_data DATE,
    p_descricao_comprovacao TEXT,
    p_habitos_cumpridos INTEGER[],
    p_imagem_comprovacao TEXT DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_controle INTEGER;
    v_habitos INTEGER[];
    v_quantidade INTEGER;
    v_participacao participacao%ROWTYPE;
BEGIN
    IF p_data IS NULL OR p_descricao_comprovacao IS NULL
       OR btrim(p_descricao_comprovacao) = '' THEN
        RAISE EXCEPTION 'Informe a data e uma descrição de comprovação não vazia.' USING ERRCODE = 'P1004';
    END IF;
    IF p_habitos_cumpridos IS NULL
       OR EXISTS (SELECT 1 FROM unnest(p_habitos_cumpridos) AS h(id) WHERE id IS NULL) THEN
        RAISE EXCEPTION 'Informe um array sem valores nulos; use ARRAY[]::INTEGER[] se nenhum hábito foi cumprido.' USING ERRCODE = 'P1004';
    END IF;
    SELECT COUNT(DISTINCT id) INTO v_quantidade FROM unnest(p_habitos_cumpridos) AS h(id);
    IF v_quantidade <> cardinality(p_habitos_cumpridos) THEN
        RAISE EXCEPTION 'A lista de hábitos cumpridos contém duplicatas.' USING ERRCODE = 'P1004';
    END IF;

    SELECT * INTO v_participacao FROM participacao
    WHERE codigo_usuario = p_codigo_usuario AND codigo_competicao = p_codigo_competicao
    FOR SHARE;
    IF NOT FOUND OR NOT v_participacao.status_de_participacao THEN
        RAISE EXCEPTION 'Usuário não participa ativamente da competição.' USING ERRCODE = 'P1004';
    END IF;
    IF p_data < v_participacao.data_entrada THEN
        RAISE EXCEPTION 'A data do controle não pode anteceder a entrada na competição.' USING ERRCODE = 'P1004';
    END IF;

    LOCK TABLE habito IN SHARE MODE;
    SELECT array_agg(codigo_habito ORDER BY codigo_habito) INTO v_habitos
    FROM habito WHERE codigo_competicao = p_codigo_competicao;
    IF v_habitos IS NULL THEN
        RAISE EXCEPTION 'A competição não possui hábitos cadastrados.' USING ERRCODE = 'P1004';
    END IF;
    IF NOT p_habitos_cumpridos <@ v_habitos THEN
        RAISE EXCEPTION 'Todos os hábitos informados devem pertencer à competição.' USING ERRCODE = 'P1004';
    END IF;

    INSERT INTO controle_diario (data, status, registro_retroativo,
        descricao_comprovacao, imagem_comprovacao, qtd_habitos_cumpridos,
        pontos_participante, codigo_usuario, codigo_competicao)
    VALUES (p_data, FALSE, FALSE, p_descricao_comprovacao, p_imagem_comprovacao,
        0, 0, p_codigo_usuario, p_codigo_competicao)
    RETURNING codigo_controle_diario INTO v_controle;

    INSERT INTO execucao_habito (codigo_habito, codigo_controle_diario, habito_foi_realizado)
    SELECT id, v_controle, id = ANY(p_habitos_cumpridos)
    FROM unnest(v_habitos) AS h(id);

    UPDATE controle_diario
    SET qtd_habitos_cumpridos = v_quantidade,
        pontos_participante = v_quantidade * 10,
        status = TRUE
    WHERE codigo_controle_diario = v_controle;
EXCEPTION
    WHEN SQLSTATE 'P1004' OR raise_exception THEN
        RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
    WHEN OTHERS THEN
        RAISE NOTICE 'Erro ao registrar o controle diário: %', SQLERRM USING ERRCODE = SQLSTATE;
END$$;

-- Exemplo: usuário 5, competição 5, somente o hábito 14 cumprido.
CALL registrar_controle_diario(5, 5, CURRENT_DATE, 'Estudo realizado.', ARRAY[14]);

-- Letra g
-- Trigger de auditoria para registrar no histórico as alterações realizadas na tabela habito
-- (Cria uma tabela de auditoria para armazenar o histórico das alterações realizadas nos hábitos, incluindo os valores
-- antigos e novos, a data da alteração e o usuário do banco.)
Create table IF NOT EXISTS log_habito (
    codigo_log SERIAL PRIMARY KEY,
    codigo_habito INTEGER,
    nome_antigo VARCHAR(100),
    nome_novo VARCHAR(100),
    operacao VARCHAR(10),
    data_alteracao TIMESTAMP,
    descricao_antiga VARCHAR(100),
    descricao_nova VARCHAR(100),
    competicao_antiga INTEGER,
    competicao_nova INTEGER,
    usuario_banco TEXT
);

-- (Cria uma função de auditoria que registra os valores antigos e novos de um hábito após sua atualização.)
-- Justificativa: permite rastrear as alterações realizadas nos hábitos cadastrados no sistema.
Create or replace function log_habito_update()
RETURNS TRIGGER AS $$
BEGIN 
    INSERT INTO log_habito (codigo_habito, nome_antigo, nome_novo, operacao, data_alteracao, descricao_antiga, descricao_nova, competicao_antiga, competicao_nova, usuario_banco)
        VALUES (OLD.codigo_habito, OLD.nome_habito, NEW.nome_habito, 'update', CURRENT_TIMESTAMP, OLD.descricao_habito, NEW.descricao_habito, OLD.codigo_competicao, NEW.codigo_competicao, CURRENT_USER);
    
    return new;
END;
$$
LANGUAGE PLPGSQL;

-- (Cria um trigger AFTER UPDATE para registrar automaticamente no histórico as alterações realizadas na tabela Habito.)
Create or replace TRIGGER tg_habito_update
    AFTER UPDATE ON habito
    FOR each row
    EXECUTE FUNCTION log_habito_update();


-- Justificativa: preservar o vínculo entre o hábito e o controle diário na competição em que ocorreu a execução.
CREATE OR REPLACE FUNCTION impedir_troca_competicao_com_execucoes()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.codigo_competicao IS DISTINCT FROM OLD.codigo_competicao THEN
        IF TG_TABLE_NAME = 'habito' THEN
            IF EXISTS (SELECT 1 FROM execucao_habito WHERE codigo_habito = OLD.codigo_habito) THEN
                RAISE EXCEPTION 'Não é permitido trocar a competição de um hábito com execuções.';
            END IF;
        ELSE
            IF EXISTS (SELECT 1 FROM execucao_habito WHERE codigo_controle_diario = OLD.codigo_controle_diario) THEN
                RAISE EXCEPTION 'Não é permitido trocar a competição de um controle com execuções.';
            END IF;
        END IF;
    END IF;
    RETURN NEW;
END$$;

-- (Impede transferir um hábito para outra competição depois de registrar execuções.)
CREATE OR REPLACE TRIGGER trg_impedir_troca_competicao_habito
BEFORE UPDATE OF codigo_competicao ON habito
FOR EACH ROW EXECUTE FUNCTION impedir_troca_competicao_com_execucoes();

-- (Impede transferir um controle diário para outra competição quando já existem execuções associadas.)
CREATE OR REPLACE TRIGGER trg_impedir_troca_competicao_controle
BEFORE UPDATE OF codigo_competicao ON controle_diario
FOR EACH ROW EXECUTE FUNCTION impedir_troca_competicao_com_execucoes();

-- Valida a data do controle e marca automaticamente registros retroativos.
Create or replace function validar_data_controle_diario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    competicao RECORD;
BEGIN
    Select data_inicio, data_fim, limite_registro_retroativo INTO competicao
    From competicao
    Where codigo_competicao = NEW.codigo_competicao;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Competição inexistente.';
    END IF;

    IF NEW.data < competicao.data_inicio OR NEW.data > competicao.data_fim THEN
        RAISE EXCEPTION 'A data do controle deve estar dentro do período da competição.';
    END IF;

    IF NEW.data > CURRENT_DATE THEN
        RAISE EXCEPTION 'Não é permitido registrar uma data futura.';
    END IF;

    IF CURRENT_DATE - NEW.data > competicao.limite_registro_retroativo THEN
        RAISE EXCEPTION 'O registro ultrapassa o limite retroativo da competição.';
    END IF;

    NEW.registro_retroativo := NEW.data < CURRENT_DATE;
    RETURN NEW;
END$$;

-- Impede datas inválidas ao inserir ou alterar a data, a competição ou a marca retroativa.
Create or replace trigger trg_validar_data_controle_diario
BEFORE INSERT OR UPDATE OF data, codigo_competicao, registro_retroativo ON controle_diario
FOR EACH ROW EXECUTE FUNCTION validar_data_controle_diario();

-- Notifica os participantes ativos quando um controle diário passa a concluído.
Create or replace function notificar_controle_concluido()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    notificacao INTEGER;
BEGIN
    IF NOT NEW.status THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.status THEN
            RETURN NEW;
        END IF;
    END IF;

    Insert into notificacao (descricao_notificacao, codigo_competicao)
    Values (format('Usuário %s concluiu os hábitos de %s.', NEW.codigo_usuario, NEW.data),
            NEW.codigo_competicao)
    Returning codigo_notificacao INTO notificacao;

    Insert into recebimento (codigo_notificacao, codigo_usuario, data_criacao)
    Select notificacao, p.codigo_usuario, CURRENT_DATE
    From participacao p
    Where p.codigo_competicao = NEW.codigo_competicao
      AND p.status_de_participacao = TRUE;

    RETURN NEW;
END$$;

-- Envia a notificação ao inserir um controle concluído ou mudar seu status para concluído.
Create or replace trigger trg_notificar_controle_concluido
AFTER INSERT OR UPDATE OF status ON controle_diario
FOR EACH ROW EXECUTE FUNCTION notificar_controle_concluido();
