-- Comandos del shell de escritorio (Caelestia, sobre quickshell-git en ~/.local/opt/qs-git).
-- Portapapeles y selector de ventanas son parches propios de Caelestia.
local QS = "$HOME/.local/opt/qs-git/usr/bin/qs -c caelestia ipc call "

return {
    nombre = "caelestia",
    cmd = {
        launcher       = QS .. "drawers toggle launcher",
        portapapeles   = QS .. "clipboard toggle",
        bloqueo        = "pidof hyprlock || $HOME/.local/bin/shell bloquear",
        ventanas       = "$HOME/.local/bin/ventanas",
        ventanas_atras = "$HOME/.local/bin/ventanas prev",
        ajustes        = QS .. "nexus open",
    },
}
