-- markdown-preview.nvim — live browser preview for markdown files
-- Opens a browser tab with auto-refreshing rendered markdown.
-- Usage: :MarkdownPreview to start | :MarkdownPreviewStop to stop | :MarkdownPreviewToggle
-- Docs: https://github.com/iamcco/markdown-preview.nvim
return {
  "iamcco/markdown-preview.nvim",
  cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
  build = "cd app && yarn install",
  init = function()
    vim.g.mkdp_filetypes = { "markdown" }
  end,
  ft = { "markdown" },
}
