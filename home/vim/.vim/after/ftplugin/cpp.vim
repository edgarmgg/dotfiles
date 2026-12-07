" Solo en buffers de C++ (y de C, que lo carga desde c.vim).
" after/ftplugin se ejecuta tras el ftplugin de Vim, así que esto manda.

" Comentario Doxygen de una función o clase (:dox o <leader>D). La función
" está en ~/.vim/cc-tools.vim.
command! -buffer Dox call CcToolsDox()
nnoremap <buffer> <leader>D :Dox<CR>
" :dox en minúscula (Vim exige mayúscula en los comandos propios, así que se expande a :Dox).
cnoreabbrev <buffer> <expr> dox (getcmdtype() ==# ":" && getcmdline() ==# "dox") ? "Dox" : "dox"

" Deshacer todo esto si el buffer cambia de filetype (convención de ftplugin).
let b:undo_ftplugin = (exists('b:undo_ftplugin') ? b:undo_ftplugin . ' | ' : '')
      \ . 'silent! delcommand -buffer Dox | silent! nunmap <buffer> <leader>D | silent! cunabbrev <buffer> dox'
