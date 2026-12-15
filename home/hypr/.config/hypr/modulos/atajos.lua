-- Atajos de teclado y ratón. Los que dependen del shell (launcher, bloqueo, portapapeles...) vienen de modulos/shell.lua.
local shell = require("modulos.shell")
local escritorios = require("modulos.escritorios")

local cmd      = shell.cmd
local terminal = "kitty"
local mainMod  = "SUPER"
-- El PATH de Hyprland no incluye ~/.local/bin: los scripts propios van con ruta completa.
local bin      = os.getenv("HOME") .. "/.local/bin/"

local dirs = { left = "left", right = "right", up = "up", down = "down" }
local vim  = { H = "left", L = "right", K = "up", J = "down" }

---- Programas ----

hl.bind(mainMod .. " + T",          hl.dsp.exec_cmd(terminal))
hl.bind("CTRL + ALT + T",           hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + code:201", hl.dsp.exec_cmd(terminal .. " " .. bin .. "claude"))   -- tecla Copilot (envía Super+Shift+F23, keycode 201): Claude Code
hl.bind(mainMod .. " + E",          hl.dsp.exec_cmd("thunar"))   -- explorador de ficheros
hl.bind(mainMod .. " + SPACE",      hl.dsp.exec_cmd(cmd.launcher))
hl.bind(mainMod .. " + V",          hl.dsp.exec_cmd(cmd.portapapeles))
hl.bind(mainMod .. " + ALT + L",    hl.dsp.exec_cmd(cmd.bloqueo))
if cmd.ventanas then hl.bind("ALT + TAB", hl.dsp.exec_cmd(cmd.ventanas)) end
if cmd.ventanas_atras then hl.bind("ALT + SHIFT + TAB", hl.dsp.exec_cmd(cmd.ventanas_atras)) end
if cmd.ajustes  then hl.bind(mainMod .. " + I",   hl.dsp.exec_cmd(cmd.ajustes)) end
if cmd.apagado  then hl.bind(mainMod .. " + Escape", hl.dsp.exec_cmd(cmd.apagado)) end   -- menú de apagado (wlogout)

-- Super solo (al soltarla, sin otra tecla en medio) abre el launcher. Detector propio: el bind con release
-- sobre Super_L dejaba de dispararse a veces aunque Hyprland seguía recibiendo la tecla (keycode 133).
local super_limpio = false
local alt_pulsada = false
local tab_con_alt = false
hl.on("input.keyboard.key", function(code, _, state)
    if code == 133 then
        if state == 1 then super_limpio = true
        elseif state == 0 and super_limpio then
            super_limpio = false
            hl.exec_cmd(cmd.launcher)
        end
    elseif code == 64 or code == 108 then   -- Alt izquierdo / derecho (códigos xkb = evdev + 8)
        if state == 1 then
            alt_pulsada = true
            super_limpio = false
        elseif state == 0 then
            -- Un toque rápido suelta Alt antes de que la vista tenga foco: se confirma desde aquí.
            if tab_con_alt and cmd.ventanas then hl.exec_cmd(bin .. "ventanas ir") end
            alt_pulsada = false
            tab_con_alt = false
        end
    elseif state == 1 then
        if code == 23 and alt_pulsada then tab_con_alt = true end
        super_limpio = false
    end
end)

-- Fondos estáticos (DMS y Waybar)
if cmd.fondos then
    hl.bind(mainMod .. " + B",        hl.dsp.exec_cmd(bin .. "fondos"))              -- selector de fondos (~/Imágenes/wallpapers); otra vez lo cierra
    hl.bind(mainMod .. " + code:35",  hl.dsp.exec_cmd(bin .. "fondos --siguiente"))
    hl.bind(mainMod .. " + code:34",  hl.dsp.exec_cmd(bin .. "fondos --anterior"))
end

---- Ventanas ----

hl.bind(mainMod .. " + Q",          hl.dsp.window.close())
hl.bind("CTRL + SHIFT + W",         hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + V",  hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + S",          hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind(mainMod .. " + SHIFT + F",  hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + W",          hl.dsp.layout("togglesplit"))   -- dwindle: cambia split vertical/horizontal

-- "Minimizar": especial "oculto" (N lo guarda, Shift+N lo muestra/oculta)
hl.bind(mainMod .. " + N",          hl.dsp.window.move({ workspace = "special:oculto" }))
hl.bind(mainMod .. " + SHIFT + N",  hl.dsp.workspace.toggle_special("oculto"))

-- Foco y mover ventana: flechas y hjkl
for key, d in pairs(dirs) do
    hl.bind(mainMod .. " + " .. key,            hl.dsp.focus({ direction = d }))
    hl.bind(mainMod .. " + CTRL + " .. key,     hl.dsp.window.move({ direction = d }))
end
for key, d in pairs(vim) do
    hl.bind(mainMod .. " + " .. key,            hl.dsp.focus({ direction = d }))
    hl.bind(mainMod .. " + CTRL + " .. key,     hl.dsp.window.move({ direction = d }))
end

-- Redimensionar
hl.bind(mainMod .. " + minus",         hl.dsp.window.resize({ x = -60, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + equal",         hl.dsp.window.resize({ x =  60, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.resize({ x = 0, y = -60, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + equal", hl.dsp.window.resize({ x = 0, y =  60, relative = true }), { repeating = true })

-- Ratón: mover y redimensionar arrastrando
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

---- Monitores ----

for key, d in pairs(vim) do
    hl.bind(mainMod .. " + SHIFT + " .. key,          hl.dsp.focus({ monitor = d }))
    hl.bind(mainMod .. " + SHIFT + CTRL + " .. key,   hl.dsp.window.move({ monitor = d }))
end

---- Escritorios ----

-- Los 10 escritorios existen siempre; al salir de uno vacío, los siguientes ocupan su hueco (modulos/escritorios.lua)
for i = 1, 9 do
    hl.bind(mainMod .. " + " .. i,            hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + CTRL + " .. i,     hl.dsp.window.move({ workspace = i }))
end
hl.bind(mainMod .. " + U",         hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + Page_Down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + Page_Up",   hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + CTRL + U",  hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mainMod .. " + CTRL + I",  hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

---- Capturas ----

-- F9/F10 solas: captura directa (se copia y avisa). Con Super: se abre en swappy para verla y anotarla.
hl.bind("F9",                      hl.dsp.exec_cmd(bin .. "recortar-pantalla --todo"))
hl.bind("F10",                     hl.dsp.exec_cmd(bin .. "recortar-pantalla"))
hl.bind(mainMod .. " + F9",        hl.dsp.exec_cmd(bin .. "recortar-pantalla --todo --editar"))
hl.bind(mainMod .. " + F10",       hl.dsp.exec_cmd(bin .. "recortar-pantalla --editar"))
-- Teclas dedicadas del ThinkPad (Fn+F9 manda Print, Fn+F10 manda XF86SelectiveScreenshot): lo mismo
hl.bind("Print",                   hl.dsp.exec_cmd(bin .. "recortar-pantalla --todo"))
hl.bind("XF86SelectiveScreenshot", hl.dsp.exec_cmd(bin .. "recortar-pantalla"))
hl.bind(mainMod .. " + Print",                   hl.dsp.exec_cmd(bin .. "recortar-pantalla --todo --editar"))
hl.bind(mainMod .. " + XF86SelectiveScreenshot", hl.dsp.exec_cmd(bin .. "recortar-pantalla --editar"))
hl.bind("XF86Calculator",          hl.dsp.exec_cmd("gnome-calculator"))  -- tecla de calculadora del ThinkPad (manda también XF86WakeUp)

---- Ayuda y salir ----

hl.bind(mainMod .. " + F1",        hl.dsp.exec_cmd(bin .. "atajos"))   -- cheatsheet de atajos
hl.bind(mainMod .. " + A",         hl.dsp.exec_cmd(bin .. "atajos"))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("uwsm stop"))
hl.bind("CTRL + ALT + Delete",     hl.dsp.exec_cmd("uwsm stop"))

---- Teclas multimedia ----

if cmd.osd then
    -- Modo Waybar: mismas acciones, pero con la ventanita de swayosd (máximo 100 %, como -l 1.0).
    hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("swayosd-client --output-volume +10 --max-volume 100"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("swayosd-client --output-volume -10"),         { locked = true, repeating = true })
    hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("swayosd-client --output-volume mute-toggle"), { locked = true })
    hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("swayosd-client --input-volume mute-toggle"),  { locked = true })
    hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("swayosd-client --brightness +10"),            { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("swayosd-client --brightness -10"),            { locked = true, repeating = true })
else
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1+ -l 1.0"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.1-"),        { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),       { locked = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),     { locked = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl --class=backlight set +10%"),         { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl --class=backlight set 10%-"),         { locked = true, repeating = true })
end
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioStop",  hl.dsp.exec_cmd("playerctl stop"),       { locked = true })
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
-- Música desde cualquier sitio (Super+Alt+flechas); playerctl habla con music/mpv por MPRIS
hl.bind(mainMod .. " + ALT + Down",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind(mainMod .. " + ALT + Right", hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind(mainMod .. " + ALT + Left",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
