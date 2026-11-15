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
		codigo_categoria INTEGER NOT NULL,
		CONSTRAINT pk_exercicio PRIMARY KEY(codigo_habito),
		CONSTRAINT fk_exercicio_habito FOREIGN KEY(codigo_habito) REFERENCES Habito(codigo_habito),
		CONSTRAINT fk_exercicio_categoria FOREIGN KEY(codigo_categoria) REFERENCES Categoria_exercicio(codigo_categoria),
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
		CONSTRAINT fk_justificativa_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario)
);

Create table Falha(
		codigo_falha SERIAL NOT NULL,
		qtd_habitos_nao_realizados INTEGER NOT NULL,
		pontos_perdidos INTEGER NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		data_falha DATE NOT NULL,
		CONSTRAINT pk_falha PRIMARY KEY(codigo_falha),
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

