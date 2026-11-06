return {
  "snacks.nvim",

  opts = {
    explorer = {
      enabled = true,
      replace_netrw = false,
      trash = true,
    },

    picker = {
      enabled = true,

      sources = {
        explorer = {
          layout = {
            preset = "default",
            preview = true,
          },

          tree = true,
          watch = true,
          git_status = true,
          git_status_open = true,
          git_untracked = true,
          diagnostics = true,
          follow_file = true,
          focus = "input",
          auto_close = true,
        },
      },
    },
    indent = {
      enabled = true,
      blank = true,
    },

    scope = {
      enabled = true,
      treesitter = { enabled = false },
    },

    notifier = {
      enabled = false,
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

        typst = {
          tpl = [[
        #set page(width: auto, height: auto, margin: (x: 2pt, y: 2pt))
        #show math.equation.where(block: false): set text(top-edge: "bounds", bottom-edge: "bounds")
        #set text(size: 12pt, fill: rgb("${color}"))
        ${header}
        ${content}]],
        },

        latex = {
          font_size = "normalsize",
          packages = { "amsmath", "amssymb", "amsfonts", "amscd", "mathtools" },

          tpl = [[
        \documentclass[preview,border=0pt,varwidth,12pt]{standalone}
        \usepackage{${packages}}
        \begin{document}
        ${header}
        { \${font_size} \selectfont
          \color[HTML]{${color}}
        ${content}}
        \end{document}]],
        },
      },
    },
  },

  config = function(_, opts)
    require("snacks").setup(opts)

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
}
