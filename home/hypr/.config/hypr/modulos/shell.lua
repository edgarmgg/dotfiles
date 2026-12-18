-- El script `shell` lee y reescribe la línea `activo`; no la cambies a mano.
local activo = "caelestia"

local QS = "$HOME/.local/opt/qs-git/usr/bin/qs -c caelestia ipc call "

-- El portapapeles y el selector de ventanas (ventanas) son parches propios de Caelestia.
return {
    nombre = activo,
    cmd = {
        launcher     = QS .. "drawers toggle launcher",
        portapapeles = QS .. "clipboard toggle",
        bloqueo      = "pidof hyprlock || $HOME/.local/bin/shell bloquear",
        ventanas     = "$HOME/.local/bin/ventanas",
        ventanas_atras = "$HOME/.local/bin/ventanas prev",
        ajustes      = QS .. "nexus open",
    },
}
