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

