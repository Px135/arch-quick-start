<p align="center">
  <img src="https://img.shields.io/badge/OS-CachyOS%20%7C%20Arch%20Linux-04D9C4?style=for-the-badge&logo=archlinux&logoColor=white" alt="OS Badge">
  <img src="https://img.shields.io/badge/Terminal-Kitty-000000?style=for-the-badge&logo=kitty&logoColor=white" alt="Terminal Badge">
  <img src="https://img.shields.io/badge/Shell-Zsh-F15A24?style=for-the-badge&logo=zsh&logoColor=white" alt="Shell Badge">

</p>

---

# Arch Quick Start ₍^. .^₎⟆

Instalador **rápido, ligero y seleccionable** para Arch Linux pensado para nuevos usuarios o quien quiera automatizar las instalaciones. En lugar de instalar un montón de cosas que quizá no necesitas, tú eliges qué quieres: entras a una categoría, marcas lo que te sirve, vuelves al menú y repites. Al final se instala todo junto.

## Instalación rápida ( ◡̀  ̫ ◡́) ✧

Instala el comando `arch-start` (una sola vez):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Px135/arch-quick-start/main/install.sh)
```

Luego, desde cualquier terminal:

```bash
arch-start
```

### Ejecutar sin instalar nada (ᵕ—ᴗ—)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Px135/arch-quick-start/main/arch-quick-start.sh)
```

## Qué incluye ᗜ⩊ᗜ

- Drivers de video: Nvidia (propietario u open), Intel y AMD
- Juegos: launchers y compatibilidad (Steam, Lutris, Heroic, Wine, ProtonPlus, etc.)
- Juegos: rendimiento (GameMode, MangoHud, Gamescope, kernel zen...)
- Oficina y productividad
- Diseño y creatividad
- Streaming y grabación
- Multimedia
- Comunicación
- Navegadores
- Desarrollo
- Utilidades del sistema
- Flatpak y tiendas de apps (Bazaar, GNOME Software, Discover)

Además: habilita `multilib` solo si lo que elegiste lo necesita, instala `paru` si hay paquetes del AUR, configura Flathub cuando hace falta y muestra un resumen antes de instalar.

## Requisitos ദ്ദി( • ᴗ - ) ✧

- Arch Linux (o derivadas) con `sudo` (No significa que debas ejecutar como root)
- Conexión a internet (obviamente)
- `dialog` (el script lo instala si falta)

⚠️ADVERTENCIA⚠️: Por si no leiste lo anterior enserio no lo ejecutes como `root`

## Seguridad ( ͡• _•)

Este script usa `sudo` para instalar paquetes. Léelo antes de ejecutarlo; es un solo archivo en bash. Si quieres una versión fija, apunta a un tag en lugar de `main`:

```
https://raw.githubusercontent.com/Px135/arch-quick-start/v1.0.0/arch-quick-start.bash
```

El codigo es 100% abierto asi que puedes ver lo que hace en cualquier momento.

## Personalizar (˶ˆ꒳ˆ˵)

Siente la libertad de personalizar este script para uso personal o mejorarlo para la comunidad. El catálogo son listas al inicio de `arch-quick-start.sh`. Para agregar un programa, añade una línea con el formato:

```
"clave|descripcion|origen|paquetes"
```

donde `origen` es `pacman`, `aur` o `flatpak`.

## Desinstalar (⇀‸↼‶)

```bash
sudo rm /usr/local/bin/arch-start
```

## Contacto (˶˃𐃷˂˶)

En caso de errores y/o sugerencias puedes contactarme en mi correo: Px135@proton.me

## Licencia /ᐠ - ˕ -マ ᶻ 𝗓 𐰁

MIT. Consulta el archivo `LICENSE`.
