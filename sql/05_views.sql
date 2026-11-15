-- Letra d
-- View que retorna os usuários como ranking
Create or replace view 
	ranking_competicaoV(
		"Nome do participante", "Nome da competicao", "Data de entrada na competição", "Quantidade de hábitos realizados", 
		"Quantidade de hábitos não realizados", "Total de pontos conquistados", "Total de pontos perdidos",
		"Pontuação final")
	as Select u.nome_usuario, c.nome_competicao, p.data_entrada, SUM(cd.qtd_habitos_cumpridos), 
				SUM(f.qtd_habitos_nao_realizados), SUM(cd.pontos_participante), 
				SUM(f.pontos_perdidos), SUM(cd.pontos_participante) - COALESCE(SUM(f.pontos_perdidos), 0)
		From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
						join competicao c on p.codigo_competicao = c.codigo_competicao
						join controle_diario cd on cd.codigo_competicao = p.codigo_competicao
    						and cd.codigo_usuario = p.codigo_usuario
						left join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
		Group by u.codigo_usuario, c.codigo_competicao, p.data_entrada
		Order By SUM(cd.pontos_participante) - COALESCE(SUM(f.pontos_perdidos), 0) desc;



-- Criar view robusta - LUCA
-- Criar view que permita inserção - MARI

