-- Procedure que registra notificação, possui tratamento para verificação se o usuário e a competição existem
Create or replace procedure enviar_notificacao(p_descricao VARCHAR, p_cod_competicao INTEGER, p_cod_usuario INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
	v_notificacao INTEGER;
	v_status BOOLEAN;
	v_cod_usuario INTEGER;
	v_cod_competicao INTEGER;
BEGIN
	BEGIN
		Select codigo_usuario 
		into strict v_cod_usuario 
		from usuario 
		where codigo_usuario = p_cod_usuario;

		EXCEPTION 
			WHEN NO_DATA_FOUND THEN
				IF NOT FOUND THEN
					RAISE NOTICE 'Erro: Usuário não encontrado.';
				END IF;
			WHEN OTHERS THEN 
				RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
	END;

	BEGIN
		Select codigo_competicao
		into strict v_cod_competicao
		from competicao
		where codigo_competicao = p_cod_competicao;

		EXCEPTION 
			WHEN NO_DATA_FOUND THEN 
				IF NOT FOUND THEN
					RAISE NOTICE 'Erro: Competição não encontrada';
				END IF;
			WHEN OTHERS THEN 
				RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
		
	END;
	
	Select p.status_de_participacao INTO v_status
	From participacao p
	Where p.codigo_usuario = p_cod_usuario and p.codigo_competicao = p_cod_competicao; 

	IF v_status = TRUE THEN 
		Insert into notificacao values(default, p_descricao, p_cod_competicao) returning codigo_notificacao into v_notificacao;
		Insert into recebimento values(v_notificacao, p_cod_usuario, CURRENT_DATE);
		RAISE NOTICE 'Notificação enviada com sucesso.';
	ELSE 
		RAISE NOTICE 'Usuário não participa ativamente da competição.';
	END IF;
	
EXCEPTION 
	WHEN unique_violation THEN 
		RAISE EXCEPTION 'Erro: registro duplicado.';
	WHEN foreign_key_violation THEN 
		RAISE EXCEPTION 'Erro: usuário ou competição inválido.';
	WHEN not_null_violation THEN
		RAISE EXCEPTION 'Erro: campo obrigatório não informado!';
	WHEN check_violation THEN
		RAISE EXCEPTION 'Erro: alguma restrição CHECK foi violada!';
	WHEN others THEN
		RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
	COMMIT;
END$$;


CALL enviar_notificacao('Lembrete para registrar os hábitos', 1, 1);

-- Cria um registro diário completo. Cada hábito cumprido vale 10 pontos,
-- Lembrar de instalar também 09_triggers.sql antes de chamar esta procedure.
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
        RAISE EXCEPTION 'Informe a data e uma descrição de comprovação não vazia.';
    END IF;
    IF p_habitos_cumpridos IS NULL
       OR EXISTS (SELECT 1 FROM unnest(p_habitos_cumpridos) AS h(id) WHERE id IS NULL) THEN
        RAISE EXCEPTION 'Informe um array sem valores nulos; use ARRAY[]::INTEGER[] se nenhum hábito foi cumprido.';
    END IF;
    SELECT COUNT(DISTINCT id) INTO v_quantidade FROM unnest(p_habitos_cumpridos) AS h(id);
    IF v_quantidade <> cardinality(p_habitos_cumpridos) THEN
        RAISE EXCEPTION 'A lista de hábitos cumpridos contém duplicatas.';
    END IF;

    SELECT * INTO v_participacao FROM participacao
    WHERE codigo_usuario = p_codigo_usuario AND codigo_competicao = p_codigo_competicao
    FOR SHARE;
    IF NOT FOUND OR NOT v_participacao.status_de_participacao THEN
        RAISE EXCEPTION 'Usuário não participa ativamente da competição.';
    END IF;
    IF p_data < v_participacao.data_entrada THEN
        RAISE EXCEPTION 'A data do controle não pode anteceder a entrada na competição.';
    END IF;

    LOCK TABLE habito IN SHARE MODE;
    SELECT array_agg(codigo_habito ORDER BY codigo_habito) INTO v_habitos
    FROM habito WHERE codigo_competicao = p_codigo_competicao;
    IF v_habitos IS NULL THEN
        RAISE EXCEPTION 'A competição não possui hábitos cadastrados.';
    END IF;
    IF NOT p_habitos_cumpridos <@ v_habitos THEN
        RAISE EXCEPTION 'Todos os hábitos informados devem pertencer à competição.';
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
END$$;

-- Exemplo: usuário 5, competição 5, somente o hábito 14 cumprido.
CALL registrar_controle_diario(5, 5, CURRENT_DATE, 'Estudo realizado.', ARRAY[14]);

