-- crates.nvim — Cargo.toml helper for Rust projects
-- Shows crate versions inline, provides cmp completions for crate names/versions,
-- and allows upgrading crates without leaving Neovim.
-- Usage: <leader>rcu to upgrade all crates | activates automatically in .toml files
-- Docs: https://github.com/saecki/crates.nvim
return {
  "saecki/crates.nvim",
  ft = { "toml" },
  config = function(_, opts)
    local crates = require("crates")

    crates.setup(opts)

    -- Setup cmp source for autocomplete
    require("cmp").setup.buffer({
      sources = { { name = "crates" } },
    })

    crates.show()

    vim.keymap.set("n", "<leader>rcu", function()
      require("crates").upgrade_all_crates()
    end, { desc = "Upgrade all crates" })
  end,
}
