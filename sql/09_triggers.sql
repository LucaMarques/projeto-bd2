-- Letra g
-- Trigger de auditoria para registrar no histórico as alterações realizadas na tabela habito
Create table log_habito (
    codigo_log SERIAL PRIMARY KEY,
    codigo_habito INTEGER,
    nome_antigo VARCHAR(100),
    nome_novo VARCHAR(100),
    operacao VARCHAR(10),
    data_alteracao TIMESTAMP
);

Create or replace function log_habito_update()
RETURNS TRIGGER AS $$
BEGIN 
    INSERT into log_habito values (default, old.codigo_habito, old.nome_habito, new.nome_habito, 'update', CURRENT_TIMESTAMP);
    return new;
END;
$$
LANGUAGE PLPGSQL;

Create TRIGGER tg_habito_update
    AFTER UPDATE ON habito
    FOR each row
    EXECUTE FUNCTION log_habito_update();

-- Trigger para garantir que os hábitos registrados como executados pertençam à mesma competição do controle diário associado - MARI
Create or replace function verificar_competicao_habito()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
DECLARE 
    v_competicao_habito INTEGER;
    v_competicao_controle INTEGER;
BEGIN
    BEGIN 
	    Select codigo_competicao
	    Into strict v_competicao_habito
	    From habito
	    Where codigo_habito = new.codigo_habito;
	
	    Select codigo_competicao
	    Into strict v_competicao_controle 
	    From controle_diario
	    Where codigo_controle_diario = new.codigo_controle_diario;
	
	    IF v_competicao_habito <> v_competicao_controle THEN
	        RAISE EXCEPTION 'Erro: hábito e controle diário pertencem a competições diferentes.';
	    END IF;
	EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE EXCEPTION 'Erro: hábito ou controle diário não encontrado.';
		WHEN OTHERS THEN
			RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
    END;

    RETURN NEW;
END;
$$;

Create TRIGGER trg_verificar_competicao_habito
    BEFORE INSERT OR UPDATE ON execucao_habito
    FOR EACH ROW
    EXECUTE FUNCTION verificar_competicao_habito();

-- Trigger deve ser usado para garantir uma regra de integridade ou automatizar uma regra de negócio. - LUCA

