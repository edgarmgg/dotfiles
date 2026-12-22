function opus --wraps claude --description 'Claude Code con Opus, solo en esta sesión'
    if contains -- "$argv[1]" -h --help
        echo 'uso: opus [argumentos de claude]'
        echo '  Abre Claude Code con Opus sin cambiar el modelo por defecto.'
        echo '  Ejemplo: opus "refactoriza este proyecto"'
        return 0
    end
    claude --model opus $argv
end
