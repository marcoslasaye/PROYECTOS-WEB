param(
    [Parameter(Mandatory = $true)]
    [string]$Name
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$proj = Join-Path $root $Name
$rootConfig = Join-Path $root ".engram\config.json"

if (-not (Test-Path $rootConfig)) {
    throw "No se encontró $rootConfig"
}

New-Item -ItemType Directory -Force "$proj\.engram" | Out-Null
Copy-Item $rootConfig "$proj\.engram\config.json" -Force

$rulesDir = Join-Path $proj ".agents\rules"
New-Item -ItemType Directory -Force $rulesDir | Out-Null
$subproject = $Name.ToLower() -replace '\s+', '-'
@"
# Engram Subproject Context

Este workspace corresponde al subproyecto **$subproject** dentro del bucket unificado de Engram ``proyectos-webs``.

Al iniciar o retomar contexto:
- Filtra siempre ``mem_search(project: "proyectos-webs", query: "$subproject")``.
- Lee ``sdd-init/$subproject`` y ``sdd/$subproject/*`` con ``mem_get_observation`` cuando necesites estado SDD.
"@ | Set-Content -Path (Join-Path $rulesDir "engram-subproject.md") -Encoding UTF8

if (-not (Test-Path (Join-Path $proj ".git"))) {
    git -C $proj init | Out-Null
}

Write-Host "Proyecto listo en: $proj"
Write-Host "Config Engram:"
Get-Content "$proj\.engram\config.json"
