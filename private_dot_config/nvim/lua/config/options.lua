-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.spell = false
vim.opt.textwidth = 70
vim.opt.wrap = true
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.showbreak = "↳ "
vim.opt.statuscolumn = " %s%l "
vim.opt.expandtab = true
vim.opt.tabstop = 2
vim.opt.softtabstop = 2
vim.opt.shiftwidth = 2
vim.opt.conceallevel = 0
vim.opt.cmdheight = 1
vim.opt.laststatus = 3

vim.o.winborder = "single"
vim.g.autoformat = false

vim.diagnostic.config({
  update_in_insert = true,
  underline = true,
  virtual_text = false,
})
-- vim.g.lazyvim_lua_lsp = "emmylua_ls"
