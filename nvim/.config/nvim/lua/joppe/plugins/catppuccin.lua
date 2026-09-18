-- catppuccin — Soothing pastel colorscheme (active theme)
-- Flavours: latte (light), frappe, macchiato, mocha (dark). Currently: mocha.
-- Docs: https://github.com/catppuccin/nvim
local config = {
  "catppuccin/nvim",
  name = "catppuccin",
  priority = 1000,
  config = function()
    require("catppuccin").setup({
      flavour = "mocha", -- latte, frappe, macchiato, mocha
    })

    vim.cmd.colorscheme("catppuccin")
  end,
}

return config
