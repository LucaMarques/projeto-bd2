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

-- (Lista o nome dos usuários e da competição vinculada a eles e a data de entrada na competição)
Select u.nome_usuario, c.nome_competicao, p.data_entrada
From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
			   join competicao c on p.codigo_competicao = c.codigo_competicao
Where p.status_de_participacao = TRUE;

-- (Lista controles que foram registrados depois do dia correto)
Select u.nome_usuario AS "Usuário", c.nome_competicao AS "Competição", cd.data AS "Data informada", cd.descricao_comprovacao AS "Comprovação"
From Usuario u Join Controle_diario cd On u.codigo_usuario = cd.codigo_usuario
               Join Competicao c On cd.codigo_competicao = c.codigo_competicao
Where cd.registro_retroativo = TRUE;

-- (Lista os hábitos que nunca foram executados em nenhum controle diário)
Select h.nome_habito AS "Hábito nunca realizado"
From habito h left outer join execucao_habito eh on eh.codigo_habito = h.codigo_habito
Where eh.codigo_habito IS NULL;

-- Falta 1 consultas com left/right/full outer join na cláusula FROM - LUCA

-- (Calcula o total de horas exercitadas agrupado por categoria de exercício)
Select ce.nome_categoria AS "Categoria de exercício", SUM(e.horas_exercitadas) AS "Total de horas dos exercícios"
From categoria_exercicio ce join classificacao_exercicio c on ce.codigo_categoria = c.codigo_categoria
			   join exercicio e on e.codigo_habito = c.codigo_habito
Group by ce.codigo_categoria, ce.nome_categoria
Having SUM(e.horas_exercitadas) > 10
Order by SUM(e.horas_exercitadas) DESC;

-- (Lista os usuários que mais perderam pontos por falhas acumuladas)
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

-- (Consulta os nomes dos usuários que possuem registros diários com pontuação superior à média competição)
Select u.nome_usuario
From usuario u
Where u.codigo_usuario in (
		Select cd.codigo_competicao
		From controle_diario cd
		Where cd.pontos_participante > (
			Select AVG(cd2.pontos_participante)
			From controle_diario cd2
			Where cd2.codigo_competicao = cd.codigo_competicao
	)
);

-- Falta 1 consulta que usem subqueries, sendo não correlacionada. - LUCA

-- (Consulta a quantidade de hábitos de exercício por categoria)
WITH total_exercicios AS (
	Select codigo_categoria, COUNT(codigo_habito) AS quantidade
	From classificacao_exercicio
	Group by codigo_categoria
)
Select ce.nome_categoria, t.quantidade
From categoria_exercicio ce join total_exercicios t on ce.codigo_categoria = t.codigo_categoria
Order by t.quantidade desc;

-- Falta 1 consulta com with - LUCA

-- Letra B
-- Identifique 1 exemplos de consultas dentro do contexto da aplicação - MARI
-- Identifique 1 exemplos de consultas dentro do contexto da aplicação - LUCA

Select * From ranking_competicaoV;
SELECT calcular_pontuacao_competicao(1, 1);
