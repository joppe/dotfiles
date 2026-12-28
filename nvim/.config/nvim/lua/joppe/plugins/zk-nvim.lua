-- zk-nvim — Zettelkasten note-taking integration
-- Connects to the zk CLI to create, search, and link markdown notes.
-- Uses Snacks.picker for all pickers (find notes, tags, links, etc.).
-- Usage: <leader>zn create new note | :ZkNotes search | :ZkTags browse tags
-- Docs: https://github.com/zk-org/zk-nvim
return {
  "zk-org/zk-nvim",
  ft = "markdown",
  config = function()
    require("zk").setup({
      picker = "snacks_picker",
    })
  end,
  keys = {
    { "<leader>zn", "<Cmd>ZkNew { title = vim.fn.input('Title: ') }<CR>", desc = "Zk New" },
  },
}
