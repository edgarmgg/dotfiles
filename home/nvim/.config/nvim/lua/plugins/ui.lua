-- Retoques de aspecto: diagnósticos en línea, barra de pestañas y barra de estado.
return {
  -- Diagnósticos: el texto solo sale en la línea del cursor, con un único "●"
  -- delante (antes salía uno por error y tapaba el código). Los errores van antes
  -- que los avisos. En el resto de líneas queda solo el subrayado y el signo.
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        severity_sort = true,
        virtual_text = {
          current_line = true,
          spacing = 2,
          prefix = "●",
        },
      },
    },
  },

  -- Pestañas: sin cruces de cerrar, sin cursiva y con el recuento de errores
  -- compacto. Se siguen ocultando cuando solo hay un fichero abierto.
  {
    "akinsho/bufferline.nvim",
    opts = {
      options = {
        show_buffer_close_icons = false,
        show_close_icon = false,
        separator_style = "thin",
        modified_icon = "●",
        diagnostics_indicator = function(count, level)
          return (level:match("error") and " " or " ") .. count
        end,
      },
      -- Por defecto la pestaña activa y las que tienen diagnósticos van en cursiva.
      highlights = {
        buffer_selected = { italic = false, bold = true },
        diagnostic_selected = { italic = false, bold = true },
        error_selected = { italic = false, bold = true },
        error_diagnostic_selected = { italic = false, bold = true },
        warning_selected = { italic = false, bold = true },
        warning_diagnostic_selected = { italic = false, bold = true },
        hint_selected = { italic = false, bold = true },
        info_selected = { italic = false, bold = true },
      },
    },
  },

  -- Barra de estado: separadores finos en vez de flechas powerline, y fuera los
  -- trozos que sobraban (actualizaciones de lazy.nvim y "Top/Bot"). Se deja
  -- línea:columna para controlar el límite de 80 columnas.
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      opts.options = vim.tbl_deep_extend("force", opts.options or {}, {
        component_separators = { left = "│", right = "│" },
        section_separators = { left = "", right = "" },
      })
      opts.sections.lualine_x = {
        {
          function() return require("noice").api.status.command.get() end,
          cond = function() return package.loaded["noice"] and require("noice").api.status.command.has() end,
        },
        {
          function() return require("noice").api.status.mode.get() end,
          cond = function() return package.loaded["noice"] and require("noice").api.status.mode.has() end,
        },
        "diff",
      }
      opts.sections.lualine_y = { "progress", "location" }
      return opts
    end,
  },
}
