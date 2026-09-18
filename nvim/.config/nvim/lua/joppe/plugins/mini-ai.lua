-- mini.ai — enhanced a/i text objects
-- Extends built-in text objects with smarter and additional targets.
-- Key objects: af/if (function), ac/ic (class), aa/ia (argument),
--              aq/iq (any quote), ab/ib (any bracket)
-- Works seamlessly with d, c, y, v operators.
-- Docs: https://github.com/echasnovski/mini.ai
return {
  "echasnovski/mini.ai",
  version = "*",
  opts = {
    n_lines = 500, -- Number of lines within which to search for textobject
  },
  -- Adds enhanced a/i textobjects:
  -- af/if  = function
  -- ac/ic  = class
  -- aa/ia  = argument
  -- aq/iq  = any quote
  -- ab/ib  = bracket (any of ([{)
  -- and more...
}
