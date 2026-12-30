-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- NAVIGTION AND SNIPPETS

local ls = require("luasnip")
local blink = require("blink.cmp")

-- ====================================================================
-- 1. THE TRULY DUMB GLOBAL STRUCTURAL SEEKER (Cache-Synced)
-- ====================================================================

local function jump_to_delimiter(direction)
  local bufnr = vim.api.nvim_get_current_buf()

  -- Force an internal layout flush so Neovim knows exactly where
  -- the cursor sits immediately after snippet expansion.
  vim.cmd("redraw")

  local cursor = vim.api.nvim_win_get_cursor(0)
  local start_line = cursor[1]
  local start_col = cursor[2] -- 0-indexed column

  local current_line_text = vim.api.nvim_get_current_line()
  local total_lines = vim.api.nvim_buf_line_count(bufnr)
  local target_pos = nil
  local delimiters = "{}[%]$%(%)"

  if direction == 1 then
    -- FORWARD SEARCH
    local char_right = current_line_text:sub(start_col + 1, start_col + 1)

    if char_right:match("[" .. delimiters .. "]") then
      target_pos = { start_line, start_col + 1 }
    else
      for l = start_line, total_lines do
        local line_text = vim.api.nvim_buf_get_lines(bufnr, l - 1, l, false)[1] or ""
        local search_start = (l == start_line) and (start_col + 1) or 1

        for i = search_start, #line_text do
          if line_text:sub(i, i):match("[" .. delimiters .. "]") then
            target_pos = { l, i - 1 }
            break
          end
        end
        if target_pos then
          break
        end
      end
    end
  else
    -- BACKWARD SEARCH
    local char_left = current_line_text:sub(start_col, start_col)

    if char_left:match("[" .. delimiters .. "]") then
      target_pos = { start_line, start_col - 1 }
    else
      for l = start_line, 1, -1 do
        local line_text = vim.api.nvim_buf_get_lines(bufnr, l - 1, l, false)[1] or ""
        local search_start = (l == start_line) and start_col or #line_text

        for i = search_start, 1, -1 do
          if line_text:sub(i, i):match("[" .. delimiters .. "]") then
            target_pos = { l, i - 1 }
            break
          end
        end
        if target_pos then
          break
        end
      end
    end
  end

  if target_pos then
    vim.api.nvim_win_set_cursor(0, target_pos)
  else
    local key = (direction == 1) and "<Tab>" or "<S-Tab>"
    local feed = vim.api.nvim_replace_termcodes(key, true, false, true)
    vim.api.nvim_feedkeys(feed, "n", false)
  end
end

-- ====================================================================
-- 2. ALL UNTANGLED KEYMAPS (Your Ground Truth)
-- ====================================================================

-- TAB / S-TAB: Purely structural navigation
vim.keymap.set({ "i", "s" }, "<Tab>", function()
  jump_to_delimiter(1)
end, { silent = true, noremap = true })

vim.keymap.set({ "i", "s" }, "<S-Tab>", function()
  jump_to_delimiter(-1)
end, { silent = true, noremap = true })

-- ALT+TAB: Snippet Expansion & Forward Placeholder Jumps
vim.keymap.set({ "i", "s" }, "<M-Tab>", function()
  ls.jump(1)
end, { silent = true, noremap = true })

-- ALT+Q: Snippet Backward Placeholder Jumps
vim.keymap.set({ "i", "s" }, "<M-q>", function()
  ls.jump(-1)
end, { silent = true, noremap = true })

-- ENTER (<CR>): Dedicated to Blink Selections & Menu Accepts
vim.keymap.set("i", "<CR>", function()
  if blink.is_visible() then
    blink.accept()
  else
    local feed = vim.api.nvim_replace_termcodes("<CR>", true, false, true)
    vim.api.nvim_feedkeys(feed, "n", false)
  end
end, { silent = true, noremap = true })

-- ====================================================================
-- 3. UTILITY BINDINGS
-- ====================================================================

-- LuaSnip choice selection
vim.keymap.set({ "i", "s" }, "<C-E>", function()
  if ls.choice_active() then
    ls.change_choice(1)
  end
end)

-- Blink: next completion
vim.keymap.set({ "i", "c" }, "<C-J>", function()
  if blink.is_visible() then
    blink.select_next()
  end
end)

-- Blink: previous completion
vim.keymap.set({ "i", "c" }, "<C-K>", function()
  if blink.is_visible() then
    blink.select_prev()
  end
end)

-- Blink: manually trigger completion
vim.keymap.set({ "i", "c" }, "<C-Space>", function()
  blink.show()
end)

-- =========================
-- Quick Spell-Check Corrections
-- =========================

-- local spell_state = {
--   typo_pos = nil, -- { row, col } (0-indexed)
--   orig_len = 0, -- Length of the current word segment being swapped
--   suggestions = nil, -- Table of matching spelling replacements
--   current_idx = 1, -- Track where we are in the list
-- }
--
-- local function navigate_spell_suggestions(step)
--   -- 1. Save where we're actively typing (1-indexed for row/col)
--   local insert_pos = vim.api.nvim_win_get_cursor(0)
--
--   -- 2. First invocation: locate previous spelling error
--   if spell_state.typo_pos == nil then
--     -- Explicitly jump back to normal mode briefly to run the movement command
--     vim.cmd("normal! [s")
--
--     local row = vim.fn.line(".") - 1
--     local col = vim.fn.col(".") - 1
--     local bad_word = vim.fn.expand("<cword>")
--
--     spell_state.typo_pos = { row, col }
--     spell_state.orig_len = #bad_word
--     spell_state.suggestions = vim.fn.spellsuggest(bad_word, 15) -- Fetch up to 15 items for better scrolling
--     spell_state.current_idx = 1
--   else
--     -- Update the index based on directional step (1 for next, -1 for previous)
--     local num_suggestions = #spell_state.suggestions
--     if num_suggestions == 0 then
--       print("No suggestions available")
--       return
--     end
--
--     -- Calculate next index with clean 1-based wrapping logic
--     local next_idx = spell_state.current_idx + step
--     if next_idx > num_suggestions then
--       next_idx = 1
--     elseif next_idx < 1 then
--       next_idx = num_suggestions
--     end
--     spell_state.current_idx = next_idx
--   end
--
--   local replacement = spell_state.suggestions[spell_state.current_idx]
--   if not replacement then
--     print("No suggestion found")
--     return
--   end
--
--   -- Notify user of current item and list total
--   print(string.format("Spell: [%d/%d] → %s", spell_state.current_idx, #spell_state.suggestions, replacement))
--
--   -- 3. Replace the text cleanly via API using our tracked coordinates
--   local start_row, start_col = spell_state.typo_pos[1], spell_state.typo_pos[2]
--   local old_line = vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or ""
--   local old_total_len = #old_line
--
--   vim.api.nvim_buf_set_text(0, start_row, start_col, start_row, start_col + spell_state.orig_len, { replacement })
--
--   -- Update our tracking length to match the current replacement length
--   spell_state.orig_len = #replacement
--
--   -- 4. Calculate cursor shift for where you were typing
--   local new_line = vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or ""
--   local delta = #new_line - old_total_len
--
--   local ins_row, ins_col = insert_pos[1], insert_pos[2]
--   if ins_row == start_row + 1 and ins_col >= start_col then
--     ins_col = math.max(0, ins_col + delta)
--   end
--
--   vim.api.nvim_win_set_cursor(0, { ins_row, ins_col })
-- end
--
-- local function reset_spell_state()
--   spell_state.typo_pos = nil
--   spell_state.orig_len = 0
--   spell_state.suggestions = nil
--   spell_state.current_idx = 1
-- end
--
-- -- Keymaps
-- -- <C-l> initiates/resets and applies suggestion #1
-- vim.keymap.set("i", "<C-l>", function()
--   reset_spell_state()
--   navigate_spell_suggestions(0)
-- end, { desc = "Previous typo → suggest first option" })
--
-- -- <C-g> cycles forward (next suggestion)
-- vim.keymap.set("i", "<C-g>", function()
--   navigate_spell_suggestions(1)
-- end, { desc = "Next spelling suggestion" })
--
-- -- <C-h> cycles backward (previous suggestion)
-- vim.keymap.set("i", "<C-h>", function()
--   navigate_spell_suggestions(-1)
-- end, { desc = "Previous spelling suggestion" })

local spell_state = {
  typo_pos = nil,
  orig_len = 0,
  suggestions = nil,
  current_idx = 1,
}

local function reset_spell_state()
  spell_state.typo_pos = nil
  spell_state.orig_len = 0
  spell_state.suggestions = nil
  spell_state.current_idx = 1
end

local function navigate_spell_suggestions()
  -- Save current insert cursor position
  local insert_pos = vim.api.nvim_win_get_cursor(0)

  -- Locate previous spelling error
  vim.cmd("normal! [s")

  local row = vim.fn.line(".") - 1
  local col = vim.fn.col(".") - 1

  -- Get current line
  local line = vim.api.nvim_get_current_line()

  -- Get the actual misspelled word from the cursor onwards
  local remaining = line:sub(col + 1)
  local result = vim.fn.spellbadword(remaining)
  local bad_word = result[1]

  if bad_word == "" then
    print("No spelling error found")
    return
  end

  -- Find the exact byte position of the misspelled word
  local word_start = line:find(bad_word, col + 1, true)

  if not word_start then
    print("Could not locate misspelled word")
    return
  end

  local start_col = word_start - 1
  local orig_len = #bad_word

  -- Get spelling suggestions
  local suggestions = vim.fn.spellsuggest(bad_word, 15)

  if #suggestions == 0 then
    print("No suggestions available")
    return
  end

  local replacement = suggestions[1]

  -- Notify user
  -- print(string.format(
  --     "Spell: %s",
  --     #suggestions,
  --     replacement
  -- ))

  -- Calculate original line length
  local old_line = line
  local old_total_len = #old_line

  -- Replace ONLY the actual misspelled word
  vim.api.nvim_buf_set_text(0, row, start_col, row, start_col + orig_len, { replacement })

  -- Calculate cursor displacement
  local new_line = vim.api.nvim_get_current_line()
  local delta = #new_line - old_total_len

  local ins_row, ins_col = unpack(insert_pos)

  -- Restore original insert cursor position
  if ins_row == row + 1 and ins_col >= start_col then
    ins_col = math.max(0, ins_col + delta)
  end

  -- Ensure cursor remains within the line
  ins_col = math.min(ins_col, #new_line)

  vim.api.nvim_win_set_cursor(0, { ins_row, ins_col })
end

-- Ctrl-L: Apply first spelling suggestion
vim.keymap.set("i", "<C-l>", function()
  navigate_spell_suggestions()
end, {
  desc = "Previous typo → apply first spelling suggestion",
})

--- SPELL ---

local prose_group = vim.api.nvim_create_augroup("ProseSpellKeymaps", { clear = true })

_G.ProseSpell = _G.ProseSpell or {}

local function spell_target(buf, direction)
  local view = vim.fn.winsaveview()
  local prev_wrapscan = vim.o.wrapscan
  vim.o.wrapscan = false

  local cmd = direction == "prev" and "normal! [s" or "normal! ]s"
  local ok = pcall(function()
    vim.cmd("silent! " .. cmd)
  end)

  local pos = vim.api.nvim_win_get_cursor(0)
  vim.o.wrapscan = prev_wrapscan
  vim.fn.winrestview(view)

  if not ok or (pos[1] == view.lnum and pos[2] == view.col) then
    return nil
  end
  return { pos[1] - 1, pos[2] } -- 0-indexed (line, col)
end

local function diag_target(buf, direction)
  local cur = vim.api.nvim_win_get_cursor(0)
  local cur_line, cur_col = cur[1] - 1, cur[2]
  local diags = vim.diagnostic.get(buf, {
    severity = {
      vim.diagnostic.severity.ERROR,
      vim.diagnostic.severity.WARN,
      vim.diagnostic.severity.INFO,
      vim.diagnostic.severity.HINT,
    },
  })

  local best = nil
  for _, d in ipairs(diags) do
    local dl, dc = d.lnum, d.col
    if direction == "next" then
      if dl > cur_line or (dl == cur_line and dc > cur_col) then
        if not best or dl < best[1] or (dl == best[1] and dc < best[2]) then
          best = { dl, dc }
        end
      end
    else
      if dl < cur_line or (dl == cur_line and dc < cur_col) then
        if not best or dl > best[1] or (dl == best[1] and dc > best[2]) then
          best = { dl, dc }
        end
      end
    end
  end
  return best
end

local function compare_pos(a, b)
  if a[1] ~= b[1] then
    return a[1] < b[1]
  end
  return a[2] < b[2]
end

function _G.ProseSpell.jump_and_actions(direction)
  local buf = vim.api.nvim_get_current_buf()
  local sp = spell_target(buf, direction)
  local dg = diag_target(buf, direction)

  local chosen = nil
  if sp and dg then
    if direction == "next" then
      chosen = compare_pos(sp, dg) and sp or dg
    else
      chosen = compare_pos(dg, sp) and dg or sp
    end
  else
    chosen = sp or dg
  end

  if not chosen then
    return
  end

  vim.api.nvim_win_set_cursor(0, { chosen[1] + 1, chosen[2] })
  vim.lsp.buf.code_action()
end

vim.api.nvim_create_autocmd("FileType", {
  group = prose_group,
  pattern = { "tex", "bib", "markdown", "text", "gitcommit" },
  callback = function(ev)
    local buf = ev.buf
    vim.opt_local.spell = true
    vim.opt_local.spelllang = { "it", "en" }

    vim.keymap.set("n", "<C-g>", function()
      _G.ProseSpell.jump_and_actions("prev")
    end, { buffer = buf, desc = "Prev spell/hint + code actions" })

    vim.keymap.set("n", "<C-h>", function()
      _G.ProseSpell.jump_and_actions("next")
    end, { buffer = buf, desc = "Next spell/hint + code actions" })

    vim.keymap.set("n", "<leader>z+", function()
      vim.lsp.buf.code_action({
        filter = function(action)
          local title = (action.title or ""):lower()
          return title:find("dictionary", 1, true) ~= nil or title:find("add", 1, true) == 1
        end,
        apply = false,
      })
    end, { buffer = buf, desc = "Add word to LTeX dictionary" })

    vim.keymap.set("n", "<leader>z-", function()
      local ltex_dict = vim.fn.stdpath("config") .. "/ltex/dictionary.it.txt"
      local spell_dict = vim.fn.stdpath("config") .. "/spell/it.utf-8.add"
      local target = vim.fn.filereadable(ltex_dict) == 1 and ltex_dict or spell_dict
      vim.fn.mkdir(vim.fn.fnamemodify(target, ":h"), "p")
      vim.cmd("botright split " .. vim.fn.fnameescape(target))
    end, { buffer = buf, desc = "Split edit dictionary" })
  end,
})

--- FORMATTING ---

-- Per-buffer state helpers for <F1> (autoformat on <C-s>) and <F2> (compile on <C-s>)
local function get_save_format(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if vim.b[bufnr].save_format == nil then
    vim.b[bufnr].save_format = false
  end
  return vim.b[bufnr].save_format
end

local function get_save_compile(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if vim.b[bufnr].save_compile == nil then
    vim.b[bufnr].save_compile = false
  end
  return vim.b[bufnr].save_compile
end

local function refresh_lualine_safe()
  local ok, lualine = pcall(require, "lualine")
  if ok then
    lualine.refresh({ force = true })
  end
end

local function toggle_save_format()
  local bufnr = vim.api.nvim_get_current_buf()
  local next_state = not get_save_format(bufnr)
  vim.b[bufnr].save_format = next_state
  refresh_lualine_safe()
  vim.cmd("redrawstatus!")
end

local function toggle_save_compile()
  local bufnr = vim.api.nvim_get_current_buf()
  local next_state = not get_save_compile(bufnr)
  vim.b[bufnr].save_compile = next_state
  refresh_lualine_safe()
end

-- Helper used by Lualine to show <F2> compile state
_G.TexCompileIndicator = function()
  local ft = vim.bo.filetype
  local is_tex = ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
  if is_tex and get_save_compile(0) then
    return "TEX:CMP"
  end
  return ""
end

-- <F1>: Toggle autoformat when pressing <C-s>
vim.keymap.set({ "n", "i" }, "<F1>", toggle_save_format, {
  desc = "Toggle autoformat on Ctrl-S",
})

-- <F2>: Toggle LaTeX compile on <C-s> in LaTeX buffers
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "plaintex", "latex", "sty" },
  callback = function(args)
    vim.b[args.buf].save_compile = false

    vim.keymap.set({ "n", "i" }, "<F2>", toggle_save_compile, {
      buffer = args.buf,
      desc = "Toggle LaTeX compile on Ctrl-S",
    })
  end,
})

-- <C-s>: Save (= :w), optionally format (<F1>) and/or compile (<F2>)
vim.keymap.set({ "i", "x", "n", "s" }, "<C-s>", function()
  local bufnr = vim.api.nvim_get_current_buf()
  local do_format = get_save_format(bufnr)
  local ft = vim.bo[bufnr].filetype
  local is_tex = ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
  local do_compile = is_tex and get_save_compile(bufnr)

  local label = " Writing"
  if do_format and do_compile then
    label = " Formatting and writing"
  elseif do_format then
    label = " Formatting and writing"
  elseif do_compile then
    label = " Compiling and writing"
  end

  local ok_lualine, lualine = pcall(require, "lualine")
  if ok_lualine then
    lualine.hide({
      place = { "statusline" },
      unhide = false,
    })
  end

  vim.o.statusline = label
  vim.cmd("redrawstatus!")

  vim.schedule(function()
    if do_format then
      LazyVim.format({ force = true })
    end

    vim.cmd("silent write")

    if do_compile then
      vim.cmd("VimtexCompileSS")
    end

    vim.defer_fn(function()
      if ok_lualine then
        lualine.hide({
          place = { "statusline" },
          unhide = true,
        })
        lualine.refresh({
          force = true,
        })
      end
      vim.cmd("redrawstatus!")
    end, 10)
  end)
end, {
  desc = "Save (with optional F1 format and F2 compile)",
})

--- Override LazyVim's formatting to behave coherently with the writing custom command

vim.keymap.set({ "x", "n", "s" }, "<leader>cf", function()
  local lualine = require("lualine")

  lualine.hide({
    place = { "statusline" },
    unhide = false,
  })

  vim.o.statusline = " Formatting"
  vim.cmd("redrawstatus!")

  vim.schedule(function()
    LazyVim.format({ force = true })

    vim.defer_fn(function()
      lualine.hide({
        place = { "statusline" },
        unhide = true,
      })

      lualine.refresh({
        force = true,
      })

      vim.cmd("redrawstatus!")
    end, 10)
  end)
end, {
  desc = "Format",
})

--- PAPIS

--- PAPIS ADD

vim.keymap.set("n", "<leader>pa", function()
  vim.ui.input({ prompt = "Title: " }, function(title)
    if not title or title == "" then
      return
    end

    local output = vim.fn.system({
      "papis",
      "-l",
      "Bibliography",
      "add",
      "--set",
      "title",
      title,
      "--git",
    })

    if vim.v.shell_error ~= 0 then
      vim.notify("Papis failed:\n" .. output, vim.log.levels.ERROR)
      return
    end

    -- Papis reports the newly created document directory here:
    -- Document folder is '/path/to/document'
    local folder = output:match("Document folder is '([^']+)'")

    if not folder then
      vim.notify(
        "Papis created the entry, but its document folder could not be found.\n" .. output,
        vim.log.levels.ERROR
      )
      return
    end

    local info_file = folder .. "/info.yaml"

    if vim.fn.filereadable(info_file) == 0 then
      vim.notify("Papis created the entry, but info.yaml was not found:\n" .. info_file, vim.log.levels.ERROR)
      return
    end

    -- Open info.yaml in the current Neovim instance.
    vim.cmd("edit " .. vim.fn.fnameescape(info_file))

    vim.notify("Papis entry created.", vim.log.levels.INFO)
  end)
end, { desc = "Papis: add entry" })

-- vim.keymap.set("n", "<leader>pa", function()
--   local title = vim.fn.input("Title: ")
--
--   if title == "" then
--     return
--   end
--
--   local output = vim.fn.system({
--     "papis",
--     "-l",
--     "Bibliography",
--     "add",
--     "--set",
--     "title",
--     title,
--     "--git",
--   })
--
--   if vim.v.shell_error ~= 0 then
--     vim.notify("Papis failed:\n" .. output, vim.log.levels.ERROR)
--     return
--   end
--
--   -- Papis reports the newly created document directory here:
--   -- Document folder is '/path/to/document'
--   local folder = output:match("Document folder is '([^']+)'")
--
--   if not folder then
--     vim.notify("Papis created the entry, but its document folder could not be found.\n" .. output, vim.log.levels.ERROR)
--     return
--   end
--
--   local info_file = folder .. "/info.yaml"
--
--   if vim.fn.filereadable(info_file) == 0 then
--     vim.notify("Papis created the entry, but info.yaml was not found:\n" .. info_file, vim.log.levels.ERROR)
--     return
--   end
--
--   -- Open info.yaml in the current Neovim instance.
--   vim.cmd("edit " .. vim.fn.fnameescape(info_file))
--
--   vim.notify("Papis entry created.", vim.log.levels.INFO)
-- end, { desc = "Papis: add entry" })

--- PAPIS REF
vim.keymap.set("n", "<leader>pr", function()
  local bufnr = vim.api.nvim_get_current_buf()
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)

  local author
  local year
  local ref_line

  for n, line in ipairs(lines) do
    local a = line:match("^author:%s*(.+)$")
    local y = line:match("^year:%s*(.+)$")

    if a then
      author = a
    end

    if y then
      year = y
    end

    if line:match("^ref:%s*") then
      ref_line = n
    end
  end

  if not author or author == "" then
    vim.notify("No author field found.", vim.log.levels.ERROR)
    return
  end

  if not year or year == "" then
    vim.notify("No year field found.", vim.log.levels.ERROR)
    return
  end

  -- First surname: everything before the first comma.
  local surname = author:match("^%s*([^,]+)")

  if not surname then
    vim.notify("Could not determine surname from author field.", vim.log.levels.ERROR)
    return
  end

  -- Remove spaces and punctuation from the surname.
  surname = surname:gsub("[%s%p]", "")

  local base = surname .. year
  local candidate = base
  local suffix = 0

  -- Look through every Papis info.yaml for existing refs.
  local files = vim.fn.glob(vim.fn.expand("~/Documents/Bibliography") .. "/**/info.yaml", false, true)

  local used = {}

  for _, file in ipairs(files) do
    if file ~= vim.api.nvim_buf_get_name(bufnr) then
      for line in io.lines(file) do
        local ref = line:match("^ref:%s*(.+)$")

        if ref then
          ref = vim.trim(ref)
          used[ref] = true
        end
      end
    end
  end

  while used[candidate] do
    suffix = suffix + 1
    candidate = base .. string.char(string.byte("a") + suffix - 1)
  end

  local new_ref = "ref: " .. candidate

  if ref_line then
    lines[ref_line] = new_ref
  else
    -- Put ref immediately after year.
    local year_line

    for n, line in ipairs(lines) do
      if line:match("^year:%s*") then
        year_line = n
        break
      end
    end

    if year_line then
      table.insert(lines, year_line + 1, new_ref)
    else
      table.insert(lines, new_ref)
    end
  end

  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.cmd("write")

  vim.notify("Papis ref: " .. candidate, vim.log.levels.INFO)
end, { desc = "Papis: generate ref" })

--- PAPIS EXPORT
vim.keymap.set("n", "<leader>pE", function()
  local current_dir = vim.fn.expand("%:p:h")
  local project_dir = current_dir

  while project_dir ~= "/" do
    if vim.fn.filereadable(project_dir .. "/main.tex") == 1 then
      break
    end
    local parent = vim.fn.fnamemodify(project_dir, ":h")
    if parent == project_dir then
      project_dir = nil
      break
    end
    project_dir = parent
  end

  if not project_dir then
    vim.notify("Could not find project root: no main.tex found", vim.log.levels.ERROR)
    return
  end

  local project_tag = vim.fn.input("Papis tag: ")
  if project_tag == "" then
    return
  end

  local bib_file = project_dir .. "/bibliography.bib"
  local py_script = [[
import os, sys, yaml

tag, out_path = sys.argv[1], sys.argv[2]
info_paths = [line.strip() for line in sys.stdin if line.strip()]

entries = []
for path in info_paths:
    if not os.path.isfile(path):
        continue
    with open(path, "r", encoding="utf-8") as f:
        doc = yaml.safe_load(f) or {}
    tags = doc.get("tags") or []
    if isinstance(tags, str):
        tags = [t.strip() for t in tags.split(",")]
    if tag not in [str(t) for t in tags]:
        continue
    ref = doc.get("ref") or doc.get("papis_id") or "entry"
    etype = doc.get("type") or "misc"
    fields = []
    for k, v in doc.items():
        if k in ("ref", "type", "tags", "files", "notes", "papis_id", "_papis_local_folder") or v is None:
            continue
        if isinstance(v, (list, dict)):
            continue
        fields.append(f"  {k} = {{{v}}}")
    entries.append(f"@{etype}{{{ref},\n" + ",\n".join(fields) + "\n}}")

with open(out_path, "w", encoding="utf-8") as f:
    f.write("\n\n".join(entries) + ("\n" if entries else ""))
print(len(entries))
]]

  -- 1) Get all info file paths in one Papis call, 2) filter & write in one Python call.
  local cmd = string.format(
    "papis -l Bibliography list -i --all | python3 -c %s %s %s",
    vim.fn.shellescape(py_script),
    vim.fn.shellescape(project_tag),
    vim.fn.shellescape(bib_file)
  )

  vim.fn.jobstart({ "sh", "-c", cmd }, {
    stdout_buffered = true,
    stderr_buffered = true,
    on_stdout = function(_, data)
      if not data then
        return
      end
      local count = vim.trim(table.concat(data, ""))
      if count ~= "" then
        vim.schedule(function()
          vim.notify("Exported " .. count .. " entries → " .. bib_file, vim.log.levels.INFO)
        end)
      end
    end,
    on_stderr = function(_, data)
      if data then
        for _, line in ipairs(data) do
          if line ~= "" then
            vim.schedule(function()
              vim.notify("Papis: " .. line, vim.log.levels.WARN)
            end)
          end
        end
      end
    end,
  })
end, { desc = "Papis: export project bibliography" })
-- vim.keymap.set("n", "<leader>pE", function()
--   local current_dir = vim.fn.expand("%:p:h")
--   local project_dir = current_dir
--
--   -- Walk upward looking for main.tex.
--   while project_dir ~= "/" do
--     if vim.fn.filereadable(project_dir .. "/main.tex") == 1 then
--       break
--     end
--
--     local parent = vim.fn.fnamemodify(project_dir, ":h")
--
--     if parent == project_dir then
--       project_dir = nil
--       break
--     end
--
--     project_dir = parent
--   end
--
--   if not project_dir then
--     vim.notify("Could not find project root: no main.tex found", vim.log.levels.ERROR)
--     return
--   end
--
--   local project_tag = vim.fn.input("Papis tag: ")
--
--   if project_tag == "" then
--     return
--   end
--
--   local bib_file = project_dir .. "/bibliography.bib"
--
--   -- Remove the old generated bibliography.
--   if vim.fn.filereadable(bib_file) == 1 then
--     vim.fn.delete(bib_file)
--   end
--
--   vim.notify("Refreshing Papis cache…")
--
--   vim.fn.jobstart({
--     "papis",
--     "-l",
--     "Bibliography",
--     "cache",
--     "reset",
--   }, {
--     stdout_buffered = true,
--     stderr_buffered = true,
--
--     on_stderr = function(_, data)
--       if data then
--         for _, line in ipairs(data) do
--           if line ~= "" then
--             vim.schedule(function()
--               vim.notify("Papis: " .. line, vim.log.levels.WARN)
--             end)
--           end
--         end
--       end
--     end,
--
--     on_exit = function(_, cache_exit_code)
--       if cache_exit_code ~= 0 then
--         vim.schedule(function()
--           vim.notify("Papis cache refresh failed (exit code " .. cache_exit_code .. ")", vim.log.levels.ERROR)
--         end)
--         return
--       end
--
--       vim.schedule(function()
--         vim.notify("Finding entries tagged " .. project_tag .. "…")
--       end)
--
--       -- Get every document's Papis ID and tags.
--       vim.fn.jobstart({
--         "papis",
--         "-l",
--         "Bibliography",
--         "list",
--         "--all",
--         "--format",
--         "{doc[papis_id]}|{doc[tags]}",
--       }, {
--         stdout_buffered = true,
--         stderr_buffered = true,
--
--         on_stdout = function(_, data)
--           if not data then
--             return
--           end
--
--           local matching_ids = {}
--
--           for _, line in ipairs(data) do
--             if line ~= "" then
--               local id, tags = line:match("^([^|]+)|(.+)$")
--
--               if id and tags then
--                 id = vim.trim(id)
--
--                 -- Papis prints tags like:
--                 -- ['350', 'other']
--                 for tag in tags:gmatch("[^%[%],%s]+") do
--                   tag = tag:gsub("'", ""):gsub('"', "")
--
--                   if tag == project_tag then
--                     table.insert(matching_ids, id)
--                     break
--                   end
--                 end
--               end
--             end
--           end
--
--           if #matching_ids == 0 then
--             vim.schedule(function()
--               vim.notify("No Papis entries found for tag: " .. project_tag, vim.log.levels.WARN)
--             end)
--             return
--           end
--
--           vim.schedule(function()
--             vim.notify("Exporting " .. #matching_ids .. " entries…")
--           end)
--
--           -- Export each document separately.
--           -- Papis export accepts only one QUERY argument.
--           local function export_next(index)
--             if index > #matching_ids then
--               vim.schedule(function()
--                 if vim.fn.filereadable(bib_file) == 1 then
--                   -- Pretty-print the generated BibTeX:
--                   -- put a blank line between entries.
--                   local content = table.concat(vim.fn.readfile(bib_file), "\n")
--
--                   content = content:gsub("}%s*@", "}\n\n@")
--
--                   vim.fn.writefile(vim.split(content, "\n"), bib_file)
--
--                   vim.notify("Bibliography exported → " .. bib_file, vim.log.levels.INFO)
--                 else
--                   vim.notify("Bibliography export failed: output file was not created", vim.log.levels.ERROR)
--                 end
--               end)
--
--               return
--             end
--
--             local cmd = {
--               "papis",
--               "-l",
--               "Bibliography",
--               "export",
--               "--format",
--               "bibtex",
--               "--out",
--               bib_file,
--             }
--
--             -- Append every entry after the first one.
--             if index > 1 then
--               table.insert(cmd, "--append")
--             end
--
--             table.insert(cmd, "papis_id:" .. matching_ids[index])
--
--             vim.fn.jobstart(cmd, {
--               stdout_buffered = true,
--               stderr_buffered = true,
--
--               on_stderr = function(_, export_data)
--                 if export_data then
--                   for _, line in ipairs(export_data) do
--                     if line ~= "" then
--                       vim.schedule(function()
--                         vim.notify("Papis: " .. line, vim.log.levels.WARN)
--                       end)
--                     end
--                   end
--                 end
--               end,
--
--               on_exit = function(_, export_exit_code)
--                 if export_exit_code ~= 0 then
--                   vim.schedule(function()
--                     vim.notify(
--                       "Bibliography export failed for "
--                         .. matching_ids[index]
--                         .. " (exit code "
--                         .. export_exit_code
--                         .. ")",
--                       vim.log.levels.ERROR
--                     )
--                   end)
--                   return
--                 end
--
--                 export_next(index + 1)
--               end,
--             })
--           end
--
--           export_next(1)
--         end,
--
--         on_stderr = function(_, data)
--           if data then
--             for _, line in ipairs(data) do
--               if line ~= "" then
--                 vim.schedule(function()
--                   vim.notify("Papis: " .. line, vim.log.levels.WARN)
--                 end)
--               end
--             end
--           end
--         end,
--       })
--     end,
--   })
-- end, { desc = "Papis: export project bibliography" })

--- Snacks VimTeX

local vimtex_snacks = require("vimtex.snacks")
local toc_source = vimtex_snacks.source

-- Preserve the original VimTeX finder
local original_finder = vimtex_snacks._toc_original_finder or toc_source.finder

vimtex_snacks._toc_original_finder = original_finder

-- Extend the original finder
toc_source.finder = function(opts)
  opts = opts or {}

  -- Let VimTeX handle its native filtering and numbering
  local items = original_finder(opts)

  local ok, entries = pcall(vim.fn["vimtex#parser#toc"])
  if not ok then
    return items
  end

  local function file_key(file)
    return vim.fs.normalize(vim.fn.fnamemodify(file, ":p"))
  end

  -- Calculate actual TOC depth from VimTeX's number metadata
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

  -- Associate every entry with its section hierarchy
  for _, entry in ipairs(entries) do
    local file = file_key(entry.file)
    local key = file .. ":" .. tostring(entry.line or 1)

    if entry.type == "content" then
      current_depth = section_depth(entry.number)
      last_depth_by_file[file] = current_depth
      depths[key] = current_depth
    elseif entry.type == "label" then
      -- Inherit the preceding section in the same file.
      -- Fall back to the current parent section if necessary.
      depths[key] = last_depth_by_file[file] or current_depth
    end
  end

  -- Attach indentation metadata to Snacks items
  for i, item in ipairs(items) do
    local key = file_key(item.file) .. ":" .. tostring(item.pos[1])

    item.depth = depths[key] or 0
    item.original_order = i
  end

  -- TODOs first, preserving their original relative order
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

--- Snacks VimTeX and commands
vim.keymap.set("n", "<leader>fs", function()
  require("snacks").vimtex_toc()
end, { desc = "VimTeX TOC" })

vim.keymap.set("n", "<leader>fo", function()
  Snacks.picker.commands()
end, { desc = "Find Commands" })

vim.keymap.set("n", "<leader>fl", function()
  Snacks.picker.keymaps({
    layout = {
      preview = false,
    },
  })
end, { desc = "Find Keymaps" })
-- Delete without overwriting the unnamed/paste register
vim.keymap.set({ "n", "x" }, "d", '"_d', { desc = "Delete without yanking" })
vim.keymap.set("n", "dd", '"_dd', { desc = "Delete line without yanking" })
vim.keymap.set("n", "D", '"_D', { desc = "Delete to EOL without yanking" })

-- Create finer undo points on spaces and sentence punctuation (great for LaTeX/prose)
vim.api.nvim_create_autocmd("InsertCharPre", {
  callback = function()
    local char = vim.v.char
    if char == " " or char == "." or char == "," or char == ";" or char == "\n" then
      vim.cmd("let &undolevels = &undolevels")
    end
  end,
})

--- Snacks stuff
vim.keymap.set("n", "<leader>qD", function()
  require("persistence").stop()
  -- Optional: close open buffers before leaving, or rely on Snacks.dashboard()
  -- Snacks.bufdelete.all()
  Snacks.dashboard()
end, { desc = "Quit Session & Open Dashboard" })

--- Scrollbar
vim.keymap.set("n", "<leader>vj", function()
  require("scrollbar").jump()
end, { desc = "Scrollbar Jump (labels)" })

vim.keymap.set("n", "<leader>vp", function()
  require("scrollbar").peek()
end, { desc = "Scrollbar Peek mark" })

vim.keymap.set("n", "<leader>vg", function()
  require("scrollbar").glance()
end, { desc = "Scrollbar Glance marks" })

vim.keymap.set("n", "<leader>vt", function()
  require("scrollbar").toggle()
end, { desc = "Toggle Scrollbar" })

vim.keymap.set("n", "<leader>vr", function()
  require("scrollbar").refresh()
end, { desc = "Refresh Scrollbar" })

vim.keymap.set("n", "<leader>vm", "<cmd>MinimapToggle<cr>", { desc = "Toggle Scrollbar Minimap" })

-- LTeX Language Switcher

vim.keymap.set("n", "<leader>sl", function()
  _G.select_ltex_language(function(choice)
    if choice then
      vim.api.nvim_put({
        "% LTeX: language=" .. choice,
        "",
      }, "l", true, true)
    end
  end)
end, { desc = "Insert LTeX language comment" })
