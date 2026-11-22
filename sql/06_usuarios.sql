-- Letra e 
-- Crie um novo usuário e conceda privilégios de inserção sobre a view que permite inserção. - MARI
-- Executar após 05_views.sql com uma conta autorizada a criar roles e conceder acesso.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'coordenador_competicao') THEN
        EXECUTE 'CREATE ROLE coordenador_competicao WITH LOGIN';
    END IF;
END
$$;

GRANT USAGE ON SCHEMA public TO coordenador_competicao;
GRANT INSERT ON leituraV TO coordenador_competicao;

-- Conceda privilégios de consulta sobre as demais views. Mostre os acessos.
GRANT SELECT ON ranking_competicaoV, desempenho_participanteV TO coordenador_competicao;

SELECT grantee, table_schema, table_name, privilege_type
FROM information_schema.table_privileges
WHERE grantee = 'coordenador_competicao'
ORDER BY table_schema, table_name, privilege_type;

