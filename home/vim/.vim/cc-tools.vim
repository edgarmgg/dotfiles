" Compartido por Vim (~/.vimrc) y Neovim (lua/config/autocmds.lua).
" ---------- Plantilla para archivos .cc, .h y Makefile nuevos ----------
" Marcadores: %FILE% nombre, %DATE% fecha, %GUARD% guard de cabecera
" (p02_euclides.h -> P02_EUCLIDES_H_), %EMAIL% email leído de ~/.vim/email.local
" (fichero local, fuera del repo; si no existe, el marcador se elimina).
function! s:ApplyTemplate(template) abort
  execute '0r ~/.vim/templates/' . a:template
  if getline('$') ==# ''
    $delete _
  endif
  let l:name = expand('%:t')
  let l:guard = toupper(substitute(l:name, '[^A-Za-z0-9]', '_', 'g')) . '_'
  silent! %s#%FILE%#\=l:name#ge
  silent! %s#%DATE%#\=strftime('%d/%m/%Y')#ge
  silent! %s#%GUARD%#\=l:guard#ge
  let l:base = fnamemodify(l:name, ':r')
  let l:brief = ''
  if a:template ==# 'makefile.template'
    " Makefile: el TARGET es el nombre de la carpeta, así que el brief también.
    let l:brief = 'Builds the ' . fnamemodify(expand('%:p:h'), ':t') . ' program'
  elseif l:base !~# '_main$'
    let l:what = expand('%:e') ==# 'h' ? 'Declarations' : 'Definitions'
    let l:brief = l:what . ' of the functions and classes used in "' . l:base . '_main.cc"'
  endif
  silent! %s# *%BRIEF%#\=empty(l:brief) ? '' : ' ' . l:brief#ge
  " X_main.cc: añade el include propio (X.h) tras el del sistema, con línea en blanco.
  if expand('%:e') ==# 'cc' && l:base =~# '_main$'
    let l:own = substitute(l:base, '_main$', '', '')
    let l:sys = search('^#include <', 'nw')
    if l:sys > 0
      call append(l:sys, ['', '#include "' . l:own . '.h"'])
    endif
  endif
  let l:email_file = expand('~/.vim/email.local')
  let l:email = filereadable(l:email_file) ? get(readfile(l:email_file), 0, '') : ''
  silent! %s# *%EMAIL%#\=empty(l:email) ? '' : ' ' . l:email#ge
endfunction

augroup code_templates
  autocmd!
  autocmd BufNewFile *.cc call s:ApplyTemplate('header.cc')
  autocmd BufNewFile *.h call s:ApplyTemplate('header.h')
augroup END

" ---------- Sincronizar X.h y X.cc al guardar ----------
" Al guardar X.h añade a X.cc el esqueleto (con su comentario Doxygen mínimo,
" igual que :Dox) de las funciones declaradas que aún no tenga; al guardar X.cc añade a X.h la declaración de las que defina y no
" estén declaradas. Solo toca el otro fichero y solo añade, nunca borra.
" Limitaciones: funciones libres (firma en columna 0, puede ocupar varias líneas) y se
" comparan por nombre. X_main.cc no se toca.
function! s:FuncName(sig) abort
  return matchstr(a:sig, '\%(operator\s*\S\{1,2}\|\h\w*\)\ze\s*(')
endfunction

" Firmas en columna 0: 'decl' acaba en ');' y 'def' en ') {'. Pueden ocupar
" varias líneas (las de continuación van sangradas); cada firma se devuelve
" como un string con las líneas unidas por "\n".
function! s:Signatures(lines, kind) abort
  let l:end = a:kind ==# 'decl' ? ';' : '{'
  let l:close = ')\s*\%(const\)\=\s*' . l:end . '\s*$'
  let l:sigs = []
  let l:i = 0
  while l:i < len(a:lines)
    let l:sig = [a:lines[l:i]]
    let l:i += 1
    if l:sig[0] !~# '^\h' || l:sig[0] !~# '('
      continue
    endif
    while l:sig[-1] !~# l:close && l:sig[-1] !~# '[;{}]\s*$'
          \ && l:i < len(a:lines) && a:lines[l:i] =~# '^\s\+\S' && len(l:sig) < 10
      call add(l:sig, a:lines[l:i])
      let l:i += 1
    endwhile
    if l:sig[-1] =~# l:close && l:sig[0] !~# '\w::\~\=\%(operator\s*\S\{1,2}\|\h\w*\)\s*('
          \ && s:FuncName(l:sig[0]) !~# '^\%(main\)\=$'
      call add(l:sigs, join(l:sig, "\n"))
    endif
  endwhile
  return l:sigs
endfunction

" ¿Hay en lines una firma en columna 0 con ese nombre? (kind: 'decl' o 'def')
function! s:Has(lines, name, kind) abort
  let l:body = a:kind ==# 'def' ? '[^;]*' : '.*'
  " Un 'friend' sangrado dentro de la clase también cuenta como declaración.
  let l:start = a:kind ==# 'decl' ? '^\%(\h\|\s\+friend\>\)' : '^\h'
  let l:pat = l:start . l:body . '\<' . escape(a:name, '\.*$^~[]') . '\s*('
  return !empty(filter(copy(a:lines), 'v:val =~# l:pat'))
endfunction

function! s:SyncPair() abort
  let l:base = expand('%:p:r')
  let l:is_header = expand('%:e') ==# 'h'
  if !l:is_header && l:base =~# '_main$'
    return
  endif
  let l:other = l:base . (l:is_header ? '.cc' : '.h')
  if !filereadable(l:other)
    return
  endif
  let l:bufs = filter(getbufinfo(), 'v:val.name ==# l:other')
  if !empty(l:bufs) && l:bufs[0].changed
    echo 'Sync: ' . fnamemodify(l:other, ':t') . ' tiene cambios sin guardar, no se toca'
    return
  endif

  let l:mine = getline(1, '$')
  let l:theirs = readfile(l:other)
  let l:kind = l:is_header ? 'decl' : 'def'
  let l:target = l:is_header ? 'def' : 'decl'
  let l:missing = filter(s:Signatures(l:mine, l:kind),
        \ '!s:Has(l:theirs, s:FuncName(v:val), l:target)')
  if empty(l:missing)
    return
  endif

  if l:is_header
    " Esqueleto en el .cc, sin ';' ni valores por defecto de los parámetros.
    for l:sig in l:missing
      let l:open = stridx(l:sig, '(')
      let l:head = strpart(l:sig, 0, l:open)
      let l:tail = substitute(strpart(l:sig, l:open), '\s*=\s*[^,)]\+', '', 'g')
      let l:tail = substitute(l:tail, '\s*;\s*$', '', '')
      call extend(l:theirs, [''] + s:DoxLines(l:sig) + split(l:head . l:tail . ' {', "\n") + ['  // TODO', '}'])
    endfor
  else
    " Declaración en el .h, justo antes del último #endif.
    let l:endif = match(reverse(copy(l:theirs)), '^#endif')
    let l:endif = l:endif < 0 ? len(l:theirs) : len(l:theirs) - 1 - l:endif
    let l:head = l:endif > 0 ? l:theirs[: l:endif - 1] : []
    while !empty(l:head) && l:head[-1] ==# ''
      call remove(l:head, -1)
    endwhile
    for l:sig in l:missing
      call extend(l:head, [''] + split(substitute(l:sig, '\s*{\s*$', ';', ''), "\n"))
    endfor
    let l:theirs = l:head + [''] + l:theirs[l:endif :]
  endif

  call writefile(l:theirs, l:other)
  if !empty(l:bufs)
    call setbufvar(l:bufs[0].bufnr, '&autoread', 1)
    execute 'silent checktime' l:bufs[0].bufnr
  endif
  echo 'Sync: +' . len(l:missing) . ' en ' . fnamemodify(l:other, ':t')
endfunction

augroup sync_header_source
  autocmd!
  autocmd BufWritePost *.h,*.cc call s:SyncPair()
augroup END

" ---------- Comentario Doxygen de una función (:dox o <leader>D) ----------
" Con el cursor en la firma (o dentro del cuerpo) de una función con la firma en
" una sola línea y columna 0, inserta encima el bloque /** ... */ con un @param
" por parámetro y @return si no devuelve void (ni es constructor/destructor).
function! s:SplitParams(list) abort
  let l:parts = []
  let l:depth = 0
  let l:cur = ''
  for l:ch in split(a:list, '\zs')
    if l:ch =~# '[(<\[{]'
      let l:depth += 1
    elseif l:ch =~# '[)>\]}]'
      let l:depth -= 1
    endif
    if l:ch ==# ',' && l:depth == 0
      call add(l:parts, l:cur)
      let l:cur = ''
    else
      let l:cur .= l:ch
    endif
  endfor
  call add(l:parts, l:cur)
  return l:parts
endfunction

" Bloque /** ... */ mínimo para una firma (una o varias líneas unidas): TODO de
" resumen, un @param por parámetro y @return si no devuelve void.
function! s:DoxLines(sig) abort
  let l:sig = substitute(substitute(a:sig, '\n\s*', ' ', 'g'), '\s\+$', '', '')
  let l:open = stridx(l:sig, '(')
  " Paréntesis que cierra la lista de parámetros (no el último de la línea: en un
  " constructor la lista de inicialización puede llevar más, p. ej. x_(x)).
  let l:close = -1
  let l:depth = 0
  for l:i in range(l:open, len(l:sig) - 1)
    if l:sig[l:i] ==# '('
      let l:depth += 1
    elseif l:sig[l:i] ==# ')'
      let l:depth -= 1
      if l:depth == 0
        let l:close = l:i
        break
      endif
    endif
  endfor
  if l:close < 0
    let l:close = strridx(l:sig, ')')
  endif
  let l:rtype = substitute(strpart(l:sig, 0, l:open), '\s*\%(\h\w*::\)*[~]\=\h\w*\s*$', '', '')
  let l:args = substitute(strpart(l:sig, l:open + 1, l:close - l:open - 1), '^\s*\|\s*$', '', 'g')
  let l:out = ['/**', ' * TODO', ' *']
  if l:args !=# '' && l:args !=# 'void'
    for l:p in s:SplitParams(l:args)
      let l:p = substitute(l:p, '\s*=.*$', '', '')
      let l:p = substitute(l:p, '\s*\[[^\]]*\]\s*$', '', '')
      let l:name = matchstr(l:p, '\h\w*\ze\s*$')
      call add(l:out, ' * @param ' . l:name . ': TODO')
    endfor
  endif
  if l:rtype !~# '^\s*\%(\%(static\|inline\|constexpr\|virtual\|explicit\)\s*\)*\%(void\)\=\s*$'
    call add(l:out, ' * @return TODO')
  endif
  " Sin @param ni @return no hace falta la línea ' *' separadora.
  if l:out[-1] ==# ' *'
    call remove(l:out, -1)
  endif
  call add(l:out, ' */')
  return l:out
endfunction

function! s:Doxygen() abort
  let l:lnum = line('.')
  " Cursor en la línea 'class X' / 'struct X' (no en un forward declaration):
  " inserta encima /** @brief TODO */.
  if getline(l:lnum) =~# '^\s*\%(class\|struct\)\s\+\h\w*[^;]*$'
    if l:lnum > 1 && getline(l:lnum - 1) =~# '\*/\s*$'
      echo 'Dox: la clase ya tiene comentario'
      return
    endif
    let l:ind = matchstr(getline(l:lnum), '^\s*')
    call append(l:lnum - 1, [l:ind . '/**', l:ind . ' * @brief TODO', l:ind . ' */'])
    call cursor(l:lnum + 1, len(l:ind) + 12)
    return
  endif
  " Primera línea de la firma: en columna 0, con '(' y sin ';' (así vale también
  " para constructores con la lista de inicialización en la línea siguiente).
  while l:lnum > 0 && getline(l:lnum) !~# '^\h[^;]*('
    let l:lnum -= 1
  endwhile
  if l:lnum == 0
    echo 'Dox: no encuentro una firma de función'
    return
  endif
  " Une las líneas de la firma hasta la que abre el cuerpo '{'.
  let l:sig = getline(l:lnum)
  let l:last = l:lnum
  while l:sig !~# '{' && l:last < line('$') && l:last < l:lnum + 6
    let l:last += 1
    let l:sig .= ' ' . trim(getline(l:last))
  endwhile
  if l:lnum > 1 && getline(l:lnum - 1) =~# '\*/\s*$'
    echo 'Dox: la función ya tiene comentario'
    return
  endif
  let l:out = s:DoxLines(l:sig)
  call append(l:lnum - 1, l:out)
  call cursor(l:lnum, 4)
endfunction

command! Dox call s:Doxygen()
nnoremap <leader>D :Dox<CR>
" :dox en minúscula (Vim exige mayúscula en los comandos propios, así que se expande a :Dox).
cnoreabbrev <expr> dox (getcmdtype() ==# ":" && getcmdline() ==# "dox") ? "Dox" : "dox"

" ---------- Plantilla para archivos Makefile nuevos ----------
autocmd FileType make setlocal noexpandtab
augroup make_template
  autocmd!
  autocmd BufNewFile Makefile,makefile,GNUmakefile,*.mk call s:ApplyTemplate('makefile.template')
augroup END

" ---------- Erratas típicas de Shift (:Q, :W, :Wq, :WQ) ----------
command! -bang Q quit<bang>
command! -bang W write<bang>
command! -bang Wq wq<bang>
command! -bang WQ wq<bang>
