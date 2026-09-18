-- nvim-dap-python — Python debug adapter (debugpy)
-- Uses debugpy installed via Mason. Lazy-loaded on Python filetypes only.
-- Usage: <leader>dpr run test method under cursor
-- Docs: https://github.com/mfussenegger/nvim-dap-python
return {
  "mfussenegger/nvim-dap-python",
  ft = "python",
  dependencies = {
    "mfussenegger/nvim-dap",
    "rcarriga/nvim-dap-ui",
  },
  config = function(_, opts)
    local path = "~/.local/share/nvim/mason/packages/debugpy/venv/bin/python"

    require("dap-python").setup(path, opts)

    vim.keymap.set("n", "<leader>dpr", function()
      require("dap-python").test_method()
    end, { desc = "Run test method" })
  end,
}
