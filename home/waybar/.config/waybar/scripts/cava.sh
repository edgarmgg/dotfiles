#!/usr/bin/env bash
# Visualizador de audio para Waybar (Waybar no trae módulo cava): cava en modo raw ASCII y cada nivel 0-7
# se cambia por una barra ▁…█. En silencio queda una fila de puntos, como el visualizador de DMS.
set -u

BARRAS=${1:-6}
conf=$(mktemp -t waybar-cava.XXXXXX)
trap 'rm -f "$conf"' EXIT

cat >"$conf" <<EOT
[general]
bars = $BARRAS
framerate = 30
sleep_timer = 5
# Sin autosens: en silencio (o en pausa) se queda abajo en vez de ir amplificando el ruido.
autosens = 0
sensitivity = 120

[output]
method = raw
raw_target = /dev/stdout
data_format = ascii
ascii_max_range = 7
EOT

cava -p "$conf" | sed -u 's/;//g; y/01234567/·▂▃▄▅▆▇█/'
