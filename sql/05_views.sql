-- Letra d
-- View que retorna os usuários como ranking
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



-- View de desempenho individual em cada competição 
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

-- View que retorna leitura que possuem horas lidas maior que zero e permite inserções
Create or replace view
	leituraV("Código hábito", "Nome do livro", "Horas lidas") 
	AS Select codigo_habito, nome_livro, horas_lidas
		From leitura
		Where horas_lidas > 0
		With check option;
