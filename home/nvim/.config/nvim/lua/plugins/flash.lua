-- flash.nvim sustituye f/F/t/T/;/, por su propia versión, que atenúa (gris) todo
-- el texto al pulsarlas. Apago ese modo: f/t/;/, vuelven a ser los de Vim.
-- Lo demás de flash (s, S, <C-Space>) sigue igual.
return {
  {
    "folke/flash.nvim",
    opts = { modes = { char = { enabled = false } } },
  },
}
