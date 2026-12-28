local opt = vim.opt
local o = vim.o
local g = vim.g

-- Indenting
opt.tabstop = 2 -- 2 spaces for tabs
opt.shiftwidth = 2 -- 2 spaces for indent width
opt.softtabstop = 2
opt.expandtab = true -- expand tab to spaces
opt.autoindent = true -- copy indent from current line when starting new one

-- Numbers
opt.number = true
opt.relativenumber = true

-- Windows
opt.splitright = true -- split vertical window to the right
opt.splitbelow = true -- split horizontal window to the bottom

o.clipboard = "unnamedplus"
o.cursorline = true
opt.termguicolors = true

-- Mapping
g.mapleader = " "

-- disable netrw at the very start of your init.lua
g.loaded_netrw = 1
g.loaded_netrwPlugin = 1

opt.grepprg = "rg --vimgrep"
opt.grepformat = "%f:%l:%c:%m"

-- spelling (restricted to prose filetypes only to avoid flagging code identifiers)
opt.spelllang = "en_us"
opt.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "gitcommit", "text", "rst" },
  callback = function()
    vim.opt_local.spell = true
  end,
})

-- patch for fugitive/diffget https://github.com/neovim/neovim/issues/22696#issuecomment-3906586437
vim.opt.diffopt:remove("linematch:40")
