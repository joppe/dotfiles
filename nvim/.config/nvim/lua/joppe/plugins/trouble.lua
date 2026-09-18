-- trouble.nvim — pretty diagnostics, references, and quickfix list
-- Replaces the default quickfix/loclist with a structured, navigable panel
-- showing diagnostics, LSP references, symbols, and more.
-- Usage: <leader>xx diagnostics | <leader>xX buffer diag | <leader>cs symbols
--        <leader>xL loclist | <leader>xQ quickfix
-- Docs: https://github.com/folke/trouble.nvim
return {
  "folke/trouble.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  keys = {
    { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (Trouble)" },
    { "<leader>xX", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer Diagnostics (Trouble)" },
    { "<leader>cs", "<cmd>Trouble symbols toggle focus=false<cr>", desc = "Symbols (Trouble)" },
    { "<leader>xL", "<cmd>Trouble loclist toggle<cr>", desc = "Location List (Trouble)" },
    { "<leader>xQ", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix List (Trouble)" },
  },
  opts = {},
}
