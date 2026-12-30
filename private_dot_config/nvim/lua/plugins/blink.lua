return {
  "saghen/blink.cmp",
  dependencies = {
    {
      "ribru17/blink-cmp-spell",
      ft = { "tex", "bib", "markdown", "text", "gitcommit" },
    },
  },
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
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        tex = { "lsp", "path", "snippets", "spell", "buffer" },
        bib = { "lsp", "path", "snippets", "spell", "buffer" },
        markdown = { "lsp", "path", "snippets", "spell", "buffer" },
        text = { "lsp", "path", "snippets", "spell", "buffer" },
        gitcommit = { "lsp", "path", "snippets", "spell", "buffer" },
      },
      providers = {
        lsp = {
          transform_items = function(_, items)
            local blocked = {
              [vim.lsp.protocol.CompletionItemKind.File] = true,
              [vim.lsp.protocol.CompletionItemKind.Folder] = true,
            }
            return vim.tbl_filter(function(item)
              return not blocked[item.kind]
            end, items)
          end,
          score_offset = 2,
        },
        path = {
          enabled = true,
        },
        buffer = {
          enabled = true,
          score_offset = -2,
          max_items = 3,
        },
        spell = {
          name = "Spell",
          module = "blink-cmp-spell",
          score_offset = -1,
          opts = {
            max_entries = 10,
            preselect_current_word = false,
            enable_in_context = function()
              local row, col = unpack(vim.api.nvim_win_get_cursor(0))
              local line = vim.api.nvim_get_current_line()
              local before_cursor = line:sub(1, col)

              -- Suppress spell suggestions while typing a LaTeX macro like \subf
              if vim.bo.filetype == "tex" and before_cursor:match("\\%a*$") then
                return false
              end

              -- Also skip @nospell captures (math, commands, etc.) when treesitter is active
              local ok, captures = pcall(vim.treesitter.get_captures_at_pos, 0, row - 1, math.max(col - 1, 0))
              if ok then
                for _, cap in ipairs(captures) do
                  if cap.capture == "nospell" then
                    return false
                  end
                end
              end

              return true
            end,
          },
        },
        snippets = {
          opts = {
            use_label_description = true,
          },
        },
      },
    },

    completion = {
      ghost_text = { enabled = false },
      menu = {
        auto_show = true,
        border = "none", -- or "solid" / "single"
        winblend = 0,
        scrollbar = true,
        draw = {
          padding = { 1, 0 },
          -- gap = 1,
          columns = {
            { "kind_icon" },
            { "label", "label_description" },
            -- { "source_name" },
          },
          components = {
            label = {
              width = { max = 10 },
            },

            label_description = {
              width = { max = 20 },
            },

            kind_icon = {
              width = { max = 2 },
            },

            kind = {
              width = { max = 12 },
            },

            source_name = {
              width = { max = 10 },
            },
          },
        },
      },
      documentation = {
        auto_show = false,
        window = {
          border = "solid", -- or "solid"
          max_width = 56,
          scrollbar = false,
        },
      },
      trigger = {
        show_on_trigger_character = true,
        show_on_keyword = true,
        show_on_accept_on_trigger_character = true,
      },
    },

    snippets = {
      preset = "luasnip",
    },
  },
}
