#!/usr/bin/env bash
# Instalador del comando "arch-start" (Arch Quick Start)
set -euo pipefail

URL="https://raw.githubusercontent.com/Px135/arch-quick-start/main/arch-quick-start.sh"
DESTINO="/usr/local/bin/arch-start"

if ! command -v pacman >/dev/null 2>&1; then
    echo "[x] Este instalador es solo para Arch Linux y derivadas. (⇀‸↼‶)" >&2
    exit 1
fi
if ! command -v curl >/dev/null 2>&1; then
    echo "[x] Falta curl (｡•́︿•̀｡). Instalalo con: sudo pacman -S curl" >&2
    exit 1
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

echo "[i] Descargando arch-quick-start... (♡ˊ͈ ꒳ ˋ͈)"
curl -fsSL "$URL" -o "$tmp"

# Verificar que lo descargado es un script de bash valido antes de instalarlo
if ! bash -n "$tmp"; then
    echo "[x] La descarga no parece un script valido. Cancelando. (ᵕ—ᴗ—)" >&2
    exit 1
fi

echo "[i] Instalando en $DESTINO (se pedira tu contrasena de sudo ⚞^. .^⚟)..."
sudo install -Dm755 "$tmp" "$DESTINO"

echo "[ok] Listo. Ejecuta: arch-start (｡•̀ᴗ-)✧"
