-- Qué shell está en uso y sus comandos.
-- El script `shell` lee y reescribe la línea `activo`; no la cambies a mano.
local activo = "caelestia"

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
}

return { nombre = activo, cmd = shells[activo] }
