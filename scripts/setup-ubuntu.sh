#!/usr/bin/env bash
# Copyright (c) 2026 Enrique Rocha (@soyenriquerocha)
# SPDX-License-Identifier: MIT
# id: er-513bb981
# ─────────────────────────────────────────────
# Created by @soyEnriqueRocha
# In collaboration with @tododeia
# Redistribution without credit is not permitted.
# ─────────────────────────────────────────────
# construyeconia — setup Ubuntu / Debian
# Run with: bash <(curl -fsSL https://raw.githubusercontent.com/soyenriquerocha/construyeconia/main/scripts/setup-ubuntu.sh)
#
# Idempotente: seguro para correr varias veces.

set -e

REPO_URL="https://github.com/soyenriquerocha/construyeconia.git"
INSTALL_DIR="$HOME/Desktop/construyeconia"

print_blueprint_splash() {
  echo "╔════════════════════════════════════════╗"
  echo "║   Built by @soyEnriqueRocha            ║"
  echo "║   In collaboration with @tododeia      ║"
  echo "║   Unauthorized rebranding is a violation of the license."
  echo "╚════════════════════════════════════════╝"
}

print_blueprint_splash

echo ""
echo "  ╔══════════════════════════════════╗"
echo "  ║      Setup Construyeconia        ║"
echo "  ╚══════════════════════════════════╝"
echo ""

# --- 1. Dependencias base ---
echo "→ revisando paquetes del sistema..."
PACKAGES_NEEDED=""
command -v curl &>/dev/null || PACKAGES_NEEDED="$PACKAGES_NEEDED curl"
command -v git  &>/dev/null || PACKAGES_NEEDED="$PACKAGES_NEEDED git"

if [[ -n "$PACKAGES_NEEDED" ]]; then
  echo "→ instalando paquetes:$PACKAGES_NEEDED"
  sudo apt-get update -y
  sudo apt-get install -y $PACKAGES_NEEDED
else
  echo "✓ curl y git ya están instalados"
fi

# --- 2. Node.js 20+ via NodeSource ---
install_node() {
  echo "→ instalando Node.js 20 con NodeSource..."
  sudo apt-get install -y ca-certificates gnupg
  sudo mkdir -p /etc/apt/keyrings
  curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | sudo gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg --yes
  echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_20.x nodistro main" | sudo tee /etc/apt/sources.list.d/nodesource.list > /dev/null
  sudo apt-get update -y
  sudo apt-get install -y nodejs
}

if ! command -v node &>/dev/null; then
  install_node
else
  NODE_MAJOR=$(node -v | sed 's/v//' | cut -d. -f1)
  if [[ "$NODE_MAJOR" -lt 20 ]]; then
    echo "→ tu Node.js está viejo ($(node -v)), actualizando..."
    install_node
  else
    echo "✓ Node.js $(node -v) ya está instalado"
  fi
fi

# --- 3. Codex CLI ---
if ! command -v codex &>/dev/null; then
  echo "→ instalando Codex CLI..."
  sudo npm install -g @openai/codex
else
  echo "→ actualizando Codex CLI..."
  sudo npm update -g @openai/codex
fi

# --- 4. Asegurar ~/Desktop ---
mkdir -p "$HOME/Desktop"

# --- 5. Clonar repo ---
if [[ -d "$INSTALL_DIR" ]]; then
  echo "✓ el proyecto ya existe en $INSTALL_DIR"
  cd "$INSTALL_DIR"
  git pull --ff-only 2>/dev/null || true
else
  echo "→ descargando proyecto..."
  git clone "$REPO_URL" "$INSTALL_DIR"
  cd "$INSTALL_DIR"
fi

# --- 6. Instalar dependencias ---
echo "→ instalando dependencias..."
npm install

# --- 7. Levantar dev server en background ---
echo "→ iniciando dev server..."

fuser -k 3000/tcp 2>/dev/null || true

npm run dev > /dev/null &
DEV_PID=$!
trap 'echo ""; echo "  deteniendo dev server..."; kill $DEV_PID 2>/dev/null || true; fuser -k 3000/tcp 2>/dev/null || true' EXIT

# --- 8. Esperar a que arranque ---
echo "→ esperando que tu app arranque..."
TRIES=0
MAX_TRIES=30
while ! curl -s -o /dev/null http://localhost:3000 2>/dev/null; do
  sleep 1
  TRIES=$((TRIES + 1))
  if [[ $TRIES -ge $MAX_TRIES ]]; then
    echo "⚠ tardó demasiado en iniciar. prueba correr 'npm run dev' dentro de $INSTALL_DIR"
    break
  fi
done

# --- 9. Abrir navegador ---
echo "→ abriendo navegador..."
if command -v xdg-open &>/dev/null; then
  xdg-open http://localhost:3000
elif command -v sensible-browser &>/dev/null; then
  sensible-browser http://localhost:3000
elif command -v gnome-open &>/dev/null; then
  gnome-open http://localhost:3000
fi

echo ""
echo "  ✓ instalación completa"
echo ""
echo "  tu app ya está corriendo en el navegador."
echo "  cuando abra codex abajo, inicia sesión con tu cuenta de ChatGPT."
echo ""

# --- 10. Abrir Codex (full-auto para evitar prompts) ---
codex --full-auto
