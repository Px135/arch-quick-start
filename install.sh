#!/usr/bin/env bash
# Instalador del comando "arch-start" (Arch Quick Start)
log() {
    printf '\033[35m[Px135]\033[0m %s\n' "$*"
}

set -euo pipefail

URL="https://raw.githubusercontent.com/Px135/arch-quick-start/main/arch-quick-start.bash"
DESTINO="/usr/local/bin/arch-start"

if ! command -v pacman >/dev/null 2>&1; then
    log "[x] Este instalador es solo para Arch Linux y derivadas." >&2
    exit 1
fi
if ! command -v curl >/dev/null 2>&1; then
    log "[x] Falta curl. Instalalo con: sudo pacman -S curl" >&2
    exit 1
fi

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

log "[i] Descargando arch-quick-start..."
curl -fsSL "$URL" -o "$tmp"

# Verificar que lo descargado es un script de bash valido antes de instalarlo
if ! bash -n "$tmp"; then
    log "[x] La descarga no parece un script valido. Cancelando." >&2
    exit 1
fi

log "[i] Instalando en $DESTINO (se pedira tu contrasena de sudo)..."
sudo install -Dm755 "$tmp" "$DESTINO"

log "[ok] Listo. Ejecuta: arch-start"
