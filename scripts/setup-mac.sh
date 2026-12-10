#!/usr/bin/env bash
# Copyright (c) 2026 Enrique Rocha (@soyenriquerocha)
# SPDX-License-Identifier: MIT
# id: er-513bb981
# ─────────────────────────────────────────────
# Created by @soyEnriqueRocha
# In collaboration with @tododeia
# Redistribution without credit is not permitted.
# ─────────────────────────────────────────────
# construyeconia — setup macOS / Linux / WSL
# Run with: bash <(curl -fsSL https://raw.githubusercontent.com/soyenriquerocha/construyeconia/main/scripts/setup-mac.sh)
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

# --- 1. Homebrew ---
if ! command -v brew &>/dev/null; then
  echo "→ instalando Homebrew (puede pedir tu password de Mac)..."
  echo "  también instala Xcode Command Line Tools y puede tardar unos minutos."
  sudo -v
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

  if [[ -f /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -f /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
    eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
  fi

  SHELL_PROFILE="$HOME/.zshrc"
  if [[ "$SHELL" == */bash ]] && [[ -f "$HOME/.bash_profile" ]]; then
    SHELL_PROFILE="$HOME/.bash_profile"
  fi

  if ! grep -q 'brew shellenv' "$SHELL_PROFILE" 2>/dev/null; then
    if [[ -f /opt/homebrew/bin/brew ]]; then
      echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$SHELL_PROFILE"
    elif [[ -f /usr/local/bin/brew ]]; then
      echo 'eval "$(/usr/local/bin/brew shellenv)"' >> "$SHELL_PROFILE"
    elif [[ -f /home/linuxbrew/.linuxbrew/bin/brew ]]; then
      echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"' >> "$SHELL_PROFILE"
    fi
  fi
else
  echo "✓ Homebrew ya está instalado"
fi

# --- 2. Node.js 20+ ---
install_node() {
  echo "→ instalando Node.js..."
  brew install node
}

if ! command -v node &>/dev/null; then
  install_node
else
  NODE_MAJOR=$(node -v | sed 's/v//' | cut -d. -f1)
  if [[ "$NODE_MAJOR" -lt 20 ]]; then
    echo "→ tu Node.js está viejo ($(node -v)), actualizando..."
    brew upgrade node 2>/dev/null || brew install node
  else
    echo "✓ Node.js $(node -v) ya está instalado"
  fi
fi

# --- 3. Codex CLI ---
if ! command -v codex &>/dev/null; then
  echo "→ instalando Codex CLI..."
  npm install -g @openai/codex 2>/dev/null || sudo npm install -g @openai/codex
else
  echo "→ actualizando Codex CLI..."
  npm update -g @openai/codex 2>/dev/null || sudo npm update -g @openai/codex
fi

# --- 4. Git ---
if ! command -v git &>/dev/null; then
  echo "→ instalando git..."
  brew install git
fi

# --- 5. Clonar repo ---
if [[ -d "$INSTALL_DIR" ]]; then
  echo "✓ el proyecto ya existe en $INSTALL_DIR"
  cd "$INSTALL_DIR"
  git pull --ff-only 2>/dev/null || true
  chmod +x run.command
else
  echo "→ descargando proyecto..."
  git clone "$REPO_URL" "$INSTALL_DIR"
  cd "$INSTALL_DIR"
  chmod +x run.command
fi

# --- 6. Instalar dependencias ---
if [[ -d "$HOME/.npm" ]]; then
  sudo chown -R "$(whoami)" "$HOME/.npm"
fi
echo "→ instalando dependencias..."
npm install

# --- 7. Levantar dev server en background ---
echo "→ iniciando dev server..."

lsof -ti:3000 2>/dev/null | xargs kill -9 2>/dev/null || true

npm run dev > /dev/null &
DEV_PID=$!
trap 'echo ""; echo "  deteniendo dev server..."; kill $DEV_PID 2>/dev/null || true; lsof -ti:3000 2>/dev/null | xargs kill -9 2>/dev/null || true' EXIT

# --- 8. Esperar a que arranque ---
echo "→ esperando que tu app arranque..."
TRIES=0
MAX_TRIES=30
while ! curl -s -o /dev/null http://localhost:3000 2>/dev/null; do
  sleep 1
  TRIES=$((TRIES + 1))
  if [[ $TRIES -ge $MAX_TRIES ]]; then
    echo "⚠ tardó demasiado en iniciar. abre la carpeta construyeconia en Desktop y haz doble click en run.command"
    break
  fi
done

# --- 9. Abrir navegador ---
echo "→ abriendo navegador..."
if grep -qi microsoft /proc/version 2>/dev/null; then
  cmd.exe /c start http://localhost:3000 2>/dev/null || true
elif command -v open &>/dev/null; then
  open http://localhost:3000
elif command -v xdg-open &>/dev/null; then
  xdg-open http://localhost:3000
fi

echo ""
echo "  ✓ instalación completa"
echo ""
echo "  tu app ya está corriendo en el navegador."
echo "  cuando abra codex abajo, inicia sesión con tu cuenta de ChatGPT."
echo ""

# --- 10. Abrir Codex (full-auto para evitar prompts) ---
codex --full-auto
