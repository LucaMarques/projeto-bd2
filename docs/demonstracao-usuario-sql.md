# Teste de permissões com um novo usuário PostgreSQL

Em 02/12/2026, testamos no banco `habitos` quais operações um usuário novo consegue realizar antes e depois de receber os privilégios de coordenador. Toda a sequência ocorreu na mesma conexão: usamos `SET LOCAL ROLE` para testar as permissões do usuário, sem simular um login no app.

### 1. Criamos o usuário de teste

```sql
BEGIN;
CREATE USER demo_habitarena_bd2;
SET LOCAL ROLE demo_habitarena_bd2;
SELECT current_user;
```

**Resultado:** o PostgreSQL criou o usuário e a consulta retornou `demo_habitarena_bd2`, confirmando a identidade usada no teste.

### 2. Tentamos consultar o ranking antes da concessão

```sql
SAVEPOINT antes;
SELECT count(*) FROM ranking_competicaoV;
```

**Resultado:** `42501 — permission denied for view ranking_competicaov`. O usuário existia, mas ainda não podia consultar o ranking.

### 3. Concedemos os privilégios

```sql
ROLLBACK TO antes;
RESET ROLE;
GRANT USAGE ON SCHEMA public TO demo_habitarena_bd2;
GRANT SELECT ON ranking_competicaoV, desempenho_participanteV TO demo_habitarena_bd2;
GRANT INSERT ON leituraV TO demo_habitarena_bd2;
SET LOCAL ROLE demo_habitarena_bd2;
```

**Resultado:** voltamos ao ponto anterior ao erro sem perder o usuário criado. Com o papel original da sessão, os três comandos `GRANT` foram aceitos. Depois voltamos a usar a identidade do novo usuário.

### 4. Repetimos a consulta e testamos a segunda view

```sql
SELECT count(*) FROM ranking_competicaoV;       -- 24
SELECT count(*) FROM desempenho_participanteV;  -- 34
```

**Resultado:** a mesma consulta ao ranking que antes falhou retornou **24**. A view de desempenho também ficou acessível e retornou **34** na contagem.

### 5. Inserimos uma leitura pela view e tentamos ler a tabela

```sql
INSERT INTO leituraV VALUES (5, 'Livro de teste', 1);
SELECT * FROM leitura LIMIT 1;
```

**Resultado:** o banco inseriu **1 linha** pela view. Já a consulta direta retornou `42501 — permission denied for table leitura`. A permissão para cadastrar a leitura não deu acesso de consulta à tabela.

### 6. Desfizemos o teste e conferimos o estado final

```sql
ROLLBACK;
SELECT current_user,
       (SELECT count(*) FROM pg_roles WHERE rolname = 'demo_habitarena_bd2') AS usuarios_teste,
       (SELECT count(*) FROM leitura WHERE codigo_habito = 5) AS leituras;
```

| current_user | usuarios_teste | leituras |
| --- | ---: | ---: |
| habitos | 0 | 0 |

O rollback restaurou a identidade inicial. Nem o usuário temporário nem a leitura de teste permaneceram no banco.
