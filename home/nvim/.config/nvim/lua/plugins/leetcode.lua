-- leetcode.nvim: resolver problemas de LeetCode dentro de nvim.
-- Se abre con `:Leet` (o lanzando `nvim leetcode.nvim`). La primera vez pide
-- la cookie de sesión de leetcode.com para entrar en la cuenta.
return {
  {
    "kawre/leetcode.nvim",
    dependencies = {
      "MunifTanjim/nui.nvim",
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
    },
    cmd = "Leet",
    lazy = vim.fn.argv(0, -1) ~= "leetcode.nvim",
    opts = {
      arg = "leetcode.nvim",
      lang = "cpp",
      picker = { provider = "snacks-picker" },
    },
  },
}
