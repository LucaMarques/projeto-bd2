-- Letra c 
-- Identifique consultas com potencial de otimização. Crie 3 índices justificando sua escolha. Ao menos um índice deve ser composto.
-- Criar 2 indices simples - MARI 
Create index idx_recebimento_usuario on recebimento(codigo_usuario);
Create index idx_habito_competicao on habito(codigo_competicao);

-- Criar 1 indice composto - LUCA

