-- Rust mínimo: LSP (rust-analyzer) y resaltado. Sin el extra lang.rust de
-- LazyVim, que añade rustaceanvim, crates.nvim, depurador y tests.
-- Formatear al guardar con rustfmt: ~/.vim/after/ftplugin/rust.vim.
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        rust_analyzer = {
          mason = false, -- usa el rust-analyzer del sistema (pacman), como clangd
          settings = {
            ["rust-analyzer"] = {
              -- Al guardar pasa clippy en vez de `cargo check`: además de los
              -- errores, avisa de código poco idiomático (y explica por qué).
              check = { command = "clippy" },
            },
          },
        },
      },
    },
  },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = { ensure_installed = { "rust", "toml" } },
  },
}
