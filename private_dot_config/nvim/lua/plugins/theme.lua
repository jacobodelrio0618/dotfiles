-- return {
--   {
--     "rebelot/kanagawa.nvim",
--     opts = {
--       theme = "wave", -- The darkest version
--       background = { dark = "wave" },
--       colors = {
--         theme = {
--           all = {
--             ui = { bg_gutter = "none" },
--           },
--         },
--       },
--       overrides = function(colors)
--         return {
--           ["Normal"] = { bg = "#000000" },
--           ["NormalFloat"] = { bg = "#000000" },
--           ["FloatBorder"] = { bg = "#000000" },
--         }
--       end,
--     },
--   },
--   {
--     "LazyVim/LazyVim",
--     opts = { colorscheme = "kanagawa-wave" },
--   },
-- }
return {
  {
    "neanias/everforest-nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("everforest").setup({
        background = "hard",
        transparent_background_level = 0,
        on_highlights = function(hl, palette)
          -- Main editor backgrounds
          hl.Normal = { fg = palette.fg, bg = "#1E2326" }
          -- Force pure black on statusline highlight groups
          -- hl.StatusLine = { fg = palette.fg, bg = "#000000" }
          -- hl.StatusLineNC = { fg = palette.grey, bg = "#000000" }
          -- hl.TabLineFill = { bg = "#000000" }
        end,
      })
      vim.cmd.colorscheme("everforest")
    end,
  },
  {
    "LazyVim/LazyVim",
    opts = { colorscheme = "everforest" },
  },
}
