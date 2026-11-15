-- Procedure que registra notificação
Create or replace procedure enviar_notificacao(descricao VARCHAR, competicao INTEGER, usuario INTEGER)
LANGUAGE plpgsql
AS $$
DECLARE
	notificacao INTEGER;
	status BOOLEAN;
BEGIN
	BEGIN
		Select p.status_de_participacao INTO status
		From participacao p
		Where p.codigo_usuario = usuario and p.codigo_competicao = competicao; 
		
		IF status = TRUE THEN 
			Insert into notificacao values(default, descricao, competicao) returning codigo_notificacao into notificacao;
			Insert into recebimento values(notificacao, usuario, CURRENT_DATE);
		ELSE 
			RAISE NOTICE 'Usuário não participa ativamente da competição.';
		END IF;
	
	EXCEPTION 
		WHEN unique_violation THEN 
			RAISE EXCEPTION 'Erro: registro duplicado.';
		WHEN foreign_key_violation THEN 
			RAISE EXCEPTION 'Erro: usuário ou competição inválido.';
	END;
	
	COMMIT;
END$$;

CALL enviar_notificacao('Lembrete para registrar os hábitos', 1, 1);

