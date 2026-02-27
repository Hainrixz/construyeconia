#!/usr/bin/env bash
# ─────────────────────────────────────────────
# Created by @soyEnriqueRocha
# In collaboration with @tododeia
# Redistribution without credit is not permitted.
# ─────────────────────────────────────────────
# construyeconia — script para reanudar
# doble clic en este archivo para volver a iniciar el proyecto

set -e

cd "$(dirname "$0")"

print_blueprint_splash() {
  echo "╔════════════════════════════════════════╗"
  echo "║   Built by @soyEnriqueRocha            ║"
  echo "║   In collaboration with @tododeia      ║"
  echo "║   Unauthorized rebranding is a violation of the license."
  echo "╚════════════════════════════════════════╝"
}

print_blueprint_splash

if ! command -v node &>/dev/null; then
  echo ""
  echo "  Node.js no está instalado o no está en PATH."
  echo "  cierra esta terminal, abre una nueva y vuelve a hacer doble clic en run.command."
  exit 1
fi

echo ""
echo "  ╔══════════════════════════════════╗"
echo "  ║         Construyeconia           ║"
echo "  ╚══════════════════════════════════╝"
echo ""

# --- 1. Revisar dependencias ---
if [[ ! -d "node_modules" ]]; then
  echo "→ instalando dependencias..."
  npm install
else
  echo "✓ dependencias listas"
fi

# --- 2. Cerrar procesos en puerto 3000 ---
lsof -ti:3000 2>/dev/null | xargs kill -9 2>/dev/null || true

# --- 3. Levantar dev server en background ---
echo "→ iniciando dev server..."
npm run dev > /dev/null &
DEV_PID=$!
trap 'echo ""; echo "  deteniendo dev server..."; kill $DEV_PID 2>/dev/null || true; lsof -ti:3000 2>/dev/null | xargs kill -9 2>/dev/null || true' EXIT

# --- 4. Esperar a que arranque ---
echo "→ esperando que tu app arranque..."
TRIES=0
MAX_TRIES=30
while ! curl -s -o /dev/null http://localhost:3000 2>/dev/null; do
  sleep 1
  TRIES=$((TRIES + 1))
  if [[ $TRIES -ge $MAX_TRIES ]]; then
    echo "⚠ el dev server tardó demasiado en iniciar."
    break
  fi
done

# --- 5. Abrir navegador ---
if grep -qi microsoft /proc/version 2>/dev/null; then
  cmd.exe /c start http://localhost:3000 2>/dev/null || true
elif command -v open &>/dev/null; then
  open http://localhost:3000
elif command -v xdg-open &>/dev/null; then
  xdg-open http://localhost:3000
fi

echo ""
echo "  ✓ listo. abriendo Codex..."
echo ""

# --- 6. Abrir Codex (full-auto para evitar prompts) ---
codex --full-auto
