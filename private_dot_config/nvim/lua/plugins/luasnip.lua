-- return {
--   "L3MON4D3/LuaSnip",
--
--   opts = {
--     keep_roots = true,
--     link_roots = true,
--
--     -- Setting exit_roots = false means jumping forward past the $0 node
--     -- doesn't automatically delete the snippet history tree
--     exit_roots = false,
--
--     link_children = true,
--
--     -- Disable region checking so moving the cursor outside DOES NOT exit the snippet:
--     region_check_events = nil,
--     delete_check_events = nil,
--
--     enable_autosnippets = true,
--   },
--
--   config = function(_, opts)
--     local ls = require("luasnip")
--
--     ls.setup(opts)
--
--     -- Highlight for LuaSnip placeholder/default text
--     vim.api.nvim_set_hl(0, "LuaSnipPlaceholder", {
--       fg = "#f38ba8",
--       italic = true,
--     })
--
--     require("luasnip.loaders.from_lua").lazy_load({
--       paths = { "~/.config/nvim/lua/snippets" },
--     })
--   end,
-- }

return {
  "L3MON4D3/LuaSnip",

  opts = {
    keep_roots = true,
    link_roots = true,
    exit_roots = false,
    link_children = true,
    enable_autosnippets = true,
    region_check_events = "TextChangedI",
  },

  config = function(_, opts)
    local ls = require("luasnip")

    -- Unvisited: placeholder exists but has not been entered yet.
    vim.api.nvim_set_hl(0, "LuasnipInsertNodeUnvisited", {
      fg = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).fg,
      bg = vim.api.nvim_get_hl(0, { name = "Comment", link = false }).bg,
      bold = false,
    })

    -- Active: currently editing this placeholder.
    vim.cmd("hi link LuasnipInsertNodeActive None")

    -- Visited: explicitly remove the inherited placeholder highlight.
    vim.cmd("hi link LuasnipInsertNodeVisited None")

    ls.setup(opts)

    require("luasnip.loaders.from_lua").lazy_load({
      paths = { "~/.config/nvim/lua/snippets" },
    })
  end,
}
