-- En el explorador de ficheros, `/` busca dentro del propio árbol y solo deja
-- los resultados que coinciden: sin las carpetas padre ni la sangría del árbol.
-- Al borrar el texto de búsqueda vuelve el árbol normal.
return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          -- Find File: compara solo el nombre del fichero, no la ruta entera.
          files = {
            finder = function(opts, ctx)
              local finder = require("snacks.picker.source.files").files(opts, ctx)
              return function(cb)
                return finder(function(item)
                  if item.file then
                    item.text = vim.fn.fnamemodify(item.file, ":t")
                  end
                  cb(item)
                end)
              end
            end,
          },
          explorer = {
            -- Envuelve el finder del explorador: cuando hay texto de búsqueda,
            -- quita los padres (keep_parents) y el modo árbol (tree).
            finder = function(opts, ctx)
              local explorer = require("snacks.picker.source.explorer")
              local searching = not ctx.filter:is_empty()
              local o = searching and vim.tbl_extend("force", opts, { tree = false }) or opts
              local finder = explorer.explorer(o, ctx)
              -- El finder original activa keep_parents al buscar; lo desactivamos.
              ctx.picker.matcher.opts.keep_parents = false
              -- Buscando: ruta relativa completa; normal: solo el nombre.
              ctx.picker.opts.formatters.file.filename_only = not searching
              if not searching or type(finder) ~= "function" then
                return finder
              end
              -- Como yazi: se compara solo el nombre del fichero o carpeta, no la ruta
              -- entera (si no, todo lo que cuelga de una carpeta "P11" también coincide).
              return function(cb)
                return finder(function(item)
                  if item.file and not item.internal then
                    item.text = vim.fn.fnamemodify(item.file, ":t")
                  end
                  cb(item)
                end)
              end
            end,
          },
        },
      },
    },
  },
}
