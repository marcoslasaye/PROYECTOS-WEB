<#
  backup-kit.ps1 - Arma un kit portable para migrar PROYECTOS-WEBS a otra PC.

  Por defecto exporta SOLO el bucket unificado (proyectos-webs) = setup limpio.
  -IncludeLegacy : exporta TODOS los buckets (copia idéntica de todo el historial viejo).
  -NoWorkspace   : omite el zip grande del workspace (solo memoria + configs).
  -SyncOnly      : solo actualiza .engram\engram-memory.json para sincronizar por Git (sin crear kit en Escritorio).

  Uso:
    powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1
    powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -IncludeLegacy
    powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -NoWorkspace
    powershell -ExecutionPolicy Bypass -File .\backup-kit.ps1 -SyncOnly
#>
param(
  [string]$OutDir  = (Join-Path $env:USERPROFILE 'Desktop\PROYECTOS-WEBS-MIGRACION'),
  [switch]$IncludeLegacy,
  [switch]$NoWorkspace,
  [switch]$SyncOnly
)

$ErrorActionPreference = 'Stop'

$root     = $PSScriptRoot
$engramCmd = Get-Command engram -ErrorAction SilentlyContinue
if ($engramCmd) {
  $engram = $engramCmd.Source
} else {
  $engram = Join-Path $env:USERPROFILE 'AppData\Local\engram\bin\engram.exe'
}
if (-not (Test-Path $engram)) {
  throw "No se encontro engram en PATH ni en '$engram'."
}
$ocConfig = Join-Path $env:USERPROFILE '.config\opencode'
$gemini   = Join-Path $env:USERPROFILE '.gemini'

# --- 1) Memoria (Engram) ---
$repoMemFile = Join-Path $root '.engram\engram-memory.json'
New-Item -ItemType Directory -Force (Split-Path $repoMemFile -Parent) | Out-Null
Write-Host "[1/4] Exportando memoria a .engram\engram-memory.json..." -ForegroundColor Yellow
if ($IncludeLegacy) {
  & $engram export $repoMemFile --all
} else {
  & $engram export $repoMemFile --project proyectos-webs
}

if ($SyncOnly) {
  Write-Host "== Memoria lista para git push ($repoMemFile) ==" -ForegroundColor Green
  return
}

$stamp = Get-Date -Format 'yyyy-MM-dd'
$kit   = Join-Path $OutDir ("kit-$stamp")
New-Item -ItemType Directory -Force $kit | Out-Null
Write-Host "== Kit destino: $kit ==" -ForegroundColor Cyan
Copy-Item $repoMemFile (Join-Path $kit 'engram-memory.json') -Force

# --- 2) Workspace (sin node_modules ni build outputs) ---
if (-not $NoWorkspace) {
  Write-Host "[2/4] Empaquetando workspace (sin node_modules)..." -ForegroundColor Yellow
  $stage = Join-Path $env:TEMP 'pws-stage'
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
  robocopy $root $stage /E /XD node_modules dist .astro .turbo .next build coverage .vercel .schedule-cache /XF *.log | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy workspace fallo ($LASTEXITCODE)" }
  $zipPath = Join-Path $kit 'PROYECTOS-WEBS.zip'
  if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
  Add-Type -AssemblyName System.IO.Compression.FileSystem
  [System.IO.Compression.ZipFile]::CreateFromDirectory($stage, $zipPath)
  Remove-Item $stage -Recurse -Force
} else {
  Write-Host "[2/4] Workspace omitido (-NoWorkspace)." -ForegroundColor DarkGray
}

# --- 3) Config de OpenCode (sin node_modules) ---
if (Test-Path $ocConfig) {
  Write-Host "[3/4] Copiando config de OpenCode..." -ForegroundColor Yellow
  $ocStage = Join-Path $kit 'opencode-config'
  robocopy $ocConfig $ocStage /E /XD node_modules /XF *.log | Out-Null
  if ($LASTEXITCODE -ge 8) { throw "robocopy opencode fallo ($LASTEXITCODE)" }
} else {
  Write-Host "[3/4] Config de OpenCode no encontrada, se omite." -ForegroundColor DarkGray
}

# --- 4) Config esencial de Antigravity/Gemini (sin creds ni caches) ---
Write-Host "[4/4] Copiando config esencial de Antigravity..." -ForegroundColor Yellow
$gStage = Join-Path $kit 'gemini'
New-Item -ItemType Directory -Force $gStage | Out-Null
Copy-Item (Join-Path $gemini 'GEMINI.md') $gStage -ErrorAction SilentlyContinue
Copy-Item (Join-Path $gemini 'skills')   (Join-Path $gStage 'skills') -Recurse -ErrorAction SilentlyContinue
Copy-Item (Join-Path $gemini 'config')   (Join-Path $gStage 'config') -Recurse -ErrorAction SilentlyContinue
$mcpDir = Join-Path $gemini 'antigravity\mcp'
if (Test-Path $mcpDir) {
  Copy-Item $mcpDir (Join-Path $gStage 'antigravity\mcp') -Recurse -Force -ErrorAction SilentlyContinue
}

# --- Resumen ---
Write-Host ""
Write-Host "== Kit listo ==" -ForegroundColor Green
Get-ChildItem $kit | ForEach-Object {
  if ($_.PSIsContainer) {
    $mb = [math]::Round(((Get-ChildItem $_.FullName -Recurse -File | Measure-Object Length -Sum).Sum)/1MB, 1)
    Write-Host ("  {0}\  ({1} MB)" -f $_.Name, $mb)
  } else {
    Write-Host ("  {0}  ({1} MB)" -f $_.Name, [math]::Round($_.Length/1MB, 2))
  }
}
Write-Host ""
Write-Host "Copia esta carpeta a la PC nueva (USB / nube) y seguí MIGRAR-A-OTRO-PC.md" -ForegroundColor Cyan
