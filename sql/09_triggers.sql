-- Letra g
-- Trigger de auditoria e outro trigger - MARI


-- Trigger de auditoria para registrar no histórico as alterações realizadas na tabela habito
Create table IF NOT EXISTS log_habito (
    codigo_log SERIAL PRIMARY KEY,
    codigo_habito INTEGER,
    nome_antigo VARCHAR(100),
    nome_novo VARCHAR(100),
    operacao VARCHAR(10),
    data_alteracao TIMESTAMP,
    descricao_antiga VARCHAR(100),
    descricao_nova VARCHAR(100),
    competicao_antiga INTEGER,
    competicao_nova INTEGER,
    usuario_banco TEXT
);

Create or replace function log_habito_update()
RETURNS TRIGGER AS $$
BEGIN 
    INSERT INTO log_habito (codigo_habito, nome_antigo, nome_novo, operacao, data_alteracao, descricao_antiga, descricao_nova, competicao_antiga, competicao_nova, usuario_banco)
        VALUES (OLD.codigo_habito, OLD.nome_habito, NEW.nome_habito, 'update', CURRENT_TIMESTAMP, OLD.descricao_habito, NEW.descricao_habito, OLD.codigo_competicao, NEW.codigo_competicao, CURRENT_USER);
    
    return new;
END;
$$
LANGUAGE PLPGSQL;

Create or replace TRIGGER tg_habito_update
    AFTER UPDATE ON habito
    FOR each row
    EXECUTE FUNCTION log_habito_update();

-- Trigger para garantir que os hábitos registrados como executados pertençam à mesma competição do controle diário associado - MARI
Create or replace function verificar_competicao_habito()
RETURNS TRIGGER 
LANGUAGE plpgsql
AS $$
DECLARE 
    v_competicao_habito INTEGER;
    v_competicao_controle INTEGER;
BEGIN
    BEGIN 
	    Select codigo_competicao
	    Into strict v_competicao_habito
	    From habito
    Where codigo_habito = new.codigo_habito FOR SHARE;
	
	    Select codigo_competicao
	    Into strict v_competicao_controle 
	    From controle_diario
    Where codigo_controle_diario = new.codigo_controle_diario FOR SHARE;
	
	    IF v_competicao_habito <> v_competicao_controle THEN
	        RAISE EXCEPTION 'Erro: hábito e controle diário pertencem a competições diferentes.';
	    END IF;
	EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE EXCEPTION 'Erro: hábito ou controle diário não encontrado.';
        WHEN OTHERS THEN
			RAISE EXCEPTION 'Erro inesperado: %', SQLERRM;
    END;

    RETURN NEW;
END;
$$;

Create or replace TRIGGER trg_verificar_competicao_habito
    BEFORE INSERT OR UPDATE ON execucao_habito
    FOR EACH ROW
    EXECUTE FUNCTION verificar_competicao_habito();

-- FOR SHARE bloqueia alterações/exclusões concorrentes das linhas consultadas
-- até o fim da transação, mantendo a competição estável durante a validação.
CREATE OR REPLACE FUNCTION impedir_troca_competicao_com_execucoes()
RETURNS TRIGGER LANGUAGE plpgsql AS $$
BEGIN
    IF NEW.codigo_competicao IS DISTINCT FROM OLD.codigo_competicao THEN
        IF TG_TABLE_NAME = 'habito' THEN
            IF EXISTS (SELECT 1 FROM execucao_habito WHERE codigo_habito = OLD.codigo_habito) THEN
                RAISE EXCEPTION 'Não é permitido trocar a competição de um hábito com execuções.';
            END IF;
        ELSE
            IF EXISTS (SELECT 1 FROM execucao_habito WHERE codigo_controle_diario = OLD.codigo_controle_diario) THEN
                RAISE EXCEPTION 'Não é permitido trocar a competição de um controle com execuções.';
            END IF;
        END IF;
    END IF;
    RETURN NEW;
END$$;

CREATE OR REPLACE TRIGGER trg_impedir_troca_competicao_habito
BEFORE UPDATE OF codigo_competicao ON habito
FOR EACH ROW EXECUTE FUNCTION impedir_troca_competicao_com_execucoes();

CREATE OR REPLACE TRIGGER trg_impedir_troca_competicao_controle
BEFORE UPDATE OF codigo_competicao ON controle_diario
FOR EACH ROW EXECUTE FUNCTION impedir_troca_competicao_com_execucoes();



-- Valida a data do controle e marca automaticamente registros retroativos.
Create or replace function validar_data_controle_diario()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    competicao RECORD;
BEGIN
    Select data_inicio, data_fim, limite_registro_retroativo INTO competicao
    From competicao
    Where codigo_competicao = NEW.codigo_competicao;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Competição inexistente.';
    END IF;

    IF NEW.data < competicao.data_inicio OR NEW.data > competicao.data_fim THEN
        RAISE EXCEPTION 'A data do controle deve estar dentro do período da competição.';
    END IF;

    IF NEW.data > CURRENT_DATE THEN
        RAISE EXCEPTION 'Não é permitido registrar uma data futura.';
    END IF;

    IF CURRENT_DATE - NEW.data > competicao.limite_registro_retroativo THEN
        RAISE EXCEPTION 'O registro ultrapassa o limite retroativo da competição.';
    END IF;

    NEW.registro_retroativo := NEW.data < CURRENT_DATE;
    RETURN NEW;
END$$;

-- Impede datas inválidas ao inserir ou alterar a data, a competição ou a marca retroativa.
Create or replace trigger trg_validar_data_controle_diario
BEFORE INSERT OR UPDATE OF data, codigo_competicao, registro_retroativo ON controle_diario
FOR EACH ROW EXECUTE FUNCTION validar_data_controle_diario();

-- Notifica os participantes ativos quando um controle diário passa a concluído.
Create or replace function notificar_controle_concluido()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    notificacao INTEGER;
BEGIN
    IF NOT NEW.status THEN
        RETURN NEW;
    END IF;

    IF TG_OP = 'UPDATE' THEN
        IF OLD.status THEN
            RETURN NEW;
        END IF;
    END IF;

    Insert into notificacao (descricao_notificacao, codigo_competicao)
    Values (format('Usuário %s concluiu os hábitos de %s.', NEW.codigo_usuario, NEW.data),
            NEW.codigo_competicao)
    Returning codigo_notificacao INTO notificacao;

    Insert into recebimento (codigo_notificacao, codigo_usuario, data_criacao)
    Select notificacao, p.codigo_usuario, CURRENT_DATE
    From participacao p
    Where p.codigo_competicao = NEW.codigo_competicao
      AND p.status_de_participacao = TRUE;

    RETURN NEW;
END$$;

-- Envia a notificação ao inserir um controle concluído ou mudar seu status para concluído.
Create or replace trigger trg_notificar_controle_concluido
AFTER INSERT OR UPDATE OF status ON controle_diario
FOR EACH ROW EXECUTE FUNCTION notificar_controle_concluido();

