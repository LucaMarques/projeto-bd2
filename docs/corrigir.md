# Correções para análise

Este documento reúne explicações e propostas para revisão. Nenhuma sugestão abaixo foi aplicada aos arquivos SQL ou aos modelos.

## Falhas e justificativas por controle diário

Origem: [definições das tabelas](../sql/01_tabelas.sql) e [view de ranking](../sql/05_views.sql).

Os modelos indicam que cada controle diário pode ter zero ou uma falha e zero ou uma justificativa. No SQL, a chave primária identifica cada falha ou justificativa, enquanto a chave estrangeira apenas garante que o controle referenciado exista. Ela não impede que dois registros apontem para o mesmo controle.

### Código atual

```sql
Create table Justificativa(
		codigo_justificativa SERIAL NOT NULL,
		descricao_justificativa VARCHAR(100) NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		CONSTRAINT pk_justificativa PRIMARY KEY(codigo_justificativa),
		CONSTRAINT fk_justificativa_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario)
);

Create table Falha(
		codigo_falha SERIAL NOT NULL,
		qtd_habitos_nao_realizados INTEGER NOT NULL,
		pontos_perdidos INTEGER NOT NULL,
		codigo_controle_diario INTEGER NOT NULL,
		data_falha DATE NOT NULL,
		CONSTRAINT pk_falha PRIMARY KEY(codigo_falha),
		CONSTRAINT fk_falha_controle FOREIGN KEY(codigo_controle_diario) REFERENCES Controle_diario(codigo_controle_diario),
		CONSTRAINT ck_falha_qtd CHECK (qtd_habitos_nao_realizados > 0),
		CONSTRAINT ck_falha_pontos CHECK (pontos_perdidos >= 0)
);
```

Se um controle tiver 30 pontos conquistados e duas falhas de 10 pontos perdidos cada, o LEFT JOIN da view produzirá duas linhas para esse controle. A soma dos pontos conquistados será 60, e o resultado final será 40, quando a conta sem duplicação seria 30 − 20 = 10. A quantidade de hábitos cumpridos também será duplicada. Justificativas não participam dessa view, mas apresentam o mesmo problema de cardinalidade na tabela.

### Sugestão para manter a cardinalidade dos modelos

Adicionar unicidade ao código do controle em cada tabela:

```sql
ALTER TABLE Falha
    ADD CONSTRAINT uq_falha_controle UNIQUE (codigo_controle_diario);

ALTER TABLE Justificativa
    ADD CONSTRAINT uq_justificativa_controle UNIQUE (codigo_controle_diario);
```

Isso permite zero ou um registro de cada tipo por controle, sem obrigar todo controle a ter falha ou justificativa. Antes de aplicar, conferir se existem controles com registros duplicados, pois esses dados impediriam a criação das constraints.

Se a decisão futura for permitir várias falhas por controle, os modelos precisarão ser ajustados e a view deverá agregar as falhas por controle antes de juntá-las aos controles diários. Usar SUM(DISTINCT pontos_participante) não resolve: controles diferentes podem ter a mesma pontuação e devem ser somados separadamente.

## Consulta de pontuação acima da média

Origem: [consultas](../sql/03_consultas.sql).

### Código atual

```sql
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
```

O lado esquerdo do IN é o código do usuário, mas a subconsulta retorna códigos de competição. Como ambos são inteiros, a consulta pode executar e apresentar resultados sem relação com o usuário que obteve a pontuação.

### Sugestão de correção

Retornar cd.codigo_usuario na subconsulta, mantendo o restante da lógica:

```sql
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
```

A interpretação preservada é: listar usuários com pelo menos um registro diário acima da média de pontos dos registros diários da respectiva competição. Não é uma comparação do total acumulado por participante nem uma média restrita ao mesmo dia.

## Hábitos nunca realizados

Origem: [consultas](../sql/03_consultas.sql).

### Código atual

```sql
-- (Lista os hábitos que nunca foram executados em nenhum controle diário)
Select h.nome_habito AS "Hábito nunca realizado"
From habito h left outer join execucao_habito eh on eh.codigo_habito = h.codigo_habito
Where eh.codigo_habito IS NULL;
```

Essa consulta retorna apenas hábitos sem qualquer linha em Execucao_habito. Se um hábito tiver somente registros com habito_foi_realizado = FALSE, ele será excluído, apesar de nunca ter sido realizado.

### Sugestão de correção

Manter o LEFT OUTER JOIN, restringindo a junção aos registros de realização:

```sql
-- (Lista os hábitos que nunca foram executados em nenhum controle diário)
Select h.nome_habito AS "Hábito nunca realizado"
From habito h left outer join execucao_habito eh
    on eh.codigo_habito = h.codigo_habito
    and eh.habito_foi_realizado = TRUE
Where eh.codigo_habito IS NULL;
```

Assim, entram os hábitos sem registros e os que possuem apenas registros falsos. Se existir ao menos um registro verdadeiro, o hábito não aparece. A condição de realização fica no ON para preservar as linhas sem correspondência.

## Categorias de exercício: relação muitos para muitos

Decisão confirmada: um exercício pode ter muitas categorias e uma categoria pode ter muitos exercícios.

Origem: [definições das tabelas](../sql/01_tabelas.sql).

### Código atual

```sql
Create table Exercicio(
		codigo_habito INTEGER NOT NULL,
		horas_exercitadas REAL NOT NULL,
		codigo_categoria INTEGER NOT NULL,
		CONSTRAINT pk_exercicio PRIMARY KEY(codigo_habito),
		CONSTRAINT fk_exercicio_habito FOREIGN KEY(codigo_habito) REFERENCES Habito(codigo_habito),
		CONSTRAINT fk_exercicio_categoria FOREIGN KEY(codigo_categoria) REFERENCES Categoria_exercicio(codigo_categoria),
		CONSTRAINT ck_exercicio_horas CHECK (horas_exercitadas >= 0)
);

Create table Classificacao_exercicio(
		codigo_habito INTEGER NOT NULL,
		codigo_categoria INTEGER NOT NULL,
		CONSTRAINT pk_classificacao_exercicio PRIMARY KEY(codigo_habito, codigo_categoria),
		CONSTRAINT fk_classificacao_exercicio_habito FOREIGN KEY(codigo_habito) REFERENCES Exercicio(codigo_habito),
		CONSTRAINT fk_classificacao_exercicio_categoria FOREIGN KEY(codigo_categoria) REFERENCES Categoria_exercicio(codigo_categoria)
);
```

Classificacao_exercicio já representa a relação muitos para muitos. A coluna codigo_categoria em Exercicio exige adicionalmente uma categoria direta, que pode discordar das associações. Não foi definida uma categoria principal que justificasse esse segundo vínculo.

### Sugestão para análise

Concentrar as associações em Classificacao_exercicio e remover, em uma alteração futura, a coluna codigo_categoria e sua chave estrangeira de Exercicio. Essa mudança também exigiria ajustar o INSERT de Exercicio e o modelo lógico, além de conferir se todas as categorias diretas já estão representadas na tabela associativa. Não há alteração proposta para a cardinalidade muitos para muitos.

## Pontos resolvidos ou adiados

A fusão 1:1 de Pontuação com Controle_diario, o significado de regras_penalidade, a descrição obrigatória da foto e as senhas de exemplo foram esclarecidos no [README](../README.md). Não são pedidos de correção nesta etapa.

Convites e automações são funcionalidades futuras. A cobertura dos hábitos por controle e os valores dos inserts serão revisados quando a aplicação for trabalhada, inclusive sua coerência com o limiar de exercícios não realizados para caracterizar falha.
