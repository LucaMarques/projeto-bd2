-- Letra c 
-- (Facilita a busca de notificações recebidas por data_criacao)
Create index idx_recebimento_data on recebimento(data_criacao);
-- (Facilita a busca da participação em uma competição)
Create index idx_participacao_competicao on participacao(codigo_competicao);

-- (Facilita o cálculo da média de pontos dos controles de uma competição na subconsulta de pontuação acima da média.)
-- codigo_competicao vem primeiro porque é o filtro de igualdade da subconsulta.
-- pontos_participante vem depois porque é o valor usado no AVG e fica disponível no próprio índice.
-- Isso pode permitir index-only scan, dependendo da visibilidade das linhas; não elimina a leitura dos pontos da competição.
-- O UNIQUE existente é (codigo_usuario, codigo_competicao, data), com outra coluna inicial e sem os pontos.
-- Não criar também um índice simples em codigo_competicao sem demonstrar necessidade: este composto já possui esse prefixo.
-- A consulta acima da média retorna agora codigo_usuario, conforme a correção registrada em docs/corrigir.md.
Create index idx_controle_competicao_pontos on controle_diario(codigo_competicao, pontos_participante);

-- Índices adicionais e sugestões para avaliação

-- Falha é ligada ao controle no ranking, no total de pontos perdidos,
-- na consulta de usuários com falhas e no histórico. O UNIQUE uq_falha_controle
-- agora já cria o índice em codigo_controle_diario; não criar outro índice simples nessa coluna.
-- Justificativa também possui UNIQUE(codigo_controle_diario), que já cria seu índice.

-- Busca das penalidades de cada falha no histórico. A PK de Sancao começa por codigo_penalidade.
-- Create index idx_sancao_falha on sancao(codigo_falha);

-- Filtro por competição na consulta UNION de participantes e criadores.
-- A PK de Participacao começa por codigo_usuario, não por codigo_competicao.
Create index idx_participacao_competicao on participacao(codigo_competicao);

-- Acelera a busca das execuções de cada controle no percentual de cumprimento; a PK começa por codigo_habito.
Create index idx_execucao_controle on execucao_habito(codigo_controle_diario);

-- Filtro BETWEEN por data na consulta de notificações recebidas.
-- idx_recebimento_usuario não atende diretamente ao intervalo de datas sem filtro de usuário.
-- Create index idx_recebimento_data on recebimento(data_criacao);
-- letra c
/*
Antes da criação do índice, o PostgreSQL utilizou `Hash Join` para relacionar as tabelas e `Seq Scan` para percorrer os registros, 
apresentando custo estimado de 16.44..32.22 e tempo de execução de 0,087 ms. Após a criação do índice, o plano permaneceu igual, 
com tempo de execução de 0,193 ms. 
O índice não foi utilizado, pois a consulta filtra os registros pela data de criação, enquanto o índice foi criado sobre o código do usuário. 
Além disso, a pequena quantidade de registros pode tornar a leitura sequencial mais vantajosa.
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
Antes da criação do índice composto, o PostgreSQL utilizou `Hash Right Semi Join`, `Seq Scan` e uma subconsulta com `Aggregate` 
para calcular a média de pontuação de cada competição, apresentando tempo de execução de 0,241 ms. 
Após a criação do índice, o plano passou a utilizar `Hash Semi Join`, mantendo as varreduras sequenciais
e o cálculo da média por subconsulta, com tempo de execução de 0,309 ms. 
Portanto, não foi identificada melhoria de desempenho decorrente da utilização do índice,
possivelmente devido ao pequeno volume de registros da tabela.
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
