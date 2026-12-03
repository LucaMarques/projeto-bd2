-- (Cria uma procedure que registra uma notificação de determinada competição e associa seu recebimento a um participante ativo.)
-- Justificativa: permite enviar notificações individualmente, verificando a existência do usuário, da competição e sua participação.
Create or replace procedure enviar_notificacao(
    p_descricao VARCHAR,
    p_cod_competicao INTEGER,
    p_cod_usuario INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_notificacao INTEGER;
    v_status BOOLEAN;
    v_cod_usuario INTEGER;
    v_cod_competicao INTEGER;
BEGIN
    BEGIN
        BEGIN
            Select codigo_usuario
            Into strict v_cod_usuario
            From usuario
            Where codigo_usuario = p_cod_usuario;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE NOTICE 'Erro: Usuário não encontrado.' USING ERRCODE = SQLSTATE;
                RETURN;
            WHEN OTHERS THEN
                RAISE NOTICE 'Erro inesperado: %', SQLERRM USING ERRCODE = SQLSTATE;
                RETURN;
        END;

        BEGIN
            Select codigo_competicao
            Into strict v_cod_competicao
            From competicao
            Where codigo_competicao = p_cod_competicao;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE NOTICE 'Erro: Competição não encontrada.' USING ERRCODE = SQLSTATE;
                RETURN;
            WHEN OTHERS THEN
                RAISE NOTICE 'Erro inesperado: %', SQLERRM USING ERRCODE = SQLSTATE;
                RETURN;
        END;

        Select p.status_de_participacao INTO v_status
        From participacao p
        Where p.codigo_usuario = p_cod_usuario
          and p.codigo_competicao = p_cod_competicao;

        IF NOT FOUND OR v_status IS NOT TRUE THEN
            RAISE EXCEPTION 'Usuário não participa ativamente da competição.' USING ERRCODE = 'P1003';
        END IF;

        Insert into notificacao (descricao_notificacao, codigo_competicao) values (p_descricao, p_cod_competicao)
        Returning codigo_notificacao into v_notificacao;

        Insert into recebimento (codigo_notificacao, codigo_usuario, data_criacao) values (v_notificacao, p_cod_usuario, CURRENT_DATE);

    EXCEPTION
        WHEN unique_violation THEN
            RAISE NOTICE 'Erro: registro duplicado.' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN foreign_key_violation THEN
            RAISE NOTICE 'Erro: usuário ou competição inválido.' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN not_null_violation THEN
            RAISE NOTICE 'Erro: campo obrigatório não informado!' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN check_violation THEN
            RAISE NOTICE 'Erro: alguma restrição CHECK foi violada!' USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN SQLSTATE 'P1003' THEN
            RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
            RETURN;
        WHEN others THEN
            RAISE NOTICE 'Erro ao enviar notificação: %', SQLERRM USING ERRCODE = SQLSTATE;
            RETURN;
    END;

    COMMIT;
    RAISE NOTICE 'Notificação enviada com sucesso.';
END$$;


CALL enviar_notificacao('Lembrete para registrar os hábitos', 1, 1);

-- (Cria uma procedure que registra o controle diário de um participante, incluindo as execuções dos hábitos da competição e a atualização
-- da quantidade de hábitos cumpridos e da pontuação conquistada.)
-- Justificativa: centraliza o registro das atividades diárias, garantindo a consistência entre o controle diário e as execuções
-- dos hábitos. Cada hábito cumprido corresponde a 10 pontos.
CREATE OR REPLACE PROCEDURE registrar_controle_diario(
    p_codigo_usuario INTEGER,
    p_codigo_competicao INTEGER,
    p_data DATE,
    p_descricao_comprovacao TEXT,
    p_habitos_cumpridos INTEGER[],
    p_imagem_comprovacao TEXT DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_controle INTEGER;
    v_habitos INTEGER[];
    v_quantidade INTEGER;
    v_participacao participacao%ROWTYPE;
BEGIN
    IF p_data IS NULL OR p_descricao_comprovacao IS NULL
       OR btrim(p_descricao_comprovacao) = '' THEN
        RAISE EXCEPTION 'Informe a data e uma descrição de comprovação não vazia.' USING ERRCODE = 'P1004';
    END IF;
    IF p_habitos_cumpridos IS NULL
       OR EXISTS (SELECT 1 FROM unnest(p_habitos_cumpridos) AS h(id) WHERE id IS NULL) THEN
        RAISE EXCEPTION 'Informe um array sem valores nulos; use ARRAY[]::INTEGER[] se nenhum hábito foi cumprido.' USING ERRCODE = 'P1004';
    END IF;
    SELECT COUNT(DISTINCT id) INTO v_quantidade FROM unnest(p_habitos_cumpridos) AS h(id);
    IF v_quantidade <> cardinality(p_habitos_cumpridos) THEN
        RAISE EXCEPTION 'A lista de hábitos cumpridos contém duplicatas.' USING ERRCODE = 'P1004';
    END IF;

    SELECT * INTO v_participacao FROM participacao
    WHERE codigo_usuario = p_codigo_usuario AND codigo_competicao = p_codigo_competicao
    FOR SHARE;
    IF NOT FOUND OR NOT v_participacao.status_de_participacao THEN
        RAISE EXCEPTION 'Usuário não participa ativamente da competição.' USING ERRCODE = 'P1004';
    END IF;
    IF p_data < v_participacao.data_entrada THEN
        RAISE EXCEPTION 'A data do controle não pode anteceder a entrada na competição.' USING ERRCODE = 'P1004';
    END IF;

    LOCK TABLE habito IN SHARE MODE;
    SELECT array_agg(codigo_habito ORDER BY codigo_habito) INTO v_habitos
    FROM habito WHERE codigo_competicao = p_codigo_competicao;
    IF v_habitos IS NULL THEN
        RAISE EXCEPTION 'A competição não possui hábitos cadastrados.' USING ERRCODE = 'P1004';
    END IF;
    IF NOT p_habitos_cumpridos <@ v_habitos THEN
        RAISE EXCEPTION 'Todos os hábitos informados devem pertencer à competição.' USING ERRCODE = 'P1004';
    END IF;

    INSERT INTO controle_diario (data, status, registro_retroativo,
        descricao_comprovacao, imagem_comprovacao, qtd_habitos_cumpridos,
        pontos_participante, codigo_usuario, codigo_competicao)
    VALUES (p_data, FALSE, FALSE, p_descricao_comprovacao, p_imagem_comprovacao,
        0, 0, p_codigo_usuario, p_codigo_competicao)
    RETURNING codigo_controle_diario INTO v_controle;

    INSERT INTO execucao_habito (codigo_habito, codigo_controle_diario, habito_foi_realizado)
    SELECT id, v_controle, id = ANY(p_habitos_cumpridos)
    FROM unnest(v_habitos) AS h(id);

    UPDATE controle_diario
    SET qtd_habitos_cumpridos = v_quantidade,
        pontos_participante = v_quantidade * 10,
        status = TRUE
    WHERE codigo_controle_diario = v_controle;
EXCEPTION
    WHEN SQLSTATE 'P1004' OR raise_exception THEN
        RAISE NOTICE '%', SQLERRM USING ERRCODE = SQLSTATE;
    WHEN OTHERS THEN
        RAISE NOTICE 'Erro ao registrar o controle diário: %', SQLERRM USING ERRCODE = SQLSTATE;
END$$;

-- Exemplo: usuário 5, competição 5, somente o hábito 14 cumprido.
CALL registrar_controle_diario(5, 5, CURRENT_DATE, 'Estudo realizado.', ARRAY[14]);

