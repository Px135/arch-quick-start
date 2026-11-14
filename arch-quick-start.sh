#!/usr/bin/env bash
# arch-quick-start.bash - Instalador rapido, ligero y seleccionable para Arch Linux
# Eliges categorias (juegos, oficina, diseño, streaming...) y luego cada programa.
# Requiere: Arch Linux, sudo, conexion a internet. Usa 'dialog' para los menus.

# ───────────────────────── Colores ─────────────────────────
ROJO=$'\e[31m'
VERDE=$'\e[32m'
AMARILLO=$'\e[33m'
AZUL=$'\e[34m'
MORADO=$'\e[35m'
RESET=$'\e[0m'

info()  { echo -e "${AZUL}[i]${RESET} $*"; }
ok()    { echo -e "${VERDE}[ok]${RESET} $*"; }
aviso() { echo -e "${AMARILLO}[!]${RESET} $*"; }
fallo() { echo -e "${ROJO}[x]${RESET} $*" >&2; }

# ───────────────────────── Catalogo ─────────────────────────
# Formato: "clave|descripcion|origen|paquetes"   (origen: pacman | aur | flatpak)
# Para agregar un programa basta con anadir una linea en la categoria que corresponda.

JUEGOS_LAUNCHERS=(
    "steam|Steam|pacman|steam"
    "lutris|Lutris (juegos de otras tiendas)|pacman|lutris"
    "heroic|Heroic (Epic, GOG, Amazon)|aur|heroic-games-launcher-bin"
    "wine|Wine Staging + winetricks |pacman|wine-staging winetricks wine-mono wine-gecko"
    "protonplus|ProtonPlus (gestor de Proton-GE)|flatpak|com.vysp3r.ProtonPlus"
    "xpadneo|Driver para mandos Xbox (xpadneo)|aur|xpadneo-dkms"
    "sober|Sober (Roblox en Linux)|flatpak|org.vinegarhq.Sober"
)

JUEGOS_RENDIMIENTO=(
    "gamemode|GameMode (optimizacion al jugar)|pacman|gamemode lib32-gamemode"
    "mangohud|MangoHud (overlay de FPS)|pacman|mangohud lib32-mangohud"
    "goverlay|Goverlay (interfaz para MangoHud)|pacman|goverlay"
    "gamescope|Gamescope (compositor para juegos)|pacman|gamescope"
    "audio|PipeWire completo (audio 32 bits)|pacman|pipewire-pulse pipewire-alsa lib32-pipewire"
    "zen|Kernel linux-zen + headers|pacman|linux-zen linux-zen-headers"
)

OFICINA=(
    "libreoffice|LibreOffice|pacman|libreoffice-fresh"
    "onlyoffice|OnlyOffice (compatible con Microsoft Office)|aur|onlyoffice-bin"
    "thunderbird|Thunderbird (correo)|pacman|thunderbird"
    "okular|Okular (lector de PDF)|pacman|okular"
    "obsidian|Obsidian (notas)|pacman|obsidian"
    "spell|Corrector ortografico en espanol|pacman|hunspell hunspell-es_mx"
)

DISENO=(
    "gimp|GIMP (edicion de imagenes)|pacman|gimp"
    "inkscape|Inkscape (vectores)|pacman|inkscape"
    "krita|Krita (pintura digital)|pacman|krita"
    "blender|Blender (3D)|pacman|blender"
    "darktable|Darktable (revelado de fotos RAW)|pacman|darktable"
)

STREAMING=(
    "obs|OBS Studio|pacman|obs-studio"
    "v4l2loopback|Camara virtual para OBS (v4l2loopback)|pacman|v4l2loopback-dkms"
    "kdenlive|Kdenlive (edicion de video)|pacman|kdenlive"
    "audacity|Audacity (edicion de audio)|pacman|audacity"
    "easyeffects|EasyEffects (efectos de audio)|pacman|easyeffects"
    "handbrake|HandBrake (conversion de video)|pacman|handbrake"
)

MULTIMEDIA=(
    "vlc|VLC|pacman|vlc"
    "mpv|mpv|pacman|mpv"
    "codecs|Codecs multimedia|pacman|ffmpeg gst-plugins-good gst-plugins-bad gst-libav"
    "spotify|Spotify|aur|spotify"
    "ytdlp|yt-dlp (descargar videos)|pacman|yt-dlp"
    "qbittorrent|qBittorrent (alternativa a µTorrent)|pacman|qbittorrent"
)

COMUNICACION=(
    "discord|Discord|pacman|discord"
    "vesktop|Vesktop (Discord alternativo)|flatpak|dev.vencord.Vesktop"
    "telegram|Telegram|pacman|telegram-desktop"
    "signal|Signal|pacman|signal-desktop"
    "zoom|Zoom|aur|zoom"
)

NAVEGADORES=(
    "firefox|Firefox|pacman|firefox"
    "chrome|Google Chrome|flatpak|flathub com.google.Chrome"
    "chromium|Chromium|pacman|chromium"
    "brave|Brave|aur|brave-bin"
    "brave-origin|Brave (Más privado)|aur|brave-origin-bin"
    "vivaldi|Vivaldi|pacman|vivaldi"
    "librewolf|LibreWolf|aur|librewolf-bin"
    "zen|Zen Browser|flatpak|app.zen_browser.zen"
)

DESARROLLO=(
    "git|Git + base-devel|pacman|git base-devel"
    "code|VS Code (build open source)|pacman|code"
    "neovim|Neovim|pacman|neovim"
    "docker|Docker + docker-compose|pacman|docker docker-compose"
    "python|Python + pip|pacman|python python-pip"
    "node|Node.js + npm|pacman|nodejs npm"
    "visual-studio|Visual Studio Code (Microsoft)|flatpak|com.visualstudio.code"
)

UTILIDADES=(
    "btop|btop (monitor del sistema)|pacman|btop"
    "fastfetch|fastfetch (info del sistema)|pacman|fastfetch"
    "compresion|Soporte de zip, 7z y rar|pacman|unzip 7zip unrar"
    "timeshift|Timeshift (respaldos del sistema)|pacman|timeshift"
    "ntfs|Soporte para discos NTFS (Windows)|pacman|ntfs-3g"
    "gear lever|Gear Lever (Gestion de appimages)|flatpak|it.mijorus.gearlever"
    "bitwarden|Bitwarden (gestor de contraseñas)|flatpak|com.bitwarden.desktop"
    "yazi| Yazi (gestor de archivos en terminal)|pacman|yazi ffmpeg 7zip jq poppler fd ripgrep fzf zoxide imagemagick"
)

# Flatpak y tiendas (si marcas algo de origen flatpak, Flatpak se instala solo)
TIENDAS=(
    "flatpak|Flatpak (soporte base + repo Flathub)|pacman|flatpak"
    "bazaar|Bazaar (tienda para Flathub)|flatpak|io.github.kolunmi.Bazaar"
    "gnomesoft|GNOME Software|pacman|gnome-software"
    "discover|KDE Discover|pacman|discover flatpak-kcm"
)

# Categorias: "clave|titulo del menu|nombre del array"
CATEGORIAS=(
    "juegos_launchers|Juegos: launchers y compatibilidad|JUEGOS_LAUNCHERS"
    "juegos_rend|Juegos: rendimiento|JUEGOS_RENDIMIENTO"
    "oficina|Oficina y productividad|OFICINA"
    "diseno|Diseño y creatividad|DISENO"
    "streaming|Streaming y grabacion|STREAMING"
    "multimedia|Multimedia|MULTIMEDIA"
    "comunicacion|Comunicacion|COMUNICACION"
    "navegadores|Navegadores|NAVEGADORES"
    "desarrollo|Desarrollo|DESARROLLO"
    "utilidades|Utilidades del sistema|UTILIDADES"
    "tiendas|Flatpak y tiendas de apps|TIENDAS"
)

# ───────────────────────── Estado ─────────────────────────
PKGS_PACMAN=()
PKGS_AUR=()
PKGS_FLATPAK=()
ACTUALIZAR=0
AUR_HELPER=""
DRIVER=""
NVIDIA_OPEN=0
declare -A SEL=()   # selecciones marcadas: "ARRAY:clave" -> 1

# ───────────────────────── Funciones ─────────────────────────
verificar_entorno() {
    if [[ $EUID -eq 0 ]]; then
        fallo "No ejecutes este script como root (makepkg/AUR no funciona asi). Usa tu usuario con sudo."
        exit 1
    fi
    if ! command -v pacman >/dev/null 2>&1; then
        fallo "Este script es solo para Arch Linux y derivadas."
        exit 1
    fi
    if ! command -v dialog >/dev/null 2>&1; then
        info "Instalando 'dialog' (necesario para los menus)..."
        sudo pacman -S --needed dialog || { fallo "No se pudo instalar dialog."; exit 1; }
    fi
}

habilitar_multilib() {
    if grep -q '^\[multilib\]' /etc/pacman.conf; then
        return 0
    fi
    info "Habilitando el repositorio multilib (necesario para Steam y paquetes lib32-*)..."
    sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
    if grep -q '^\[multilib\]' /etc/pacman.conf; then
        ok "multilib habilitado."
        ACTUALIZAR=1   # hay que sincronizar la base de datos con una actualizacion completa
    else
        fallo "No se pudo habilitar multilib. Editalo a mano en /etc/pacman.conf."
        exit 1
    fi
}

# Solo se habilita multilib si algo de lo elegido lo necesita
habilitar_multilib_si_hace_falta() {
    local p
    for p in "${PKGS_PACMAN[@]}"; do
        if [[ $p == lib32-* || $p == steam || $p == wine-staging ]]; then
            habilitar_multilib
            return 0
        fi
    done
}

preguntar_actualizacion() {
    if [[ $ACTUALIZAR -eq 1 ]]; then
        return 0   # obligatoria: multilib recien habilitado
    fi
    if dialog --stdout --title "Actualizacion" \
        --yesno "¿Deseas actualizar el sistema antes de instalar lo demas? ദ്ദി( • ᴗ - ) ✧ " 7 60; then
        ACTUALIZAR=1
    fi
}

elegir_driver() {
    local eleccion
    eleccion=$(dialog --stdout --title "Drivers de video" \
        --menu "Selecciona tu GPU:" 14 60 4 \
        nvidia  "\Z2\ZbNvidia\Zn" \
        intel   "\Z4\ZbIntel\Zn" \
        amd     "\Z1\ZbAMD\Zn" \
        ninguno "\Z3No instalar drivers\Zn") || return 0

    DRIVER=$eleccion
    NVIDIA_OPEN=0
    if [[ $DRIVER == "nvidia" ]]; then
        if dialog --stdout --title "Nvidia" \
            --yesno "¿Usar el driver open source 'nvidia-open'?\n\n(Solo para GPUs Turing / serie GTX 16 y RTX en adelante.\nSi tu GPU es mas antigua, elige 'No' para el propietario.)" 11 62; then
            NVIDIA_OPEN=1
        fi
    fi
}

# contar_seleccion NOMBRE_DEL_ARRAY -> cuantos elementos hay marcados en esa categoria
contar_seleccion() {
    local n=0 k
    for k in "${!SEL[@]}"; do
        [[ $k == "$1:"* ]] && n=$((n + 1))
    done
    echo "$n"
}

# elegir "Titulo" NOMBRE_DEL_ARRAY -> checklist de una categoria (conserva lo marcado antes)
elegir() {
    local titulo=$1 nombre=$2
    local -n lista=$nombre
    local args=() linea clave desc estado
    for linea in "${lista[@]}"; do
        IFS='|' read -r clave desc _ _ <<< "$linea"
        estado=off
        [[ -n ${SEL[$nombre:$clave]:-} ]] && estado=on
        args+=("$clave" "$desc" "$estado")
    done

    local resultado
    resultado=$(dialog --stdout --separate-output --title "$titulo" \
        --checklist "Espacio = marcar   Enter = guardar y volver al menu" 20 74 10 "${args[@]}") || return 0

    # Borrar lo anterior de esta categoria y guardar lo nuevo
    local k
    for k in "${!SEL[@]}"; do
        [[ $k == "$nombre:"* ]] && unset "SEL[$k]"
    done

    local seleccion=() sel
    mapfile -t seleccion <<< "$resultado"
    for sel in "${seleccion[@]}"; do
        [[ -n $sel ]] && SEL[$nombre:$sel]=1
    done
}

# Menu principal en bucle: entras a una categoria, marcas, vuelves, y repites hasta elegir "instalar"
menu_principal() {
    local args linea clave titulo arr n eleccion
    while true; do
        args=()
        args+=("driver" "Driver de video${DRIVER:+  \Z2[$DRIVER]\Zn}")
        for linea in "${CATEGORIAS[@]}"; do
            IFS='|' read -r clave titulo arr <<< "$linea"
            n=$(contar_seleccion "$arr")
            if [[ $n -gt 0 ]]; then
                args+=("$clave" "$titulo  \Z2[$n elegidos]\Zn")
            else
                args+=("$clave" "$titulo")
            fi
        done
        args+=("instalar" "\Z5\Zb>> Terminar y revisar el resumen\Zn")

        eleccion=$(dialog --stdout --title "Arch Quick Start ₍^. .^₎⟆" --cancel-label "Salir" \
            --menu "Elije una categoria, marca lo que quieras instalar y vuelve aqui.\nCuando termines, elige 'instalar' ⚞^◕⩊◕^⚟ ." 23 74 13 "${args[@]}") #
        if [[ $? -ne 0 ]]; then
            if dialog --title "Salir" --yesno "¿Seguro que quieres salir sin instalar nada? (ᵕ—ᴗ—)" 7 54; then
                clear
                exit 0
            fi
            continue
        fi

        case $eleccion in
            driver)
                elegir_driver
                ;;
            instalar)
                if [[ ${#SEL[@]} -eq 0 && ( -z $DRIVER || $DRIVER == "ninguno" ) ]]; then
                    dialog --title "Aviso" --msgbox "Aun no has elegido nada para instalar. (╥﹏╥)" 6 46
                else
                    break
                fi
                ;;
            *)
                for linea in "${CATEGORIAS[@]}"; do
                    IFS='|' read -r clave titulo arr <<< "$linea"
                    [[ $clave == "$eleccion" ]] && elegir "$titulo" "$arr"
                done
                ;;
        esac
    done
}

# agregar_seleccion_categoria NOMBRE_DEL_ARRAY -> pasa lo marcado a PKGS_PACMAN / PKGS_AUR / PKGS_FLATPAK
agregar_seleccion_categoria() {
    local nombre=$1
    local -n lista=$nombre
    local item clave origen pkgs
    for item in "${lista[@]}"; do
        IFS='|' read -r clave _ origen pkgs <<< "$item"
        [[ -z ${SEL[$nombre:$clave]:-} ]] && continue
        case $origen in
            pacman)  PKGS_PACMAN+=($pkgs) ;;
            aur)     PKGS_AUR+=($pkgs) ;;
            flatpak) PKGS_FLATPAK+=($pkgs) ;;
        esac
    done
}

# Recorre las categorias en orden para que los paquetes queden en el orden del catalogo
construir_listas() {
    local linea arr
    for linea in "${CATEGORIAS[@]}"; do
        IFS='|' read -r _ _ arr <<< "$linea"
        agregar_seleccion_categoria "$arr"
    done
}

agregar_driver_a_lista() {
    local zen=0
    [[ " ${PKGS_PACMAN[*]} " == *" linux-zen "* ]] && zen=1

    case $DRIVER in
        nvidia)
            if [[ $NVIDIA_OPEN -eq 1 ]]; then
                if [[ $zen -eq 1 ]]; then
                    PKGS_PACMAN+=(nvidia-open-dkms)
                else
                    PKGS_PACMAN+=(nvidia-open)
                fi
            else
                if [[ $zen -eq 1 ]]; then
                    PKGS_PACMAN+=(nvidia-dkms)
                else
                    PKGS_PACMAN+=(nvidia)
                fi
            fi
            PKGS_PACMAN+=(nvidia-utils lib32-nvidia-utils nvidia-settings)
            ;;
        intel)
            PKGS_PACMAN+=(intel-ucode mesa lib32-mesa vulkan-intel lib32-vulkan-intel intel-media-driver)
            ;;
        amd)
            PKGS_PACMAN+=(amd-ucode mesa lib32-mesa vulkan-radeon lib32-vulkan-radeon)
            ;;
    esac
}

# Si se eligio algo de Flathub, Flatpak debe instalarse aunque no se haya marcado
asegurar_flatpak_en_lista() {
    if [[ ${#PKGS_FLATPAK[@]} -gt 0 && " ${PKGS_PACMAN[*]} " != *" flatpak "* ]]; then
        PKGS_PACMAN+=(flatpak)
    fi
}

# Los paquetes *-dkms necesitan los headers del kernel en uso
asegurar_headers_dkms() {
    local hay=0 p
    for p in "${PKGS_PACMAN[@]}" "${PKGS_AUR[@]}"; do
        [[ $p == *-dkms ]] && hay=1
    done
    [[ $hay -eq 0 ]] && return 0

    case $(uname -r) in
        *zen*)      PKGS_PACMAN+=(linux-zen-headers) ;;
        *lts*)      PKGS_PACMAN+=(linux-lts-headers) ;;
        *hardened*) PKGS_PACMAN+=(linux-hardened-headers) ;;
        *)          PKGS_PACMAN+=(linux-headers) ;;
    esac
}

# dedup NOMBRE_DEL_ARRAY -> elimina duplicados conservando el orden
dedup() {
    local -n arr=$1
    local -A visto=()
    local salida=() x
    for x in "${arr[@]}"; do
        [[ -n ${visto[$x]:-} ]] && continue
        visto[$x]=1
        salida+=("$x")
    done
    arr=("${salida[@]}")
}

confirmar_resumen() {
    if [[ ${#PKGS_PACMAN[@]} -eq 0 && ${#PKGS_AUR[@]} -eq 0 && ${#PKGS_FLATPAK[@]} -eq 0 && $ACTUALIZAR -eq 0 ]]; then
        dialog --title "Nada que hacer" --msgbox "No seleccionaste nada. Saliendo." 6 40
        clear
        exit 0
    fi

    local archivo
    archivo=$(mktemp)
    {
        echo "Se realizara lo siguiente:"
        echo
        [[ $ACTUALIZAR -eq 1 ]] && echo "- Actualizar el sistema (pacman -Syu)"
        [[ -n $DRIVER && $DRIVER != "ninguno" ]] && echo "- Driver de video: $DRIVER"
        if [[ ${#PKGS_PACMAN[@]} -gt 0 ]]; then
            echo; echo "Repos oficiales:"
            echo "${PKGS_PACMAN[*]}" | fold -s -w 66 | sed 's/^/  /'
        fi
        if [[ ${#PKGS_AUR[@]} -gt 0 ]]; then
            echo; echo "AUR:"
            echo "${PKGS_AUR[*]}" | fold -s -w 66 | sed 's/^/  /'
        fi
        if [[ ${#PKGS_FLATPAK[@]} -gt 0 ]]; then
            echo; echo "Flathub:"
            echo "${PKGS_FLATPAK[*]}" | fold -s -w 66 | sed 's/^/  /'
        fi
    } > "$archivo"

    dialog --title "Resumen" --exit-label "Continuar" --textbox "$archivo" 22 74
    rm -f "$archivo"
    dialog --title "Confirmar" --yesno "¿Iniciar la instalacion? (˶˃𐃷˂˶)" 7 50 || { clear; echo "Cancelado."; exit 0; }
    clear
}

asegurar_aur_helper() {
    if command -v paru >/dev/null 2>&1; then
        AUR_HELPER=paru
    elif command -v yay >/dev/null 2>&1; then
        AUR_HELPER=yay
    else
        info "Instalando 'paru' para manejar paquetes del AUR..."
        sudo pacman -S --needed base-devel git || return 1
        local tmp
        tmp=$(mktemp -d)
        git clone https://aur.archlinux.org/paru-bin.git "$tmp/paru-bin" || return 1
        ( cd "$tmp/paru-bin" && makepkg -si ) || return 1
        rm -rf "$tmp"
        AUR_HELPER=paru
    fi
    ok "Helper de AUR: $AUR_HELPER"
}

instalar_todo() {
    if [[ $ACTUALIZAR -eq 1 ]]; then
        info "Actualizando el sistema..."
        sudo pacman -Syu || { fallo "Fallo la actualizacion."; exit 1; }
    fi

    if [[ ${#PKGS_PACMAN[@]} -gt 0 ]]; then
        info "Instalando paquetes de los repositorios oficiales..."
        sudo pacman -S --needed "${PKGS_PACMAN[@]}" || aviso "Hubo errores instalando algunos paquetes oficiales."
    fi

    if [[ ${#PKGS_AUR[@]} -gt 0 ]]; then
        asegurar_aur_helper || { fallo "No se pudo preparar el helper de AUR."; return 1; }
        info "Instalando paquetes del AUR..."
        "$AUR_HELPER" -S --needed "${PKGS_AUR[@]}" || aviso "Hubo errores instalando algunos paquetes del AUR."
    fi

    # Flatpak: si quedo instalado en esta corrida, se agrega Flathub como repositorio
    if [[ " ${PKGS_PACMAN[*]} " == *" flatpak "* ]]; then
        info "Configurando el repositorio Flathub..."
        sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo \
            || aviso "No se pudo agregar Flathub."
    fi

    if [[ ${#PKGS_FLATPAK[@]} -gt 0 ]]; then
        info "Instalando aplicaciones de Flathub..."
        sudo flatpak install -y flathub "${PKGS_FLATPAK[@]}" || aviso "Hubo errores instalando algunas apps de Flathub."
    fi
}

# ───────────────────────── Tema neon morado ─────────────────────────
# Formato de cada color: (texto, fondo, brillo)
aplicar_tema() {
    DIALOGRC=$(mktemp)
    export DIALOGRC
    trap 'rm -f "$DIALOGRC"' EXIT

    cat > "$DIALOGRC" <<'EOF'
use_colors = ON
use_shadow = OFF

# Fondo negro total
screen_color = (CYAN,BLACK,ON)
shadow_color = (BLACK,BLACK,OFF)
dialog_color = (WHITE,BLACK,OFF)

# Marcos y titulos
title_color = (CYAN,BLACK,ON)
border_color = (MAGENTA,BLACK,ON)
border2_color = (MAGENTA,BLACK,ON)

# Botones
button_active_color = (BLACK,MAGENTA,ON)
button_inactive_color = (WHITE,BLACK,OFF)
button_key_active_color = (YELLOW,MAGENTA,ON)
button_key_inactive_color = (YELLOW,BLACK,ON)
button_label_active_color = (BLACK,MAGENTA,ON)
button_label_inactive_color = (MAGENTA,BLACK,ON)

# Menus y listas
menubox_color = (WHITE,BLACK,OFF)
menubox_border_color = (MAGENTA,BLACK,ON)
menubox_border2_color = (MAGENTA,BLACK,ON)
item_color = (WHITE,BLACK,OFF)
item_selected_color = (BLACK,MAGENTA,ON)
tag_color = (CYAN,BLACK,ON)
tag_selected_color = (BLACK,MAGENTA,ON)
tag_key_color = (YELLOW,BLACK,ON)
tag_key_selected_color = (YELLOW,MAGENTA,ON)

# Casillas (checklist)
check_color = (WHITE,BLACK,OFF)
check_selected_color = (BLACK,MAGENTA,ON)

# Flechas, ayuda e indicador de posicion
uarrow_color = (YELLOW,BLACK,ON)
darrow_color = (YELLOW,BLACK,ON)
itemhelp_color = (GREEN,BLACK,ON)
position_indicator_color = (GREEN,BLACK,ON)

# Cajas de texto y barra de progreso
inputbox_color = (WHITE,BLACK,OFF)
inputbox_border_color = (CYAN,BLACK,ON)
gauge_color = (BLACK,MAGENTA,ON)
EOF

    # Wrapper: opciones comunes para todos los menus
    dialog() {
        command dialog --backtitle "Arch Quick Start (OwO)" \
            --colors --no-shadow \
            --ok-label "Aceptar" --cancel-label "Cancelar" \
            --yes-label "Sí" --no-label "No" "$@"
    }
}

# ───────────────────────── Programa principal ─────────────────────────
echo -e "${MORADO}Preparando Arch Quick Start... (OwO)${RESET}"
echo ""

verificar_entorno
aplicar_tema

# 1) Elegir todo (menu en bucle: driver y categorias, hasta elegir "instalar")
menu_principal

# 2) Construir las listas y completar dependencias
construir_listas
agregar_driver_a_lista
asegurar_flatpak_en_lista
asegurar_headers_dkms
dedup PKGS_PACMAN
dedup PKGS_AUR
dedup PKGS_FLATPAK

# 3) Preparar el sistema segun lo elegido
habilitar_multilib_si_hace_falta
preguntar_actualizacion

# 4) Confirmar e instalar
confirmar_resumen
instalar_todo

echo ""
ok "Listo. Reinicia el sistema para aplicar drivers y kernel."
if [[ " ${PKGS_PACMAN[*]} " == *" linux-zen "* ]]; then
    aviso "Instalaste linux-zen: regenera tu configuracion del gestor de arranque (ej. grub-mkconfig -o /boot/grub/grub.cfg)."
fi
if [[ " ${PKGS_PACMAN[*]} " == *" flatpak "* ]]; then
    aviso "Flatpak recien instalado: cierra sesion y vuelve a entrar para que sus apps aparezcan en el menu."
fi
if [[ " ${PKGS_PACMAN[*]} " == *" docker "* ]]; then
    aviso "Docker: activalo con 'sudo systemctl enable --now docker.service' y agrega tu usuario con 'sudo usermod -aG docker \$USER'."
fi