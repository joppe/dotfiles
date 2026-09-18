-- conform.nvim — lightweight formatter plugin
-- Runs formatters on save (1500ms timeout). Formatter selection is detected
-- per-buffer from project root markers:
--   biome.json → biome | .oxfmtrc.jsonc → oxfmt | deno.json → deno_fmt
--   .prettierrc → prettierd/prettier | always: stylua, isort+black, gofumpt, zigfmt
-- Usage: <leader>mp to format manually | :ConformInfo to inspect active formatters
-- Docs: https://github.com/stevearc/conform.nvim
local js_fts = { "javascript", "typescript", "javascriptreact", "typescriptreact", "css", "html", "json", "graphql", "svelte", "markdown", "yaml" }

local function get_js_formatters(bufnr)
  if vim.fs.root(bufnr, { "biome.json" }) ~= nil then
    return {
      javascript = { "biome", "biome-organize-imports" },
      typescript = { "biome", "biome-organize-imports" },
      javascriptreact = { "biome", "biome-organize-imports" },
      typescriptreact = { "biome", "biome-organize-imports" },
      css = { "biome", "biome-organize-imports" },
      html = { "biome" },
      json = { "biome" },
      graphql = { "biome" },
    }
  elseif vim.fs.root(bufnr, { ".oxfmtrc.jsonc" }) ~= nil then
    return {
      javascript = { "oxfmt" },
      typescript = { "oxfmt" },
      javascriptreact = { "oxfmt" },
      typescriptreact = { "oxfmt" },
      css = { "oxfmt" },
      html = { "oxfmt" },
      json = { "oxfmt" },
    }
  elseif vim.fs.root(bufnr, { "deno.json", "deno.jsonc" }) ~= nil then
    return {
      javascript = { "deno_fmt" },
      typescript = { "deno_fmt" },
      javascriptreact = { "deno_fmt" },
      typescriptreact = { "deno_fmt" },
      css = { "deno_fmt" },
      html = { "deno_fmt" },
      json = { "deno_fmt" },
    }
  elseif vim.fs.root(bufnr, { ".prettierrc", ".prettierrc.json", ".prettierrc.js", "prettier.config.js" }) ~= nil then
    local prettier = { "prettierd", "prettier", stop_after_first = true }
    return {
      javascript = prettier,
      typescript = prettier,
      javascriptreact = prettier,
      typescriptreact = prettier,
      svelte = prettier,
      css = prettier,
      html = prettier,
      json = prettier,
      markdown = prettier,
      graphql = prettier,
      yaml = prettier,
    }
  end
  return {}
end

return {
  "stevearc/conform.nvim",
  event = { "BufReadPre", "BufNewFile" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>mp",
      function()
        require("conform").format({ async = true })
      end,
      mode = "",
      desc = "Format buffer",
    },
  },
  config = function()
    local conform = require("conform")

    -- Base formatters that always apply
    local base_formatters = {
      lua = { "stylua" },
      python = { "isort", "black" },
      go = { "gofumpt", "goimports-reviser", "golines" },
      terraform = { "terraform_fmt" },
      tf = { "terraform_fmt" },
      zig = { "zigfmt" },
    }

    -- Per-filetype functions for JS/TS ecosystem (detected per buffer)
    for _, ft in ipairs(js_fts) do
      base_formatters[ft] = function(bufnr)
        local ft_formatters = get_js_formatters(bufnr)
        return ft_formatters[vim.bo[bufnr].filetype] or {}
      end
    end

    conform.setup({
      notify_on_error = false,
      formatters_by_ft = base_formatters,
      default_format_opts = {
        lsp_format = "fallback",
      },
      format_on_save = {
        timeout_ms = 1500,
        lsp_fallback = true,
      },
    })
  end,
}
