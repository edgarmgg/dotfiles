" Config común a todos los lenguajes, compartida por Vim (~/.vimrc) y Neovim
" (init.lua). Lo de un lenguaje concreto va en after/ftplugin/<lenguaje>.vim.

" ---------- Erratas típicas de Shift (:Q, :W, :Wq, :WQ) ----------
command! -bang Q quit<bang>
command! -bang W write<bang>
command! -bang Wq wq<bang>
command! -bang WQ wq<bang>
