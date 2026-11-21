$ErrorActionPreference = 'Stop'

$executar = Join-Path $PSScriptRoot 'executar-sql.ps1'
& $executar -IncluirCargaRica
if ($LASTEXITCODE -ne 0) {
    throw 'Não foi possível criar o banco com a carga rica.'
}
