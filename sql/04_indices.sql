-- Letra c 
-- (Facilita a busca das notificações recebidas por determinado usuário.)
Create index idx_recebimento_usuario on recebimento(codigo_usuario);

-- (Facilita a busca dos hábitos vinculados a determinada competição.)
Create index idx_habito_competicao on habito(codigo_competicao);

-- (Facilita o cálculo da média de pontuação dos registros diários de uma competição. O índice composto utiliza
-- o código da competição como filtro e disponibiliza os pontos utilizados no cálculo da média.)
Create index idx_controle_competicao_pontos on controle_diario(codigo_competicao, pontos_participante);

-- Acelera a busca das execuções de cada controle no percentual de cumprimento; a PK começa por codigo_habito.
Create index idx_execucao_controle on execucao_habito(codigo_controle_diario);

-- letra c
/*
Antes da criação do índice, o PostgreSQL utilizou Hash Join para relacionar as tabelas e Seq Scan para percorrer os registros,
apresentando custo estimado de 16.44..32.22 e tempo de execução de 0,087 ms.
Após a criação do índice, o plano permaneceu igual, com tempo de execução de 0,193 ms. O índice criado sobre codigo_usuario
não atende diretamente ao filtro por data_criacao, embora possa auxiliar na junção entre as tabelas.
Além disso, a pequena quantidade de registros pode tornar a leitura sequencial mais vantajosa para o PostgreSQL.
*/
Explain
Select u.nome_usuario, n.descricao_notificacao
From usuario u join recebimento r on u.codigo_usuario = r.codigo_usuario
			   join notificacao n on r.codigo_notificacao = n.codigo_notificacao
Where r.data_criacao between '2026-08-31' AND '2026-10-31';

Explain analyze
Select u.nome_usuario, n.descricao_notificacao
From usuario u join recebimento r on u.codigo_usuario = r.codigo_usuario
			   join notificacao n on r.codigo_notificacao = n.codigo_notificacao
Where r.data_criacao between '2026-08-31' AND '2026-10-31';

/*
Antes da criação do índice, o PostgreSQL utilizou `Seq Scan`, `HashAggregate` e `Hash Join` para calcular e relacionar os 
registros de execução dos hábitos, finalizando com uma ordenação (`Sort`). O custo estimado foi de 77.42..77.46,
com tempo de execução de 3,511 ms. Após a criação do índice, o plano manteve as mesmas operações,
mas o custo estimado passou para 21.64..21.68 e o tempo de execução foi de 0,352 ms. 
Apesar da redução observada, não é possível atribuí-la diretamente ao índice, pois ele não foi utilizado. 
A diferença pode estar relacionada à atualização das estatísticas e às condições de execução.
*/
Explain
WITH resumo_habitos AS (
    SELECT codigo_habito,
           COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    FROM execucao_habito
    GROUP BY codigo_habito
)
SELECT c.nome_competicao AS "Competição",
       h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
FROM habito h
JOIN competicao c ON c.codigo_competicao = h.codigo_competicao
LEFT OUTER JOIN resumo_habitos r ON r.codigo_habito = h.codigo_habito
ORDER BY c.codigo_competicao, h.nome_habito;

Explain analyze
WITH resumo_habitos AS (
    SELECT codigo_habito,
           COUNT(*) AS total_registros,
           SUM(CASE WHEN habito_foi_realizado = TRUE THEN 1 ELSE 0 END) AS total_realizados,
           SUM(CASE WHEN habito_foi_realizado = FALSE THEN 1 ELSE 0 END) AS total_nao_realizados
    FROM execucao_habito
    GROUP BY codigo_habito
)
SELECT c.nome_competicao AS "Competição",
       h.nome_habito AS "Hábito",
       COALESCE(r.total_realizados, 0) AS "Quantidade de realizações",
       COALESCE(r.total_nao_realizados, 0) AS "Quantidade de não realizações",
       ROUND(100.0 * r.total_realizados / NULLIF(r.total_registros, 0), 2) AS "Percentual de cumprimento"
FROM habito h
JOIN competicao c ON c.codigo_competicao = h.codigo_competicao
LEFT OUTER JOIN resumo_habitos r ON r.codigo_habito = h.codigo_habito
ORDER BY c.codigo_competicao, h.nome_habito;


/*
Antes da criação do índice composto, o PostgreSQL utilizou Hash Right Semi Join, Seq Scan e uma subconsulta com Aggregate 
para calcular a média de pontuação de cada competição, apresentando custo estimado de 14.50..1152.64 e tempo de execução de 0,241 ms.
Após a criação do índice, o plano passou a utilizar Hash Semi Join, mantendo as varreduras sequenciais e o cálculo da média por
subconsulta. O custo estimado passou para 17.93..30.51, com tempo de execução de 0,309 ms.
Apesar da redução do custo estimado, não foi identificada melhoria de desempenho decorrente da utilização do índice,
pois ele não foi utilizado. A escolha pela varredura sequencial pode estar relacionada ao pequeno volume de registros.
A diferença nos custos pode estar associada à atualização das estatísticas do banco de dados.
*/
Explain
SELECT u.nome_usuario
FROM usuario u
WHERE u.codigo_usuario IN (
    SELECT cd.codigo_usuario
    FROM controle_diario cd
    WHERE cd.pontos_participante > (
        SELECT AVG(cd2.pontos_participante)
        FROM controle_diario cd2
        WHERE cd2.codigo_competicao = cd.codigo_competicao
    )
);

EXPLAIN analyze
SELECT u.nome_usuario
FROM usuario u
WHERE u.codigo_usuario IN (
    SELECT cd.codigo_usuario
    FROM controle_diario cd
    WHERE cd.pontos_participante > (
        SELECT AVG(cd2.pontos_participante)
        FROM controle_diario cd2
        WHERE cd2.codigo_competicao = cd.codigo_competicao
    )
);
