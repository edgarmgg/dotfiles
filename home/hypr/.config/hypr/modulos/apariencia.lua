-- Aspecto: huecos, esquinas, desenfoque, animaciones, gestos, teclado y colores.
local shell = require("modulos.shell")

hl.config({
    general = {
        gaps_in     = 8,
        gaps_out    = { top = 24, right = 16, bottom = 16, left = 16 },
        border_size = 0,
        resize_on_border = true,
        allow_tearing    = false,
        layout = "dwindle",
    },

    decoration = {
        rounding = 24,
        active_opacity   = 1.0,
        inactive_opacity = 1.0,
        shadow = {
            enabled      = true,
            range        = 20,
            render_power = 3,
            color        = 0x66000000,
        },
        blur = {
            enabled   = true,
            size      = 2,
            passes    = 1,
            vibrancy  = 0,
            noise     = 0,
            new_optimizations = true,
        },
    },

    animations = { enabled = true },

    -- Gesto horizontal de escritorios. distance: recorrido de dedos por escritorio (300 por defecto; más = más lento).
    -- cancel_ratio: fracción mínima del recorrido para confirmar al soltar (0.5 por defecto).
    -- min_speed_to_force: velocidad a partir de la cual un golpe rápido confirma aunque sea corto (30 por defecto).
    gestures = {
        workspace_swipe_distance           = 250,
        workspace_swipe_cancel_ratio       = 0.2,
        workspace_swipe_min_speed_to_force = 15,
    },

    input = {
        kb_layout    = "escirc",
        numlock_by_default = true,
        follow_mouse = 1,
        sensitivity  = 0,
        touchpad = {
            natural_scroll = true,
            tap_to_click   = true,
        },
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        disable_autoreload      = true,
    },

    dwindle = { preserve_split = true },
})

-- Borde sutil: gris semitransparente (va después de los colores del tema para pisarlos).
hl.config({ general = { col = {
    active_border   = "rgba(9a9a9a66)",
    inactive_border = "rgba(66666600)",
} } })

-- Modo Waybar: bordes con el color de matugen (fichero que escribe `shell colores`) y blur en sus capas.
if shell.nombre == "waybar" then
    pcall(require, "waybar.colores")
    hl.layer_rule({ match = { namespace = "^(waybar|rofi|logout_dialog|notifications)$" }, blur = true, ignore_alpha = 0.2 })
end

-- Razer Naga sin aceleración; touchpad y trackpoint conservan la adaptativa.
hl.device({ name = "razer-razer-naga-v2-hyperspeed-mouse", accel_profile = "flat" })
hl.device({ name = "razer-razer-naga-v2-hyperspeed-1", accel_profile = "flat" })

-- Gesto de 3 dedos horizontal: sigue los dedos (escritorio anterior/siguiente).
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 0.8, bezier = "default", style = "slide" })
