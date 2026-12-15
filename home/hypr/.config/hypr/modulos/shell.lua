-- Qué shell está en uso y los comandos que cambian según cuál sea.
-- Para cambiar de shell: `shell waybar` o `shell caelestia` (edita `activo`, para unos programas,
-- arranca otros y recarga Hyprland). No cambies `activo` a mano: el script también activa/desactiva caelestia.service.
local activo = "caelestia"   -- "waybar" | "caelestia"

local QS = "$HOME/.local/opt/qs-git/usr/bin/qs -c caelestia ipc call "

local shells = {
    -- Caelestia: quickshell-git en ~/.local/opt/qs-git, servicio caelestia.service. Portapapeles y selector de ventanas son parches propios.
    caelestia = {
        launcher     = QS .. "drawers toggle launcher",
        portapapeles = QS .. "clipboard toggle",
        bloqueo      = "pidof hyprlock || $HOME/.local/bin/shell bloquear",
        ventanas     = "$HOME/.local/bin/ventanas",
        ventanas_atras = "$HOME/.local/bin/ventanas prev",
        ajustes      = QS .. "nexus open",
        fondos       = true,                                    -- script `fondos`: Caelestia saca los colores y awww pinta con su transición
    },
    -- Waybar + rofi + mako + awww + swayosd + wlogout. Configs en el paquete de dotfiles de cada uno.
    waybar = {
        launcher     = "pkill -x rofi || rofi -show drun",
        portapapeles = "pkill -x rofi || cliphist list | rofi -dmenu -p '󰅌' -display-columns 2 | cliphist decode | wl-copy",
        bloqueo      = "pidof hyprlock || $HOME/.local/bin/shell bloquear",
        ventanas     = "pkill -x rofi || rofi -show window",
        apagado      = "pkill -x wlogout || wlogout -b 5 -p layer-shell",
        fondos       = true,   -- `fondos` usa awww y matugen en este modo
        osd          = true,   -- teclas de volumen y brillo con swayosd
    },
}

return { nombre = activo, cmd = shells[activo] }
