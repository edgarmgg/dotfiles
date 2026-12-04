function fetch --description 'fetch con el color accent del tema de DMS (cambia en vivo sin reiniciar)'
    # `fetch` rechaza RGB (38;2;...) pero acepta 38;5;N. Usamos siempre el
    # índice 200 de la paleta de 256 colores (en ~/.config/fetch/config) y
    # redefinimos ese índice en la terminal con la secuencia OSC 4 cada vez
    # que cambia el color primary de DMS. Así `fetch` no se reinicia y la
    # animación sigue girando por donde iba. Al salir se restaura el índice
    # con OSC 104. El logo usa ~/.config/fetch/logo.txt (sin colores propios)
    # para que respete logo_outer/logo_inner.
    set -l cfg ~/.config/fetch/config
    if not test -f $cfg
        command fetch $argv
        return
    end

    set -l watcher '
import json, os, sys, time

colors = os.environ.get("FETCH_COLORS_FILE") or os.path.expanduser("~/.cache/dms/dms-colors.json")

def hexcol():
    try:
        d = json.load(open(colors))
        return d["colors"][d.get("mode", "dark")]["primary"].lstrip("#")
    except Exception:
        return None

kconf = os.path.expanduser("~/.config/kitty/fetch-color.conf")

def remember(h):
    # kitty incluye este fichero: al recargar su config (cada cambio de
    # fondo) el índice 200 vuelve al último color en vez de a rosa.
    try:
        txt = "color200 #%s\n" % h
        if not os.path.exists(kconf) or open(kconf).read() != txt:
            open(kconf, "w").write(txt)
    except OSError:
        pass

def paint(h):
    try:
        with open("/dev/tty", "w") as t:
            t.write("\033]4;200;rgb:%s/%s/%s\007" % (h[0:2], h[2:4], h[4:6]))
    except OSError:
        pass

cur = hexcol()
if cur:
    remember(cur); paint(cur)
if len(sys.argv) < 2:
    sys.exit()
parent = int(sys.argv[1])
while True:
    time.sleep(0.05)
    try:
        os.kill(parent, 0)
    except OSError:
        sys.exit()
    n = hexcol()
    if n:
        cur = n
        remember(n)
    # Repinta siempre: si kitty recarga el tema y resetea el índice (rosa),
    # vuelve el color anterior enseguida, hasta que llegue el nuevo.
    if cur:
        paint(cur)
'

    # Color inicial (sin vigilante) para que la primera pantalla ya sea correcta.
    python3 -I -c $watcher 2>/dev/null

    python3 -I -c $watcher $fish_pid 2>/dev/null &
    set -l wpid $last_pid
    disown $wpid 2>/dev/null

    command fetch $argv
    set -l code $status

    kill $wpid 2>/dev/null
    printf '\033]104;200\007'
    return $code
end
