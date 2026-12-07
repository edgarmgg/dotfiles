-- Reglas de ventana y comportamientos al abrir ventanas.
local shell = require("modulos.shell")

-- Picture-in-Picture de Firefox flotante
hl.window_rule({
    name  = "firefox-pip",
    match = { class = "firefox$", title = "^Picture-in-Picture$" },
    float = true,
})

if shell.nombre == "dms" then
    require("dms.windowrules")
    -- La config de DMS se abre en tiling (va después de dms.windowrules, que la fuerza a flotante)
    hl.window_rule({
        name  = "dms-settings-tiled",
        match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" },
        float = false,
    })
end

-- Al abrir un terminal (kitty) se enfoca y el cursor salta a su centro.
-- Con follow_mouse = 1 el foco vuelve a la ventana bajo el cursor, así que hay
-- que llevar el cursor a la ventana nueva (si no, hace falta mover el ratón).
hl.on("window.open", function(w)
    if w.class ~= "kitty" then return end
    hl.dispatch(hl.dsp.focus({ window = w }))
    hl.exec_cmd("sh -c 'sleep 0.5; a=" .. w.address .. "; " ..
        "c=$(hyprctl clients -j | jq -r \".[]|select(.address==\\\"$a\\\")|\\\"\\(.at[0]+.size[0]/2|floor)\\\\ \\(.at[1]+.size[1]/2|floor)\\\"\"); " ..
        "set -- $c; hyprctl eval \"hl.dispatch(hl.dsp.cursor.move({x=$1,y=$2}))\"'")
end)
