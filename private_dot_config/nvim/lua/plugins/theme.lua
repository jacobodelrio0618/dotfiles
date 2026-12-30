return {
  "webhooked/kanso.nvim",
  lazy = false,
  priority = 1000,

  config = function()
    -- Reusable theme background variable
    vim.g.theme_bg = "#000000"
    vim.g.theme_surface = "#1C1E25"
    vim.g.inactive_surface = "#0b0d12"

    require("kanso").setup({
      theme = "ink",

      background = {
        dark = "ink",
        light = "pearl",
      },

      overrides = function(colors)
        return {
          -- Main editor background
          Normal = { bg = vim.g.theme_bg },
          NormalNC = { bg = vim.g.theme_bg },

          -- Other editor backgrounds
          SignColumn = { bg = vim.g.theme_bg },
          FoldColumn = { bg = vim.g.theme_bg },
          EndOfBuffer = { bg = vim.g.theme_bg },
          LineNr = { bg = vim.g.theme_bg },
          CursorLineNr = { bg = vim.g.theme_bg },
          NormalFloat = { bg = vim.g.theme_bg },
          FloatBorder = { bg = vim.g.theme_bg },
          WinSeparator = { bg = vim.g.theme_bg },

          -- Snacks Picker backgrounds
          SnacksPicker = { bg = vim.g.theme_bg },
          StatusLine = { bg = vim.g.inactive_surface },
          StatusLineNC = { bg = vim.g.inactive_surface },
          SnacksInputIcon = { bg = vim.g.theme_bg },
          SnacksInputNormal = { bg = vim.g.theme_bg },

          -- Papis
          PapisResultsNotes = { bg = vim.g.theme_bg },
        }
      end,
    })

    vim.cmd("colorscheme kanso")

    -- Highlight API shortcuts
    local get = vim.api.nvim_get_hl
    local set = vim.api.nvim_set_hl

    -- Kanso UI colours
    local menu_bg = "#0b0d12"
    local ivory = "#c5c9c7"
    local dim_ivory = "#a4a7a4"
    local copper = "#c4746e"

    -- Get active tab background
    local function get_active_tab_bg()
      local buf_sel_hl = get(0, {
        name = "BufferLineBufferSelected",
        link = false,
      })

      if buf_sel_hl and buf_sel_hl.bg then
        return buf_sel_hl.bg
      end

      local tabline_sel_hl = get(0, {
        name = "TabLineSel",
        link = false,
      })

      if tabline_sel_hl and tabline_sel_hl.bg then
        return tabline_sel_hl.bg
      end

      local ctx_hl = get(0, {
        name = "TreesitterContext",
        link = false,
      })

      if ctx_hl and ctx_hl.bg then
        return ctx_hl.bg
      end

      return menu_bg
    end

    -- Apply WinBar highlights
    local function apply_winbar_hl(active_tab_bg)
      local winbar_hl = get(0, {
        name = "WinBar",
        link = false,
      })

      local winbar_nc_hl = get(0, {
        name = "WinBarNC",
        link = false,
      })

      set(0, "WinBar", {
        fg = winbar_hl.fg or ivory,
        bg = active_tab_bg,
      })

      set(0, "WinBarNC", {
        fg = winbar_nc_hl.fg or dim_ivory,
        bg = active_tab_bg,
      })
    end

    -- Apply Bufferline highlights
    local function apply_bufferline_hl()
      local tabline_hl = get(0, {
        name = "TabLine",
        link = false,
      })

      local tabline_fill_hl = get(0, {
        name = "TabLineFill",
        link = false,
      })

      local tabline_sel_hl = get(0, {
        name = "TabLineSel",
        link = false,
      })

      set(0, "TabLine", {
        fg = tabline_hl.fg,
        bg = menu_bg,
      })

      set(0, "TabLineFill", {
        fg = tabline_fill_hl.fg,
        bg = menu_bg,
      })

      local groups = vim.fn.getcompletion("BufferLine", "highlight")

      local active_tab_bg = get_active_tab_bg()

      for _, group in ipairs(groups) do
        local hl = get(0, {
          name = group,
          link = false,
        })

        local is_selected = group:find("Selected") ~= nil
        local is_separator = group:find("Separator") ~= nil

        local target_bg = is_selected and active_tab_bg or menu_bg

        if is_separator then
          set(0, group, {
            fg = target_bg,
            bg = target_bg,
          })
        else
          set(0, group, {
            fg = hl.fg or (is_selected and copper or dim_ivory),
            bg = target_bg,
            bold = is_selected and group:find("Buffer") ~= nil,
          })
        end
      end

      -- Restore selected tab styling
      active_tab_bg = get_active_tab_bg()

      set(0, "TabLineSel", {
        fg = tabline_sel_hl.fg,
        bg = active_tab_bg,
        bold = tabline_sel_hl.bold,
      })

      -- Synchronize WinBar
      apply_winbar_hl(active_tab_bg)
    end

    -- Schedule highlight application
    local function schedule_bufferline_hl()
      vim.schedule(apply_bufferline_hl)
    end

    schedule_bufferline_hl()

    -- Reapply highlights when necessary
    vim.api.nvim_create_autocmd({
      "ColorScheme",
      "VimEnter",
      "TabEnter",
      "BufEnter",
      "WinEnter",
    }, {
      group = vim.api.nvim_create_augroup("KansoBufferlineFix", { clear = true }),

      callback = schedule_bufferline_hl,
    })
  end,
}
