" Los .h se detectan a veces como C (Vim) y a veces como C++: mismo comportamiento.
execute 'source' fnameescape(expand('<sfile>:p:h') . '/cpp.vim')
