-- typr — typing speed practice inside Neovim
-- Provides a typing test with WPM/accuracy stats. Built on the volt UI framework.
-- Usage: :Typr to start a session | :TyprStats to view history
-- Docs: https://github.com/nvzone/typr
local config = {
  "nvzone/typr",
  dependencies = "nvzone/volt",
  opts = {},
  cmd = { "Typr", "TyprStats" },
}

return config
