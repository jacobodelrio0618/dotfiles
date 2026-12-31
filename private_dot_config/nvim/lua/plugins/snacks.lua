local function get_leftmost_float_col()
  local min_col = vim.o.columns

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local config = vim.api.nvim_win_get_config(win)

    if config.relative ~= "" then
      min_col = math.min(min_col, config.col)
    end
  end

  return min_col
end

return {
  "snacks.nvim",
  opts = {

    lazygit = {
      win = {
        border = "single",
      },
      config = {
        gui = {
          border = "hidden",
        },
      },
    },

    styles = {
      lazygit = {
        border = "single",
      },
      snacks_image = {
        relative = "editor",
        anchor = "SW",
        row = math.max(0, vim.o.lines - vim.o.cmdheight - 0),
        -- row = 3,
        col = vim.o.columns - get_leftmost_float_col() - 1,
        border = "single",
      },
      notification = {
        wo = {
          winblend = 0, -- Override snacks' default winblend = 5
          -- winhighlight = "Normal:SnacksNotifierSolid,NormalFloat:SnacksNotifierSolid,FloatBorder:SnacksNotifierSolidBorder",
        },
      },
    },

    explorer = {
      enabled = true,
      replace_netrw = false,
      trash = true,
    },

    picker = {
      enabled = true,
      actions = {
        insert_file_path = function(picker, item)
          item = item or picker:current()

          if not item or not item.file or item.dir then
            return
          end

          -- Recover the original editing window.
          local win = picker.main

          if not vim.api.nvim_win_is_valid(win) then
            vim.notify("Original editing window not found", vim.log.levels.ERROR)
            return
          end

          local buf = vim.api.nvim_win_get_buf(win)

          -- Only allow this action from LaTeX buffers.
          if vim.bo[buf].filetype ~= "tex" then
            vim.notify("Insert file path is only available in LaTeX buffers", vim.log.levels.WARN)
            return
          end

          local cursor = vim.api.nvim_win_get_cursor(win)

          -- Get the VimTeX main document.
          local vimtex = vim.b[buf].vimtex
          local main_file = vimtex and vimtex.tex

          if not main_file or main_file == "" then
            vim.notify("VimTeX main file not found", vim.log.levels.ERROR)
            return
          end

          -- Use the directory containing main.tex as the base.
          local base = vim.fs.dirname(vim.fs.normalize(vim.fn.fnamemodify(main_file, ":p")))

          -- Resolve the selected file to an absolute path.
          local file = vim.fs.normalize(vim.fn.fnamemodify(item.file, ":p"))

          -- Calculate its path relative to main.tex.
          local path = vim.fs.relpath(base, file)

          if not path then
            vim.notify("Could not calculate relative path", vim.log.levels.ERROR)
            return
          end
          path = "./" .. path

          -- Check whether this was opened from a LuaSnip node.
          local node = require("utils.subfile_picker").take_node()

          picker:close()

          vim.schedule(function()
            if node then
              -- Insert directly into the LuaSnip node.
              node:set_text({ path })
              return
            end

            -- Otherwise, insert into the original editing buffer.
            if not vim.api.nvim_buf_is_valid(buf) then
              return
            end

            local row, col = cursor[1] - 1, cursor[2]

            vim.api.nvim_buf_set_text(buf, row, col, row, col, { path })

            if vim.api.nvim_win_is_valid(win) then
              vim.api.nvim_set_current_win(win)
              vim.api.nvim_win_set_cursor(win, {
                cursor[1],
                col + #path,
              })
            end
          end)
        end,
      },
      layout = {
        preset = "default",
        preview = true,
      },
      sources = {
        explorer = {
          win = {
            list = {
              keys = {
                ["<C-y>"] = {
                  "insert_file_path",
                  mode = { "n" },
                  desc = "Insert file path",
                },
              },
            },
          },
          layout = {
            preset = "default",
            preview = true,
          },
          exclude = {
            "*.aux",
            "*.bbl",
            "*.bcf",
            "*.blg",
            "*.fdb_latexmk",
            "*.fls",
            "*.log",
            "*.nav",
            "*.out",
            "*.run.xml",
            "*.snm",
            "*.synctex.gz",
            "*.toc",
            "*.xdv",
          },
          tree = true,
          watch = true,
          git_status = true,
          git_status_open = true,
          git_untracked = true,
          diagnostics = true,
          follow_file = true,
          focus = "list",
          auto_close = true,
        },
      },

      files = {
        exclude = {
          "*.aux",
          "*.bbl",
          "*.bcf",
          "*.blg",
          "*.fdb_latexmk",
          "*.fls",
          "*.log",
          "*.nav",
          "*.out",
          "*.run.xml",
          "*.snm",
          "*.synctex.gz",
          "*.toc",
          "*.xdv",
        },
      },
    },

    indent = {
      enabled = true,
      indent = {
        enabled = true, -- Hide inactive indent lines across the buffer
        char = "▏",
      },
      scope = {
        enabled = true, -- Show only the indent line for the current scope
        only_current = true,
        char = "▏",
        treesitter = {
          enabled = false,
        },
      },
      blank = {
        enabled = true, -- Keep scope line visible across blank lines
      },
    },

    notifier = {
      enabled = true,
      margin = { top = 1, right = 1, bottom = 0 }, -- Starts at row 3 (0-indexed: 0=row 1, 1=row 2, 2=row 3)
    },

    image = {
      enabled = true,
      doc = {
        inline = false,
        float = true,
        max_width = nil,
      },
      math = {
        enabled = true,
        latex = {
          font_size = "footnotesize",
          packages = { "amsmath", "amssymb", "amsfonts", "amscd", "mathtools" },
        },
      },
    },
    dashboard = {
      enabled = true,
      -- Responsive dashboard width
      width = math.max(30, math.min(64, vim.o.columns - 8)),
      -- Let Snacks centre the dashboard horizontally and vertically
      row = 999,
      col = nil,
      preset = {
        header = "",
        keys = {
          {
            icon = " ",
            key = "f",
            desc = "Find File",
            action = function()
              LazyVim.pick()()
            end,
          },
          {
            icon = " ",
            key = "n",
            desc = "New File",
            action = "ene | startinsert",
          },
          {
            icon = " ",
            key = "r",
            desc = "Recent Files",
            action = function()
              LazyVim.pick("oldfiles")()
            end,
          },
          {
            icon = " ",
            key = "g",
            desc = "Find Text",
            action = function()
              LazyVim.pick("live_grep")()
            end,
          },
          {
            icon = " ",
            key = "s",
            desc = "Restore Session",
            action = function()
              require("persistence").load()
            end,
          },
          {
            icon = " ",
            key = "p",
            desc = "Projects",
            action = function()
              Snacks.picker.projects()
            end,
          },
        },
      },

      sections = {
        {
          text = "",
          render = function(dashboard, pos)
            vim.schedule(function()
              local buf = dashboard.buf

              if not vim.api.nvim_buf_is_valid(buf) then
                return
              end

              local win = vim.fn.bufwinid(buf)

              if win == -1 then
                return
              end

              local image = vim.fn.stdpath("config") .. "/assets/dashimage.png"

              if vim.fn.filereadable(image) == 0 then
                return
              end

              local win_width = vim.api.nvim_win_get_width(win)
              local win_height = vim.api.nvim_win_get_height(win)

              Snacks.image.buf.attach(buf, {
                src = image,

                pos = {
                  pos[1],
                  pos[2],
                },

                max_width = math.max(1, math.min(win_width - 4, 64)),
                max_height = math.max(1, win_height - 12),

                auto_resize = true,
              })
            end)
          end,
        },

        { padding = 1 },
        -- Default shortcuts, with additional indentation
        {
          section = "keys",
          gap = 1,
          padding = 1,

          filter = function(item)
            return item.desc ~= "Config" and item.desc ~= "Lazy Extras"
          end,
        },

        -- Startup information
        {
          section = "startup",
        },
      },
    },
  },

  --- Bug fix wrapper: floating preview flickers on visual modes.

  config = function(_, opts)
    require("snacks").setup(opts)

    -- Hide bufferline/tabline while the Snacks dashboard is open
    local prev_showtabline = nil
    local dashboard_group = vim.api.nvim_create_augroup("SnacksDashboardTabline", { clear = true })

    vim.api.nvim_create_autocmd("User", {
      group = dashboard_group,
      pattern = "SnacksDashboardOpened",
      callback = function()
        if prev_showtabline == nil then
          prev_showtabline = vim.o.showtabline
        end
        vim.opt.showtabline = 0
      end,
    })

    vim.api.nvim_create_autocmd("User", {
      group = dashboard_group,
      pattern = "SnacksDashboardClosed",
      callback = function()
        if prev_showtabline ~= nil then
          vim.opt.showtabline = prev_showtabline
          prev_showtabline = nil
        end
      end,
    })

    -- VimTeX TOC customization
    local M = {}

    function M.vimtex_toc()
      local vimtex_snacks = require("vimtex.snacks")
      local toc_source = vimtex_snacks.source

      local original_finder = vimtex_snacks._toc_original_finder or toc_source.finder

      vimtex_snacks._toc_original_finder = original_finder

      toc_source.finder = function(opts)
        opts = opts or {}

        local items = original_finder(opts)

        local ok, entries = pcall(vim.fn["vimtex#parser#toc"])
        if not ok then
          return items
        end

        local function file_key(file)
          return vim.fs.normalize(vim.fn.fnamemodify(file, ":p"))
        end

        local function section_depth(number)
          if type(number) ~= "table" then
            return 0
          end

          local fields = {
            "part",
            "chapter",
            "section",
            "subsection",
            "subsubsection",
            "subsubsubsection",
            "paragraph",
            "subparagraph",
          }

          local first, last

          for i, field in ipairs(fields) do
            local value = tonumber(number[field]) or 0

            if value ~= 0 then
              first = first or i
              last = i
            end
          end

          return first and (last - first) or 0
        end

        local depths = {}
        local last_depth_by_file = {}
        local current_depth = 0

        for _, entry in ipairs(entries) do
          local file = file_key(entry.file)
          local key = file .. ":" .. tostring(entry.line or 1)

          if entry.type == "content" then
            current_depth = section_depth(entry.number)
            last_depth_by_file[file] = current_depth
            depths[key] = current_depth
          elseif entry.type == "label" then
            depths[key] = last_depth_by_file[file] or current_depth
          end
        end

        for i, item in ipairs(items) do
          local key = file_key(item.file) .. ":" .. tostring(item.pos[1])

          item.depth = depths[key] or 0
          item.original_order = i
        end

        table.sort(items, function(a, b)
          local a_todo = a.type == "todo"
          local b_todo = b.type == "todo"

          if a_todo ~= b_todo then
            return a_todo
          end

          return a.original_order < b.original_order
        end)

        for _, item in ipairs(items) do
          item.original_order = nil
        end

        return items
      end

      vimtex_snacks.toc({
        layers = "ctl",

        format = function(item, picker)
          local text = item.text or ""
          local hl = "SnacksPickerText"
          local indent = string.rep("    ", item.depth or 0)

          if item.type == "todo" then
            hl = "DiagnosticError"
          elseif item.type == "label" then
            hl = "DiagnosticWarn"
          elseif text:match("^%s*%d+%.%d+%.%d+") then
            hl = "DiagnosticOk"
          elseif text:match("^%s*%d+%.%d+") then
            hl = "DiagnosticHint"
          elseif text:match("^%s*%d+%s") then
            hl = "DiagnosticInfo"
          elseif
            text:match("Preamble")
            or text:match("Titlepage")
            or text:match("Bibliography")
            or text:match("Contents")
          then
            hl = "Special"
          end

          return {
            { indent, "SnacksPickerText" },
            { text, hl },
          }
        end,
      })
    end

    require("snacks").vimtex_toc = M.vimtex_toc
  end,

  config = function(_, opts)
    require("snacks").setup(opts)

    local ok, doc = pcall(require, "snacks.image.doc")
    if ok and type(doc.hover) == "function" then
      local orig_hover = doc.hover
      local allow_visual_once = false

      local function is_visual_or_select()
        local m = vim.fn.mode()
        return m == "v" or m == "V" or m == "\22" or m == "s" or m == "S" or m == "\19"
      end

      doc.hover = function(...)
        if is_visual_or_select() and not allow_visual_once then
          -- Keep any existing hover open and skip CursorMoved churn while selecting.
          return
        end
        allow_visual_once = false
        return orig_hover(...)
      end

      vim.keymap.set({ "n", "v" }, "<leader>ik", function()
        if is_visual_or_select() then
          allow_visual_once = true
        end
        if Snacks and Snacks.image and Snacks.image.hover then
          Snacks.image.hover()
        end
      end, { desc = "Snacks image hover" })
    end
  end,
}
