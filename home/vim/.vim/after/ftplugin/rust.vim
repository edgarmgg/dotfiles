" Rust. El ftplugin de Vim ya pone 4 espacios (estilo oficial) y, dentro de un
" proyecto de Cargo, `compiler cargo`: `:make build` llena la quickfix con los errores.

" Neovim (LazyVim): formatear con rustfmt al guardar solo en Rust, porque es
" la norma del lenguaje. En el resto sigue apagado (vim.g.autoformat = false).
let b:autoformat = v:true
let b:undo_ftplugin = (exists('b:undo_ftplugin') ? b:undo_ftplugin . ' | ' : '') . 'unlet! b:autoformat'
