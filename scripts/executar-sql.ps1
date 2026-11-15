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
    throw 'A carga falhou. A transação de tabelas e inserts foi revertida.'
}

Write-Host 'Tabelas e inserts executados com sucesso.'
