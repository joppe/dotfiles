-- mini.surround — add, delete, replace surrounding pairs
-- All mappings use the gs prefix to avoid conflicts.
-- Usage: gsa<motion><pair> add | gsd<pair> delete | gsr<old><new> replace
-- Example: gsaiw" wraps word in quotes | gsd" removes quotes | gsr"' changes to single quotes
-- Docs: https://github.com/echasnovski/mini.surround
return {
  "echasnovski/mini.surround",
  version = "*",
  -- Use gs prefix to avoid conflicts with s (substitute) and S
  opts = {
    mappings = {
      add = "gsa",            -- Add surrounding in Normal and Visual modes
      delete = "gsd",         -- Delete surrounding
      find = "gsf",           -- Find surrounding (to the right)
      find_left = "gsF",      -- Find surrounding (to the left)
      highlight = "gsh",      -- Highlight surrounding
      replace = "gsr",        -- Replace surrounding
      update_n_lines = "gsn", -- Update `n_lines`
    },
  },
}
