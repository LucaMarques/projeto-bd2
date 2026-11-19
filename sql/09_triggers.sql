-- Letra g
-- Trigger de auditoria e outro trigger - MARI


-- Trigger deve ser usado para garantir uma regra de integridade ou automatizar uma regra de negócio.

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

