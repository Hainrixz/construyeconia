# ─────────────────────────────────────────────
# Created by @soyEnriqueRocha
# In collaboration with @tododeia
# Redistribution without credit is not permitted.
# ─────────────────────────────────────────────
# construyeconia — setup Windows
# Run with: irm https://raw.githubusercontent.com/soyenriquerocha/construyeconia/main/scripts/setup-windows.ps1 | iex

Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
$ErrorActionPreference = "Stop"

$REPO_URL = "https://github.com/soyenriquerocha/construyeconia.git"
$INSTALL_DIR = "$HOME\Desktop\construyeconia"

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
Write-Host "      Setup Construyeconia" -ForegroundColor Cyan
Write-Host "  ==============================" -ForegroundColor Cyan
Write-Host ""

# --- 1. Node.js ---
$nodeInstalled = $false
try {
    $nodeVersion = node -v 2>$null
    if ($nodeVersion) {
        $major = [int]($nodeVersion -replace 'v','').Split('.')[0]
        if ($major -ge 20) {
            Write-Host "[OK] Node.js $nodeVersion ya está instalado"
            $nodeInstalled = $true
        }
    }
} catch {}

if (-not $nodeInstalled) {
    Write-Host "-> instalando Node.js..."
    try {
        winget install OpenJS.NodeJS.LTS --accept-package-agreements --accept-source-agreements
        $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH", "User")
    } catch {
        Write-Host ""
        Write-Host "  no se pudo instalar Node.js automáticamente." -ForegroundColor Yellow
        Write-Host "  instálalo desde: https://nodejs.org" -ForegroundColor Yellow
        Write-Host "  luego vuelve a correr este script." -ForegroundColor Yellow
        exit 1
    }
}

# --- 2. Codex CLI ---
$codexInstalled = $false
try {
    codex --version 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        $codexInstalled = $true
    }
} catch {}

if (-not $codexInstalled) {
    Write-Host "-> instalando Codex CLI..."
    npm install -g @openai/codex
} else {
    Write-Host "-> actualizando Codex CLI..."
    npm update -g @openai/codex
}

# --- 3. Git ---
$gitInstalled = $false
try {
    git --version 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[OK] Git ya está instalado"
        $gitInstalled = $true
    }
} catch {}

if (-not $gitInstalled) {
    Write-Host "-> instalando Git..."
    try {
        winget install Git.Git --accept-package-agreements --accept-source-agreements
        $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH", "User")
    } catch {
        Write-Host ""
        Write-Host "  no se pudo instalar Git automáticamente." -ForegroundColor Yellow
        Write-Host "  instálalo desde: https://git-scm.com" -ForegroundColor Yellow
        Write-Host "  luego vuelve a correr este script." -ForegroundColor Yellow
        exit 1
    }
}

# --- 4. Clonar repo ---
if (Test-Path $INSTALL_DIR) {
    Write-Host "[OK] el proyecto ya existe en $INSTALL_DIR"
    Set-Location $INSTALL_DIR
    try { git pull --ff-only 2>$null } catch {}
} else {
    Write-Host "-> descargando proyecto..."
    git clone $REPO_URL $INSTALL_DIR
    Set-Location $INSTALL_DIR
}

# --- 5. Instalar dependencias ---
Write-Host "-> instalando dependencias..."
npm install

# --- 6. Levantar dev server ---
Write-Host "-> iniciando dev server..."

$existing = Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue
if ($existing) {
    $existing | ForEach-Object {
        Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue
    }
}

try {
    $npmPath = (Get-Command npm).Source
} catch {
    Write-Host ""
    Write-Host "  npm no está en PATH. cierra y vuelve a abrir PowerShell, luego corre este script otra vez." -ForegroundColor Yellow
    exit 1
}
$devProcess = Start-Process -FilePath $npmPath -ArgumentList "run","dev" -WorkingDirectory $INSTALL_DIR -PassThru -WindowStyle Hidden

try {
    # --- 7. Esperar a que arranque ---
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

    # --- 8. Abrir navegador ---
    Write-Host "-> abriendo navegador..."
    Start-Process "http://localhost:3000"

    Write-Host ""
    Write-Host "  [OK] instalación completa" -ForegroundColor Green
    Write-Host ""
    Write-Host "  tu app ya está corriendo en el navegador."
    Write-Host "  cuando abra codex abajo, inicia sesión con tu cuenta de ChatGPT."
    Write-Host ""

    # --- 9. Abrir Codex (full-auto para evitar prompts) ---
    codex --full-auto
} finally {
    # --- 10. Cleanup ---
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
