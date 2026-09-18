-- nvim-lint — asynchronous linter runner
-- Triggers linters on BufEnter, BufWritePost, and InsertLeave. JS/TS linter
-- is detected per-buffer from root markers:
--   eslint.config.js → eslint | biome.json → biomejs | .oxlintrc.json → oxlint
--   deno.json → deno | always: pylint for Python
-- Usage: <leader>l to manually trigger linting on current file
-- Docs: https://github.com/mfussenegger/nvim-lint
return {
  "mfussenegger/nvim-lint",
  event = {
    "BufReadPre",
    "BufNewFile",
  },
  config = function()
    local lint = require("lint")

    local js_fts = { "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte" }

    -- Base linters always applied
    lint.linters_by_ft = {
      python = { "pylint" },
    }

    local function get_js_linters(bufnr)
      if vim.fs.root(bufnr, { "eslint.config.js" }) ~= nil then
        return { "eslint" }
      elseif vim.fs.root(bufnr, { "biome.json" }) ~= nil then
        return { "biomejs" }
      elseif vim.fs.root(bufnr, { ".oxlintrc.json" }) ~= nil then
        return { "oxlint" }
      elseif vim.fs.root(bufnr, { "deno.json", "deno.jsonc" }) ~= nil then
        return { "deno" }
      end
      return {}
    end

    local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      group = lint_augroup,
      callback = function(args)
        local bufnr = args.buf
        local ft = vim.bo[bufnr].filetype

        if vim.tbl_contains(js_fts, ft) then
          local linters = get_js_linters(bufnr)
          if #linters > 0 then
            lint.try_lint(linters, { ignore_errors = true })
          end
        else
          lint.try_lint(nil, { ignore_errors = true })
        end
      end,
    })

    vim.keymap.set("n", "<leader>l", function()
      lint.try_lint(nil, { ignore_errors = true })
    end, { desc = "Trigger linting for current file" })
  end,
}
