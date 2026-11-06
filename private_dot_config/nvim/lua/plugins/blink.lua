return {
  "saghen/blink.cmp",
  opts = {
    -- Insert-mode completion
    keymap = {
      preset = "none",
      ["<Tab>"] = {},
      ["<S-Tab>"] = {},
    },

    -- Command-line completion
    cmdline = {
      keymap = {
        preset = "none",

        ["<C-J>"] = {},
        ["<C-K>"] = {},
      },

      completion = {
        ghost_text = { enabled = false },
        menu = {
          auto_show = true,
        },

        list = {
          selection = {
            preselect = false,
          },
        },
      },
    },

    sources = {
      default = { "path", "lsp", "snippets" },
      providers = {
        buffer = { enabled = false },
      },
    },

    completion = {
      ghost_text = { enabled = false },
      menu = {
        auto_show = true,
      },
      trigger = {
        show_on_trigger_character = true,
        show_on_keyword = false,
        show_on_accept_on_trigger_character = true,
      },
    },

    snippets = {
      preset = "luasnip",
    },
  },
}
