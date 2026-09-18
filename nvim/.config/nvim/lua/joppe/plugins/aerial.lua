-- aerial.nvim — code outline / symbol tree panel
-- Displays a navigable tree of document symbols (functions, classes, etc.)
-- sourced from LSP or Treesitter.
-- Usage: <leader>co to toggle panel | { / } to jump between symbols
-- Docs: https://github.com/stevearc/aerial.nvim
return {
  "stevearc/aerial.nvim",
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    { "<leader>co", "<cmd>AerialToggle!<cr>", desc = "Code Outline (Aerial)" },
  },
  opts = {
    -- Navigate between symbols using { and } in the aerial window
    on_attach = function(bufnr)
      vim.keymap.set("n", "{", "<cmd>AerialPrev<CR>", { buffer = bufnr, desc = "Aerial Prev Symbol" })
      vim.keymap.set("n", "}", "<cmd>AerialNext<CR>", { buffer = bufnr, desc = "Aerial Next Symbol" })
    end,
    -- Show aerial as a side panel
    layout = {
      max_width = { 40, 0.2 },
      width = nil,
      min_width = 20,
      win_opts = {},
      default_direction = "prefer_right",
      placement = "window",
    },
  },
}
