-- Vimscript compartido con Vim: common.vim (todos los lenguajes) y cc-tools.vim
-- (plantillas y sync .h/.cc de C++). Se carga aquí y no en autocmds.lua porque
-- ese fichero se carga tarde (VeryLazy) y el BufNewFile de `nvim nuevo.cc` ya
-- habría pasado.
for _, name in ipairs({ "common.vim", "cc-tools.vim" }) do
  local file = vim.fn.expand("~/.vim/" .. name)
  if vim.uv.fs_stat(file) then
    vim.cmd.source(file)
  end
end

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")

-- Config por lenguaje compartida con Vim (~/.vim/after/ftplugin/<lenguaje>.vim).
-- Va después de lazy porque lazy.nvim reinicia el runtimepath al arrancar.
vim.opt.runtimepath:append(vim.fn.expand("~/.vim/after"))
