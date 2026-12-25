param(
    [Parameter(Mandatory = $true)]
    [string]$Name
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$proj = Join-Path $root $Name
$subproject = $Name.ToLower() -replace '\s+', '-'
New-Item -ItemType Directory -Force "$proj\.engram" | Out-Null
@"
{
  "project_name": "$subproject"
}
"@ | Set-Content -Path "$proj\.engram\config.json" -Encoding UTF8

$rulesDir = Join-Path $proj ".agents\rules"
New-Item -ItemType Directory -Force $rulesDir | Out-Null
@"
# Engram Subproject Context

Este workspace corresponde al proyecto independiente **$subproject** en Engram.

Al iniciar o retomar contexto:
- Usa ``project: "$subproject"`` en todas las llamadas a Engram (``mem_context``, ``mem_search``, ``mem_save``, ``mem_session_summary``).
- Lee ``sdd-init/$subproject`` y ``sdd/$subproject/*`` con ``mem_get_observation`` cuando necesites estado SDD.
"@ | Set-Content -Path (Join-Path $rulesDir "engram-subproject.md") -Encoding UTF8

if (-not (Test-Path (Join-Path $proj ".git"))) {
    git -C $proj init | Out-Null
}

Write-Host "Proyecto listo en: $proj"
Write-Host "Config Engram:"
Get-Content "$proj\.engram\config.json"
