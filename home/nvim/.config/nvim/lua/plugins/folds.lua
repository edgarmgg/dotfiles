-- Sin plegado de bloques: LazyVim activa folds con treesitter (opts.folds).
-- Junto con foldmethod = "manual" en options.lua, zc/za/zM ya no pliegan nada.
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { folds = { enable = false } },
  },
}
