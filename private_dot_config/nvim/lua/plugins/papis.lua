-- return {
--   "jghauser/papis.nvim",
--   dependencies = {
--     "kkharji/sqlite.lua",
--     "MunifTanjim/nui.nvim",
--     -- If not already installed, you may also want one of:
--     -- "hrsh7th/nvim-cmp",
--     -- "saghen/blink.cmp",
--
--     -- Choose one of the following two if not already installed:
--     -- "nvim-telescope/telescope.nvim",
--     -- "folke/snacks.nvim",
--   },
--   config = function()
--     require("papis").setup({
--       enable_keymaps = true,
--
--       init_filetypes = { "markdown", "norg", "yaml", "typst", "tex" },
--
--       cite_formats = {
--         tex = {
--           start_str = "",
--           end_str = "",
--           separator_str = ", ",
--         },
--       },
--     })
--   end,
-- }

return {
  "jghauser/papis.nvim",
  dependencies = {
    "kkharji/sqlite.lua",
    "MunifTanjim/nui.nvim",
    -- If not already installed, you may also want one of:
    -- "hrsh7th/nvim-cmp",
    -- "saghen/blink.cmp",

    -- Choose one of the following two if not already installed:
    -- "nvim-telescope/telescope.nvim",
    "folke/snacks.nvim",
  },
  config = function()
    local papis_actions = require("papis.search.snacks.actions")

    -- Keep Papis' normal ref_insert behavior, then return to Insert mode
    papis_actions.ref_insert_insert = function(picker, item)
      papis_actions.ref_insert(picker, item)

      vim.schedule(function()
        vim.cmd("startinsert")
      end)
    end

    require("papis").setup({
      enable_keymaps = true,

      init_filetypes = { "markdown", "norg", "yaml", "typst", "tex" },

      cite_formats = {
        tex = {
          start_str = "",
          end_str = "",
          separator_str = ", ",
        },
      },

      search = {
        picker_keymaps = {
          ["<CR>"] = {
            "ref_insert_insert",
            mode = { "n", "i" },
            desc = "(Papis) Insert ref and stay in Insert mode",
          },
        },
      },
    })
  end,
}
