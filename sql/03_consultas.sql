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
                                             and eh.habito_foi_realizado = TRUE
Where eh.codigo_habito IS NULL;

-- (Lista os participantes e a quantidade de controles diários em cada competição, incluindo quem ainda não registrou atividades) 
Select u.nome_usuario AS "Usuário", c.nome_competicao AS "Competição", COUNT(cd.codigo_controle_diario) AS "Quantidade de registros"
From usuario u join participacao p on u.codigo_usuario = p.codigo_usuario
               join competicao c on p.codigo_competicao = c.codigo_competicao
               left outer join controle_diario cd on cd.codigo_usuario = p.codigo_usuario
                                                   and cd.codigo_competicao = p.codigo_competicao
Group by u.codigo_usuario, u.nome_usuario, c.codigo_competicao, c.nome_competicao
Order by c.codigo_competicao, u.nome_usuario;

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
		Select cd.codigo_usuario
		From controle_diario cd
		Where cd.pontos_participante > (
			Select AVG(cd2.pontos_participante)
			From controle_diario cd2
			Where cd2.codigo_competicao = cd.codigo_competicao
	)
);

-- (Lista os usuários que possuem pelo menos uma falha registrada em alguma competição, usando subconsulta não correlacionada)
Select u.nome_usuario AS "Usuário", u.email_usuario AS "Email"
From usuario u
Where u.codigo_usuario in (
        Select cd.codigo_usuario
        From controle_diario cd join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
)
Order by u.nome_usuario;

-- (Consulta a quantidade de hábitos de exercício por categoria)
WITH total_exercicios AS (
	Select codigo_categoria, COUNT(codigo_habito) AS quantidade
	From classificacao_exercicio
	Group by codigo_categoria
)
Select ce.nome_categoria, t.quantidade
From categoria_exercicio ce join total_exercicios t on ce.codigo_categoria = t.codigo_categoria
Order by t.quantidade desc;

-- (Calcula as quantidades de realizações e não realizações e o percentual de cumprimento de cada hábito entre as execuções registradas)
WITH resumo_habitos AS (
    Select codigo_habito, COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    From execucao_habito
    Group by codigo_habito
)
Select c.nome_competicao AS "Competição", h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
From habito h join competicao c on c.codigo_competicao = h.codigo_competicao
              left outer join resumo_habitos r on r.codigo_habito = h.codigo_habito
Order by c.codigo_competicao, h.nome_habito;

-- Letra B
/*
Lista os hábitos que nunca foram realizados em nenhum controle diário.
A consulta original utiliza LEFT OUTER JOIN para identificar hábitos sem registros de realização. 
Na reescrita, utiliza-se not exists para verificar se não existe nenhum registro de execução com o hábito marcado como realizado (TRUE). 
Dessa forma utilizando not exists, a consulta mantém o mesmo resultado, 
utilizando uma estratégia SQL diferente e tornando a verificação mais direta.
*/
Select h.nome_habito as "Hábito nunca realizado"
From habito h
Where not exists (
    Select h.nome_habito 
    From execucao_habito eh
    Where eh.codigo_habito = h.codigo_habito and eh.habito_foi_realizado = True
);

-- (Exibe o histórico de falhas do usuário 1 na competição 1, incluindo falhas sem penalidade associada)
Select u.nome_usuario AS "Usuário", c.nome_competicao AS "Competição", f.data_falha AS "Data da falha",
       f.qtd_habitos_nao_realizados AS "Quantidade de hábitos não realizados", f.pontos_perdidos AS "Pontos perdidos",
       pe.nome_penalidade AS "Penalidade", pe.descricao_penalidade AS "Descrição da penalidade"
From usuario u join controle_diario cd on cd.codigo_usuario = u.codigo_usuario
               join competicao c on c.codigo_competicao = cd.codigo_competicao
               join falha f on f.codigo_controle_diario = cd.codigo_controle_diario
               left outer join sancao s on s.codigo_falha = f.codigo_falha
               left outer join penalidade pe on pe.codigo_penalidade = s.codigo_penalidade
Where u.codigo_usuario = 1 AND c.codigo_competicao = 1
Order by f.data_falha, f.codigo_falha, pe.codigo_penalidade;

Select * From ranking_competicaoV;
SELECT calcular_pontuacao_competicao(1, 1);

-- (Exibe o desempenho dos participantes por competição)
Select * From desempenho_participanteV
Order by "Código da competição", "Pontuação final" DESC, "Código do usuário";

-- (Calcula os pontos perdidos e o percentual de cumprimento do usuário 1 na competição 1)
Select calcular_pontos_perdidos_competicao(1, 1);
Select calcular_percentual_cumprimento(1, 1);
