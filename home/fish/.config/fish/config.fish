# Funciones y completados privados (móvil, Pi, router, tele): viven en carpetas ignoradas por git, fuera del repo público
set -l fish_local $HOME/.config/fish
contains $fish_local/functions-local $fish_function_path; or set -a fish_function_path $fish_local/functions-local
contains $fish_local/completions-local $fish_complete_path; or set -a fish_complete_path $fish_local/completions-local

# Solo para shells interactivas (los scripts no cargan esto)
if status is-interactive
    # Sin mensaje de bienvenida
    set -g fish_greeting

    # Alias que se mantienen: solo añaden color y no merece la pena verlos expandidos
    alias ls 'eza --icons --group-directories-first'
    alias tree 'eza --tree --icons --group-directories-first'
    alias cat 'bat --paging=never'
    alias grep 'grep --color=auto'
    alias cava 'tema-dms cava'
    alias neo 'tema-dms neo'
    alias compress 'ouch compress'
    alias extract 'ouch decompress'
    alias list 'ouch list'

    # Abreviaturas: se expanden a la vista al pulsar espacio o Enter,
    # así ves y puedes editar el comando real (equivalen a ~/.bashrc y ~/.bash_aliases)
    abbr -a ll 'ls -alF'
    abbr -a la 'ls -A'
    abbr -a l 'ls -F'
    abbr -a update 'sudo pacman -Syu'
    abbr -a autoremove 'sudo pacman -Rns (pacman -Qdtq)'
    abbr -a g++ 'g++ -std=c++20 -Wall -Wextra -Wpedantic -Wshadow -Wconversion'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'
    abbr -a killw 'tmux killw'
    abbr -a neww 'tmux neww'
    abbr -a killp 'tmux killp'

    # Abreviaturas privadas (servidores, usuarios); este fichero no se sube al repo
    test -f ~/.config/fish/local.fish; and source ~/.config/fish/local.fish

    # Prompt: lee ~/.config/starship.toml, el mismo que usa bash
    if command -q starship
        starship init fish | source
        # Prompt transitorio: al ejecutar un comando, la línea vieja conserva
        # el prompt izquierdo pero pierde el derecho (la hora), para que no
        # queden horas sueltas descolocadas al redimensionar la ventana
        function starship_transient_prompt_func
            starship prompt $argv
        end
        enable_transience

        # Color de acento de DMS en el prompt: antes de cada prompt, si DMS
        # cambió sus colores (fondo nuevo) después de la última vez, copia su
        # color principal a la línea `acento = "..."` de la paleta [palettes.dms]
        # de la config de starship. Solo afecta a configs que tengan esa paleta.
        function __starship_color_dms --on-event fish_prompt
            set -l cfg ~/.config/starship.toml
            set -q STARSHIP_CONFIG; and set cfg $STARSHIP_CONFIG
            set -l json ~/.cache/dms/dms-colors.json
            test -f $json -a -f $cfg; or return
            test $json -nt $cfg; or return
            grep -q '^\[palettes\.dms\]' $cfg; or return
            set -l color (jq -r '.colors[.mode].primary' $json 2>/dev/null)
            string match -qr '^#[0-9a-fA-F]{6}$' -- $color; or return
            sed -i --follow-symlinks "s/^acento = .*/acento = \"$color\"/" $cfg
        end
    end

    # zoxide: `cd dir` salta al directorio más usado que coincida (aprende con cada cd); `cdi` es la versión interactiva (fzf)
    if command -q zoxide
        zoxide init fish --cmd cd | source
    end
end

# ~/.local/bin (markitdown, etc.) en el PATH; fish_add_path no duplica entradas
fish_add_path $HOME/.local/bin
fish_add_path $HOME/bin
# bun (el instalador solo lo añade a .bashrc)
fish_add_path $HOME/.bun/bin

# done.fish: un comando terminado con SIGTERM (143), p. ej. `claude` cerrado desde cs, no es un fallo:
# se avisa como "Cerrado" y con urgencia normal. El resto se avisa como siempre.
set -g __done_notification_command 'set -l urgency normal; if test $exit_status -eq 143; set title "Cerrado después de $humanized_duration"; else if test $exit_status -ne 0; set urgency critical; end; notify-send --hint=int:transient:1 --urgency=$urgency --icon=utilities-terminal --app-name=fish --expire-time=$__done_notification_duration "$title" "$message"'

# Editor por defecto (Yazi, git, etc. lo leen de aquí; sin esto caen a vim).
set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx MANPAGER 'nvim +Man!'
