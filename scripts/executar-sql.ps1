param(
    [switch]$IncluirCargaRica
)

$ErrorActionPreference = 'Stop'

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    throw 'Docker não encontrado. Instale e inicie o Docker Desktop com suporte a containers Linux.'
}

$composeFile = Join-Path (Split-Path $PSScriptRoot -Parent) 'compose.yaml'

docker compose -f $composeFile up -d --wait postgres
if ($LASTEXITCODE -ne 0) {
    throw 'Não foi possível iniciar o PostgreSQL.'
}

docker compose -f $composeFile exec -T postgres psql -X -U habitos -d habitos --set=ON_ERROR_STOP=1 --single-transaction --file=/sql/01_tabelas.sql --file=/sql/02_inserts.sql
if ($LASTEXITCODE -ne 0) {
    throw 'A criação das tabelas ou a carga básica falhou. A transação foi revertida.'
}

$arquivosObjetos = @(
    '--file=/sql/04_indices.sql'
    '--file=/sql/05_views.sql'
    '--file=/sql/06_usuarios.sql'
    '--file=/sql/07_funcoes.sql'
    '--file=/sql/09_triggers.sql'
)

if ($IncluirCargaRica) {
    $arquivosObjetos = @('--file=/sql/10_carga_rica.sql') + $arquivosObjetos
}

docker compose -f $composeFile exec -T postgres psql -X -U habitos -d habitos --set=ON_ERROR_STOP=1 --single-transaction @arquivosObjetos
if ($LASTEXITCODE -ne 0) {
    throw 'A criação dos objetos ou a carga rica falhou. A transação foi revertida.'
}

# 08_procedures.sql contém CALLs de demonstração. Ele deve rodar depois dos
# triggers e fora de --single-transaction, pois a procedure de notificação
# controla a própria transação.
docker compose -f $composeFile exec -T postgres psql -X -U habitos -d habitos --set=ON_ERROR_STOP=1 --file=/sql/08_procedures.sql
if ($LASTEXITCODE -ne 0) {
    throw 'A criação das procedures ou as chamadas de demonstração falharam.'
}

if ($IncluirCargaRica) {
    Write-Host 'Banco criado com a carga básica e a carga rica.'
} else {
    Write-Host 'Banco criado com a carga básica.'
}
