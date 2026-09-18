-- render-markdown.nvim — renders markdown in-buffer without leaving Neovim
-- Replaces raw markdown syntax with formatted output: headings, code blocks,
-- tables, checkboxes, and more. Powered by Treesitter.
-- Docs: https://github.com/MeanderingProgrammer/render-markdown.nvim
return {
  "MeanderingProgrammer/render-markdown.nvim",
  opts = {},
  dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" }, -- if you prefer nvim-web-devicons
}
