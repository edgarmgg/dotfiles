-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- En C/C++ uso el cindent clásico en vez del indentexpr de treesitter: este no
-- sangraba la línea siguiente a `case X:` al escribir (return quedaba a la altura del case).
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp" },
  callback = function(args)
    -- schedule: LazyVim fija el indentexpr de treesitter en su propio FileType.
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(args.buf) then
        return
      end
      vim.bo[args.buf].indentexpr = ""
      vim.bo[args.buf].cindent = true
      vim.bo[args.buf].cinoptions = "g1,h1,N-s,j1"
    end)
  end,
})

-- clangd responde "-32602: trying to get AST for non-added document" cuando
-- le llega una petición (resaltado, tokens...) de un buffer que ya cerré o
-- recargué. Es una carrera inofensiva, así que no muestro ese aviso.
local notify = vim.notify
vim.notify = function(msg, ...)
  if type(msg) == "string" and msg:find("non-added document", 1, true) then
    return
  end
  return notify(msg, ...)
end
