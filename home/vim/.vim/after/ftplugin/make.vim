" Los Makefile necesitan tabs de verdad en las recetas.
setlocal noexpandtab
let b:undo_ftplugin = (exists('b:undo_ftplugin') ? b:undo_ftplugin . ' | ' : '') . 'setlocal expandtab<'
