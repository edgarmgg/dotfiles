-- Qué shell está en uso y los comandos que cambian según cuál sea.
-- Para cambiar de shell: `shell dms`, `shell waybar` o `shell edgarshell` (edita `activo`, para unos programas,
-- arranca otros y recarga Hyprland). No cambies `activo` a mano: el script también activa/desactiva dms.service.
local activo = "dms"   -- "dms" | "waybar" | "edgarshell"

local toggle = "qs ipc -c edgarshell call toggle "

local shells = {
    dms = {
        launcher     = "dms ipc call spotlight toggle",
        portapapeles = "dms ipc call clipboard toggle",
        bloqueo      = "pidof hyprlock || hyprlock",   -- hyprlock en vez del bloqueo de DMS
        ventanas     = "dms ipc call spotlight openQuery !",   -- selector de ventanas (plugin dankHyprlandWindows)
        ajustes      = "dms ipc call settings open",
        fondos       = true,                                    -- script `fondos` (usa la animación de DMS)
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
    edgarshell = {
        launcher     = toggle .. "launcher",
        portapapeles = toggle .. "clipboard",
        bloqueo      = "pidof hyprlock || hyprlock",
    },
}

return { nombre = activo, cmd = shells[activo] }
