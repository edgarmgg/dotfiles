-- Monitores, variables de entorno y programas que arrancan con la sesión.
local shell = require("modulos.shell")

-- Autodetección. Sin gama amplia: las pantallas van a 8 bits.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1, cm = "srgb" })

hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_SIZE", "24")

hl.on("hyprland.start", function()
    -- greetd entra solo (autologin) y el bloqueo hace de pantalla de login; debe ir lo primero.
    -- Con Caelestia es su propia pantalla (espera a que arranque el shell; si no responde, hyprlock).
    if shell.nombre == "caelestia" then
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/shell bloquear-inicio")
    else
        hl.exec_cmd("pidof hyprlock || hyprlock")
    end

    -- Historial del portapapeles (texto e imágenes) para cliphist.
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Caelestia arranca con systemd; Waybar y compañía, con el script `shell`.
    if shell.nombre == "waybar" or shell.nombre == "caelestia" then
        hl.exec_cmd(os.getenv("HOME") .. "/.local/bin/shell arrancar")
    end
end)
