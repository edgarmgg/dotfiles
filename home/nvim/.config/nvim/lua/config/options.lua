-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

local opt = vim.opt

-- Vim: scrolloff=5, virtualedit=onemore, updatetime=300
opt.scrolloff = 5
opt.virtualedit = "onemore" -- el cursor puede ir una columna más allá del final de línea
opt.updatetime = 300
opt.relativenumber = false -- números de línea normales (LazyVim los pone relativos)

-- Líneas largas: se parten visualmente en vez de scrollear a la derecha
-- (LazyVim pone wrap=false). linebreak parte en espacios, breakindent mantiene la sangría.
opt.wrap = true
opt.linebreak = true
opt.breakindent = true

-- Estilo Google: 2 espacios (LazyVim ya lo hace; se deja explícito)
opt.expandtab = true
opt.tabstop = 2
opt.shiftwidth = 2

-- Swap y undo: no se tocan. Neovim ya los guarda en ~/.local/state/nvim
-- (fuera de los proyectos) y no conviene compartir esos ficheros con Vim.

-- Corrector ortográfico en inglés y español (LazyVim lo activa en md/txt/gitcommit)
opt.spelllang = { "en", "es" }

-- Sin formatear al guardar (el formateo manual sigue con <leader>cf).
vim.g.autoformat = false

-- Sin plegado de bloques (LazyVim usa "indent"; con "manual" y sin folds creados,
-- zc/za dan "E490: No fold found"). Los folds manuales con zf se pueden crear a mano.
opt.foldmethod = "manual"
opt.foldenable = false
