-- rustaceanvim — enhanced Rust development via rust-analyzer
-- Extends LSP with Rust-specific actions: expand macros, open docs, run/debug
-- targets, structural search/replace. Supersedes rust-tools.nvim.
-- Usage: :RustLsp <action> | hover actions via K in Rust buffers
-- Docs: https://github.com/mrcjkb/rustaceanvim
return {
  "mrcjkb/rustaceanvim",
  version = "^6", -- Recommended
  lazy = false, -- This plugin is already lazy
}
