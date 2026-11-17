-- Letra c 
-- Identifique consultas com potencial de otimização. Crie 3 índices justificando sua escolha. Ao menos um índice deve ser composto.
-- Criar 2 indices simples - MARI 
-- (Facilita a busca de notificações recebidas por usuário; a PK começa por codigo_notificacao.)
Create index idx_recebimento_usuario on recebimento(codigo_usuario);
-- (Facilita a busca dos hábitos de uma competição; o UNIQUE começa por nome_habito.)
Create index idx_habito_competicao on habito(codigo_competicao);

-- Criar 1 indice composto - LUCA
-- (Facilita o cálculo da média de pontos dos controles de uma competição na subconsulta de pontuação acima da média.)
-- codigo_competicao vem primeiro porque é o filtro de igualdade da subconsulta.
-- pontos_participante vem depois porque é o valor usado no AVG e fica disponível no próprio índice.
-- Isso pode permitir index-only scan, dependendo da visibilidade das linhas; não elimina a leitura dos pontos da competição.
-- O UNIQUE existente é (codigo_usuario, codigo_competicao, data), com outra coluna inicial e sem os pontos.
-- Não criar também um índice simples em codigo_competicao sem demonstrar necessidade: este composto já possui esse prefixo.
-- A consulta acima da média retorna agora codigo_usuario, conforme a correção registrada em docs/corrigir.md.
Create index idx_controle_competicao_pontos on controle_diario(codigo_competicao, pontos_participante);

-- Outros índices sugeridos para avaliação (não são executados)

-- Falha é ligada ao controle no ranking, no total de pontos perdidos,
-- na consulta de usuários com falhas e no histórico. O UNIQUE uq_falha_controle
-- agora já cria o índice em codigo_controle_diario; não criar outro índice simples nessa coluna.
-- Justificativa também possui UNIQUE(codigo_controle_diario), que já cria seu índice.

-- Busca das penalidades de cada falha no histórico. A PK de Sancao começa por codigo_penalidade.
-- Create index idx_sancao_falha on sancao(codigo_falha);

-- Filtro por competição na consulta UNION de participantes e criadores.
-- A PK de Participacao começa por codigo_usuario, não por codigo_competicao.
-- Create index idx_participacao_competicao on participacao(codigo_competicao);

-- Filtro BETWEEN por data na consulta de notificações recebidas.
-- idx_recebimento_usuario não atende diretamente ao intervalo de datas sem filtro de usuário.
-- Create index idx_recebimento_data on recebimento(data_criacao);

-- Prioridade menor: junção por categoria no relatório de horas exercitadas.
-- A PK de Classificacao_exercicio começa por codigo_habito. Como os relatórios atuais
-- agregam todas as categorias, uma leitura sequencial pode ser melhor que este índice.
-- Create index idx_classificacao_categoria on classificacao_exercicio(codigo_categoria);
