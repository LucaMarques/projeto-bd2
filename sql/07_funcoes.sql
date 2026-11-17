-- Letra f
-- Função com cursor para calcular a pontuação do participante na competição 

Create or replace function calcular_pontuacao_competicao(usuario INTEGER, competicao INTEGER)
RETURNS INTEGER
LANGUAGE plpgsql
AS $$ 
DECLARE
	vcursor_controle CURSOR FOR
		Select pontos_participante
		From controle_diario
		Where codigo_usuario = usuario and codigo_competicao = competicao;
	pontos INTEGER;
	total INTEGER := 0;
	vcont RECORD;
BEGIN
	For vcont IN vcursor_controle LOOP
		pontos := vcont.pontos_participante;
		total := total + pontos;
	END LOOP;

	Raise notice 'Pontuação total do usuário: %', total;

	RETURN total;

EXCEPTION 
	WHEN OTHERS THEN 
		RAISE EXCEPTION 'Erro ao calcular pontuação: %', SQLERRM;
END$$;

-- Função com SUM para calcular os pontos perdidos pelo participante na competição 
-- Justificativa: exibir a perda individual de pontos por falhas, sem multiplicá-la pelas sanções associadas.
-- Participação existente sem falhas retorna zero; participação inexistente gera erro.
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
        RAISE EXCEPTION 'Usuário não possui participação nesta competição.';
    END IF;

    Select COALESCE(SUM(f.pontos_perdidos), 0) INTO total
    From controle_diario cd join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
    Where cd.codigo_usuario = usuario and cd.codigo_competicao = competicao;

    RETURN total;
END$$;

-- Função com justificativa semântica para o relatório de cumprimento de hábitos 
-- Calcula o percentual de execuções realizadas entre as registradas pelo participante na competição.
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
        RAISE EXCEPTION 'Usuário não possui participação nesta competição.';
    END IF;

    Select ROUND(100.0 * SUM(CASE WHEN eh.habito_foi_realizado = TRUE THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(*), 0), 2) INTO percentual
    From controle_diario cd join execucao_habito eh on eh.codigo_controle_diario = cd.codigo_controle_diario
    Where cd.codigo_usuario = usuario and cd.codigo_competicao = competicao;

    RETURN percentual;
END$$;
