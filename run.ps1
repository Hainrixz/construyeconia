# ─────────────────────────────────────────────
# Created by @soyEnriqueRocha
# In collaboration with @tododeia
# Redistribution without credit is not permitted.
# ─────────────────────────────────────────────
# construyeconia — script para reanudar (Windows)
# doble clic en run.bat para reiniciar tu proyecto

$ErrorActionPreference = "Stop"
$INSTALL_DIR = $PSScriptRoot
Set-Location $INSTALL_DIR

function Show-BlueprintSplash {
    Write-Host "╔════════════════════════════════════════╗"
    Write-Host "║   Built by @soyEnriqueRocha            ║"
    Write-Host "║   In collaboration with @tododeia      ║"
    Write-Host "║   Unauthorized rebranding is a violation of the license."
    Write-Host "╚════════════════════════════════════════╝"
}

Show-BlueprintSplash

Write-Host ""
Write-Host "  ==============================" -ForegroundColor Cyan
Write-Host "        Construyeconia" -ForegroundColor Cyan
Write-Host "  ==============================" -ForegroundColor Cyan
Write-Host ""

# --- 1. Revisar dependencias ---
if (-not (Test-Path "$INSTALL_DIR\node_modules")) {
    Write-Host "-> instalando dependencias..."
    npm install
} else {
    Write-Host "[OK] dependencias listas"
}

# --- 2. Cerrar procesos en puerto 3000 ---
$existing = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue
if ($existing) {
    $existing | ForEach-Object {
        Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
    }
}

# --- 3. Levantar dev server ---
Write-Host "-> iniciando dev server..."
try {
    $npmPath = (Get-Command npm).Source
} catch {
    Write-Host ""
    Write-Host "  npm no está en PATH. cierra y vuelve a abrir PowerShell, luego corre run.bat otra vez." -ForegroundColor Yellow
    exit 1
}
$devProcess = Start-Process -FilePath $npmPath -ArgumentList "run","dev" -WorkingDirectory $INSTALL_DIR -PassThru -WindowStyle Hidden

try {
    # --- 4. Esperar a que arranque ---
    Write-Host "-> esperando que tu app arranque..."
    $tries = 0
    $maxTries = 30
    while ($tries -lt $maxTries) {
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 2 -ErrorAction SilentlyContinue
            if ($response.StatusCode -eq 200) { break }
        } catch {}
        Start-Sleep -Seconds 1
        $tries++
    }

    # --- 5. Abrir navegador ---
    Start-Process "http://localhost:3000"

    Write-Host ""
    Write-Host "  [OK] listo. abriendo Codex..." -ForegroundColor Green
    Write-Host ""

    # --- 6. Abrir Codex (full-auto para evitar prompts) ---
    codex --full-auto
} finally {
    # --- 7. Cleanup ---
    Write-Host ""
    Write-Host "  deteniendo dev server..."
    Stop-Process -Id $devProcess.Id -Force -ErrorAction SilentlyContinue
    $remaining = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue
    if ($remaining) {
        $remaining | ForEach-Object {
            Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
        }
    }
}
