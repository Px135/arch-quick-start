
#!/usr/bin/env bash
# Arch Quick Start - Instalador

set -euo pipefail

# ==================================================
# CONFIGURACIÓN
# ==================================================

readonly PREFIX='ARCH-START'
readonly URL='https://raw.githubusercontent.com/Px135/arch-quick-start/main/arch-quick-start.sh'
readonly DESTINO='/usr/local/bin/arch-start'

# ==================================================
# SISTEMA DE LOGGING
# ==================================================

log_message() {
    local level="$1" color="$2" fd="$3"
    shift 3

    if [[ -t "$fd" && -z "${NO_COLOR+x}" && "${TERM:-dumb}" != dumb ]]; then
        printf '\033[35m[%s]\033[0m \033[%sm[%s]\033[0m %s\n' \
            "$PREFIX" "$color" "$level" "$*" >&"$fd"
    else
        printf '[%s] [%s] %s\n' "$PREFIX" "$level" "$*" >&"$fd"
    fi
}

info()    { log_message INFO 36 1 "$@"; }
success() { log_message OK 32 1 "$@"; }
warning() { log_message WARN 33 2 "$@"; }
error()   { log_message ERROR 31 2 "$@"; }
die()     { error "$@"; exit 1; }

# ==================================================
# INSTALACIÓN
# ==================================================

main() {
    local dep
    local -a privilege=()

    info 'Arch Quick Start - Instalador'
    printf '\n'

    # Verificar distribución
    command -v pacman >/dev/null 2>&1 ||
        die 'Este instalador es solo para Arch Linux y derivadas. (⇀‸↼‶)'

    # Verificar dependencias
    command -v curl >/dev/null 2>&1 ||
        die 'Falta curl (｡•́︿•̀｡). Instálalo con: sudo pacman -S curl'

    for dep in mktemp rm install; do
        command -v "$dep" >/dev/null 2>&1 ||
            die "Falta la dependencia: $dep"
    done

    # Comprobar privilegios
    if (( EUID != 0 )); then
        command -v sudo >/dev/null 2>&1 ||
            die 'Se necesita sudo para instalar el comando.'

        privilege=(sudo)
    fi

    # Crear archivo temporal
    tmp=$(mktemp) ||
        die 'No se pudo crear el archivo temporal.'

    # Limpieza automática
    trap 'rm -f -- "$tmp"' EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM

    # Descargar script
    info 'Descargando arch-quick-start... (♡ˊ͈ ꒳ ˋ͈)'

    curl --fail --silent --show-error --location \
        --proto '=https' \
        --proto-redir '=https' \
        --connect-timeout 15 \
        --max-time 120 \
        --retry 2 \
        --output "$tmp" "$URL" ||
        die 'No se pudo descargar el script.'

    # Verificar archivo descargado
    info 'Verificando el archivo descargado...'

    [[ -s "$tmp" ]] ||
        die 'El archivo descargado está vacío.'

    local first_line=''
    IFS= read -r first_line < "$tmp" || true

    case "$first_line" in
        '#!/usr/bin/env bash'|'#!/bin/bash'|'#!/usr/bin/bash')
            ;;
        *)
            die 'El archivo no tiene un encabezado Bash reconocido.'
            ;;
    esac

    # Verificar sintaxis Bash
    bash -n "$tmp" ||
        die 'El script contiene errores de sintaxis. (ᵕ—ᴗ—)'

    success 'Validación sintáctica completada.'

    # Detectar instalaciones anteriores
    if [[ -e "$DESTINO" || -L "$DESTINO" ]]; then
        warning 'Ya existe una instalación. Se reemplazará.'
    fi

    # Instalar comando
    info "Instalando en $DESTINO..."

    if (( EUID != 0 )); then
        info 'sudo puede solicitar tu contraseña. ⚞^. .^⚟'
    fi

    "${privilege[@]}" install -Dm755 -- "$tmp" "$DESTINO" ||
        die 'No se pudo completar la instalación.'

    # Verificar instalación
    [[ -x "$DESTINO" ]] ||
        die 'El archivo instalado no es ejecutable.'

    # Finalización
    printf '\n'

    success 'Instalación completada. (｡•̀ᴗ-)✧'

    if command -v arch-start >/dev/null 2>&1; then
        info 'Ejecuta: arch-start'
    else
        warning 'El comando no está en tu PATH.'
        info "Ejecuta: $DESTINO"
    fi
}

# ==================================================
# EJECUCIÓN
# ==================================================

main "$@"
