return {
  "lervag/vimtex",
  lazy = false, -- VimTeX recommends not lazy-loading
  init = function()
    -- VimTeX configuration goes here
    vim.g.vimtex_view_method = "sioyek"
    vim.g.vimtex_quickfix_open_on_warning = 0
    vim.g.vimtex_syntax_conceal = {
      labels = 0,
    }
    -- vim.g.vimtex_toc_config = {
    --   name = "TOC",
    --   split_width = 25, -- Make the sidebar thinner and less intrusive (default is 30)
    --   show_help = 0, -- Remove the bulky help/keybind instructions at the top
    --   show_numbers = 1, -- Keeps section numbers, change to 0 if you want pure titles
    --   indent_levels = 1, -- Visually indents subsections cleanly
    -- }
    -- vim.api.nvim_create_autocmd("BufWinEnter", {
    --   pattern = "*",
    --   callback = function()
    --     if vim.bo.filetype == "vimtex-toc" then
    --       vim.opt_local.wrap = true -- Force text wrapping on
    --       vim.opt_local.linebreak = true -- Wrap at clean word boundaries
    --       vim.opt_local.list = false -- Hide trailing whitespace characters if they break wrapping
    --     end
    -- end,
    -- })
  end,
}
