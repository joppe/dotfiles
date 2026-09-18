-- diffview.nvim — rich git diff and file history viewer
-- Opens a full-screen diff layout for reviewing changes or merge conflicts.
-- Usage: <leader>gv open diff | <leader>gV close | <leader>gh file history | <leader>gH branch history
-- Docs: https://github.com/sindrets/diffview.nvim
return {
  "sindrets/diffview.nvim",
  keys = {
    { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "DiffView Open" },
    { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "DiffView Close" },
    { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "File Git History" },
    { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "Branch Git History" },
  },
  opts = {},
}
