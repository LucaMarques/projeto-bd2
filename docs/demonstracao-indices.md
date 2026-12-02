# Teste dos seis índices do HabitArena — 02/12/2026

**Resultado:** com a carga de demonstração, o PostgreSQL leu as tabelas inteiras nas seis consultas. Depois de acrescentar 50.000 linhas por tabela, cinco consultas usaram o índice esperado. A sexta preferiu a chave primária.

### 1. Medição com a carga atual

Dentro de uma transação, copiamos os dados para quatro tabelas temporárias com os mesmos nomes, preservando os índices de chave primária e de unicidade. “Sem índices” neste teste significa **sem os seis índices adicionais do script final**, não sem as chaves. Não removemos índices das tabelas do app.

Executamos `ANALYZE` nas cópias e medimos cada consulta com `EXPLAIN (ANALYZE, BUFFERS, FORMAT JSON)`. Repetimos as mesmas consultas após criar os seis índices. Estes foram os comandos medidos:

```sql
-- A: notificações recebidas por um usuário
SELECT * FROM recebimento WHERE codigo_usuario = 1;
-- B: recebimentos no período
SELECT * FROM recebimento WHERE data_criacao BETWEEN DATE '2026-08-31' AND DATE '2026-10-31';
-- C: hábitos de uma competição
SELECT * FROM habito WHERE codigo_competicao = 1;
-- D: execuções realizadas de um hábito
SELECT count(*) FROM execucao_habito WHERE codigo_habito = 1 AND habito_foi_realizado;
-- E: média de pontos de uma competição
SELECT avg(pontos_participante) FROM controle_diario WHERE codigo_competicao = 1;
-- F: execuções de um controle diário
SELECT * FROM execucao_habito WHERE codigo_controle_diario = 1;
```

### 2. Repetição com dados sintéticos

Como todas as consultas escolheram `Seq Scan`, retiramos os seis índices das cópias. Um loop PL/pgSQL (`FOR i IN 1..100 LOOP`) inseriu 500 linhas por tabela a cada volta, usando `generate_series(1,500)`. Repetimos usuários e competições sintéticos (códigos 101 a 600) e geramos recebimentos com datas anteriores ao período consultado. Assim, o volume cresceu, mas os filtros continuaram selecionando poucas linhas. Atualizamos as estatísticas e repetimos a comparação sem e com os índices, sem forçar o plano.

| Tabela | Carga atual | Após o loop |
| --- | ---: | ---: |
| Recebimento | 71 | 50.071 |
| Hábito | 31 | 50.031 |
| Execução de hábito | 91 | 50.091 |
| Controle diário | 25 | 50.025 |

### 3. Resultados observados

Os tempos são de execução da consulta inteira, em milissegundos. Na carga pequena, o acesso foi sequencial antes e depois; na carga ampliada, a tabela indica também qual índice o plano escolheu.

| Consulta | Pequena: sem → com (ms) | Ampliada: sem índices adicionais | Ampliada: com índices adicionais |
| --- | ---: | --- | --- |
| A | 0,020 → 0,011 | Seq Scan · 3,157 ms | Bitmap Index Scan em `idx_recebimento_usuario` · 0,023 ms |
| B | 0,054 → 0,012 | Seq Scan · 1,807 ms | Bitmap Index Scan em `idx_recebimento_data` · 0,059 ms |
| C | 0,016 → 0,039 | Bitmap Index Scan no índice UNIQUE de nome e competição · 1,151 ms | Bitmap Index Scan em `idx_habito_competicao` · 0,029 ms |
| D | 0,032 → 0,022 | Bitmap Index Scan na chave primária · 0,075 ms | Bitmap Index Scan na **mesma chave primária** · 0,037 ms |
| E | 0,029 → 0,026 | Seq Scan · 2,060 ms | Bitmap Index Scan em `idx_controle_competicao_pontos` · 0,051 ms |
| F | 0,013 → 0,014 | Seq Scan · 2,742 ms | Index Scan em `idx_execucao_controle` · 0,036 ms |

Na consulta D, o índice composto `idx_execucao_habito_realizado` estava disponível, mas não foi escolhido: a chave primária já começa pelo código do hábito. Portanto, não atribuímos a diferença de tempo nessa consulta ao índice adicional, pois tempos podem variar com o cache.