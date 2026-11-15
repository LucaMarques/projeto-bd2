-- Letra f
-- Função com cursor para calcular a pontuação do participante na competição 
-- Funcao que use SUM, MAX, MIN, AVG ou COUNT - LUCA
-- Funcao com justificativa semântica, conforme os requisitos da aplicação. - LUCA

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



