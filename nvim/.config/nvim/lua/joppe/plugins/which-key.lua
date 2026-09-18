-- which-key.nvim — keymap hint popup
-- Shows available keybindings in a popup after a short delay (300ms) when
-- a leader or prefix key is pressed. Helps discover and remember mappings.
-- Usage: press <leader> and wait to see all registered bindings
-- Docs: https://github.com/folke/which-key.nvim
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  init = function()
    vim.o.timeout = true
    vim.o.timeoutlen = 300
  end,
  opts = {
    -- your configuration comes here
    -- or leave it empty to use the default settings
    -- refer to the configuration section below
  },
}
