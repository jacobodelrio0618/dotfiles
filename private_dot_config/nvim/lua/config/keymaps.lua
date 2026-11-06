-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- =========================
-- Terminal Font
-- =========================

vim.keymap.set("n", "<F2>", function()
  is_font_big = not is_font_big
  local size = is_font_big and 12.5 or 9.5
  scale_alacritty(size)
  print("Font set to: " .. size)
end)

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

local spell_state = {
  typo_pos = nil, -- { row, col } (0-indexed)
  orig_len = 0, -- Length of the current word segment being swapped
  suggestions = nil, -- Table of matching spelling replacements
  current_idx = 1, -- Track where we are in the list
}

local function navigate_spell_suggestions(step)
  -- 1. Save where we're actively typing (1-indexed for row/col)
  local insert_pos = vim.api.nvim_win_get_cursor(0)

  -- 2. First invocation: locate previous spelling error
  if spell_state.typo_pos == nil then
    -- Explicitly jump back to normal mode briefly to run the movement command
    vim.cmd("normal! [s")

    local row = vim.fn.line(".") - 1
    local col = vim.fn.col(".") - 1
    local bad_word = vim.fn.expand("<cword>")

    spell_state.typo_pos = { row, col }
    spell_state.orig_len = #bad_word
    spell_state.suggestions = vim.fn.spellsuggest(bad_word, 15) -- Fetch up to 15 items for better scrolling
    spell_state.current_idx = 1
  else
    -- Update the index based on directional step (1 for next, -1 for previous)
    local num_suggestions = #spell_state.suggestions
    if num_suggestions == 0 then
      print("No suggestions available")
      return
    end

    -- Calculate next index with clean 1-based wrapping logic
    local next_idx = spell_state.current_idx + step
    if next_idx > num_suggestions then
      next_idx = 1
    elseif next_idx < 1 then
      next_idx = num_suggestions
    end
    spell_state.current_idx = next_idx
  end

  local replacement = spell_state.suggestions[spell_state.current_idx]
  if not replacement then
    print("No suggestion found")
    return
  end

  -- Notify user of current item and list total
  print(string.format("Spell: [%d/%d] → %s", spell_state.current_idx, #spell_state.suggestions, replacement))

  -- 3. Replace the text cleanly via API using our tracked coordinates
  local start_row, start_col = spell_state.typo_pos[1], spell_state.typo_pos[2]
  local old_line = vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or ""
  local old_total_len = #old_line

  vim.api.nvim_buf_set_text(0, start_row, start_col, start_row, start_col + spell_state.orig_len, { replacement })

  -- Update our tracking length to match the current replacement length
  spell_state.orig_len = #replacement

  -- 4. Calculate cursor shift for where you were typing
  local new_line = vim.api.nvim_buf_get_lines(0, start_row, start_row + 1, false)[1] or ""
  local delta = #new_line - old_total_len

  local ins_row, ins_col = insert_pos[1], insert_pos[2]
  if ins_row == start_row + 1 and ins_col >= start_col then
    ins_col = math.max(0, ins_col + delta)
  end

  vim.api.nvim_win_set_cursor(0, { ins_row, ins_col })
end

local function reset_spell_state()
  spell_state.typo_pos = nil
  spell_state.orig_len = 0
  spell_state.suggestions = nil
  spell_state.current_idx = 1
end

-- Keymaps
-- <C-l> initiates/resets and applies suggestion #1
vim.keymap.set("i", "<C-l>", function()
  reset_spell_state()
  navigate_spell_suggestions(0)
end, { desc = "Previous typo → suggest first option" })

-- <C-g> cycles forward (next suggestion)
vim.keymap.set("i", "<C-g>", function()
  navigate_spell_suggestions(1)
end, { desc = "Next spelling suggestion" })

-- <C-h> cycles backward (previous suggestion)
vim.keymap.set("i", "<C-h>", function()
  navigate_spell_suggestions(-1)
end, { desc = "Previous spelling suggestion" })

-- FORMATTING

-- LaTeX formatting/compilation toggle
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "plaintex", "latex", "sty" },
  callback = function(args)
    -- Each LaTeX-related buffer starts with compile mode OFF
    vim.b[args.buf].format_compile = false

    -- Toggle Format + Compile
    local function toggle_format_compile()
      vim.b.format_compile = not vim.b.format_compile

      vim.notify(vim.b.format_compile and "Format + Compile: ON" or "Format + Compile: OFF")
    end

    vim.keymap.set("n", "\\lf", toggle_format_compile, {
      buffer = args.buf,
      desc = "Toggle Format + Compile",
    })

    vim.keymap.set({ "n", "i" }, "<F1>", toggle_format_compile, {
      buffer = args.buf,
      desc = "Toggle Format + Compile",
    })

    -- Custom Format + Save
    vim.keymap.set({ "i", "x", "n", "s" }, "<C-s>", function()
      local lualine = require("lualine")

      -- Hide Lualine
      lualine.hide({
        place = { "statusline" },
        unhide = false,
      })

      -- Native statusline
      vim.o.statusline = " Writing"
      vim.cmd("redrawstatus!")

      vim.schedule(function()
        -- Format
        LazyVim.format({ force = true })

        -- Save
        vim.cmd("silent write")

        -- Single-shot compile when enabled
        if vim.b.format_compile then
          vim.cmd("VimtexCompileSS")
        end

        -- Keep native statusline visible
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
      buffer = args.buf,
      desc = "Format and Save",
    })
  end,
})

-- Generic Format + Save
vim.keymap.set({ "i", "x", "n", "s" }, "<C-s>", function()
  local lualine = require("lualine")

  lualine.hide({
    place = { "statusline" },
    unhide = false,
  })

  vim.o.statusline = " Writing"
  vim.cmd("redrawstatus!")

  vim.schedule(function()
    LazyVim.format({ force = true })
    vim.cmd("silent write")

    vim.defer_fn(function()
      lualine.hide({
        place = { "statusline" },
        unhide = true,
      })

      lualine.refresh({
        force = true,
      })

      vim.cmd("redrawstatus!")
    end, 5)
  end)
end, {
  desc = "Format and Save",
})

-- LaTeX-specific behavior
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "tex", "plaintex", "latex", "sty" },
  callback = function(args)
    vim.b[args.buf].format_compile = false

    -- Toggle single-shot compilation
    vim.keymap.set("n", "<leader>lf", function()
      vim.b.format_compile = not vim.b.format_compile

      vim.notify(vim.b.format_compile and "Format + Compile: ON" or "Format + Compile: OFF")
    end, {
      buffer = args.buf,
      desc = "Toggle Format + Compile",
    })

    -- Override <C-s> for LaTeX
    vim.keymap.set({ "i", "x", "n", "s" }, "<C-s>", function()
      local lualine = require("lualine")

      lualine.hide({
        place = { "statusline" },
        unhide = false,
      })

      vim.o.statusline = " Formatting and writing"
      vim.cmd("redrawstatus!")

      vim.schedule(function()
        LazyVim.format({ force = true })
        vim.cmd("silent write")

        if vim.b.format_compile then
          vim.cmd("VimtexCompileSS")
        end

        vim.defer_fn(function()
          lualine.hide({
            place = { "statusline" },
            unhide = true,
          })

          lualine.refresh({
            force = true,
          })

          vim.cmd("redrawstatus!")
        end, 5)
      end)
    end, {
      buffer = args.buf,
      desc = "Format and Save",
    })
  end,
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
  local title = vim.fn.input("Title: ")

  if title == "" then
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
    vim.notify("Papis created the entry, but its document folder could not be found.\n" .. output, vim.log.levels.ERROR)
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
end, { desc = "Papis: add entry" })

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

  -- Walk upward looking for main.tex.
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

  -- Remove the old generated bibliography.
  if vim.fn.filereadable(bib_file) == 1 then
    vim.fn.delete(bib_file)
  end

  vim.notify("Refreshing Papis cache…")

  vim.fn.jobstart({
    "papis",
    "-l",
    "Bibliography",
    "cache",
    "reset",
  }, {
    stdout_buffered = true,
    stderr_buffered = true,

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

    on_exit = function(_, cache_exit_code)
      if cache_exit_code ~= 0 then
        vim.schedule(function()
          vim.notify("Papis cache refresh failed (exit code " .. cache_exit_code .. ")", vim.log.levels.ERROR)
        end)
        return
      end

      vim.schedule(function()
        vim.notify("Finding entries tagged " .. project_tag .. "…")
      end)

      -- Get every document's Papis ID and tags.
      vim.fn.jobstart({
        "papis",
        "-l",
        "Bibliography",
        "list",
        "--all",
        "--format",
        "{doc[papis_id]}|{doc[tags]}",
      }, {
        stdout_buffered = true,
        stderr_buffered = true,

        on_stdout = function(_, data)
          if not data then
            return
          end

          local matching_ids = {}

          for _, line in ipairs(data) do
            if line ~= "" then
              local id, tags = line:match("^([^|]+)|(.+)$")

              if id and tags then
                id = vim.trim(id)

                -- Papis prints tags like:
                -- ['350', 'other']
                for tag in tags:gmatch("[^%[%],%s]+") do
                  tag = tag:gsub("'", ""):gsub('"', "")

                  if tag == project_tag then
                    table.insert(matching_ids, id)
                    break
                  end
                end
              end
            end
          end

          if #matching_ids == 0 then
            vim.schedule(function()
              vim.notify("No Papis entries found for tag: " .. project_tag, vim.log.levels.WARN)
            end)
            return
          end

          vim.schedule(function()
            vim.notify("Exporting " .. #matching_ids .. " entries…")
          end)

          -- Export each document separately.
          -- Papis export accepts only one QUERY argument.
          local function export_next(index)
            if index > #matching_ids then
              vim.schedule(function()
                if vim.fn.filereadable(bib_file) == 1 then
                  -- Pretty-print the generated BibTeX:
                  -- put a blank line between entries.
                  local content = table.concat(vim.fn.readfile(bib_file), "\n")

                  content = content:gsub("}%s*@", "}\n\n@")

                  vim.fn.writefile(vim.split(content, "\n"), bib_file)

                  vim.notify("Bibliography exported → " .. bib_file, vim.log.levels.INFO)
                else
                  vim.notify("Bibliography export failed: output file was not created", vim.log.levels.ERROR)
                end
              end)

              return
            end

            local cmd = {
              "papis",
              "-l",
              "Bibliography",
              "export",
              "--format",
              "bibtex",
              "--out",
              bib_file,
            }

            -- Append every entry after the first one.
            if index > 1 then
              table.insert(cmd, "--append")
            end

            table.insert(cmd, "papis_id:" .. matching_ids[index])

            vim.fn.jobstart(cmd, {
              stdout_buffered = true,
              stderr_buffered = true,

              on_stderr = function(_, export_data)
                if export_data then
                  for _, line in ipairs(export_data) do
                    if line ~= "" then
                      vim.schedule(function()
                        vim.notify("Papis: " .. line, vim.log.levels.WARN)
                      end)
                    end
                  end
                end
              end,

              on_exit = function(_, export_exit_code)
                if export_exit_code ~= 0 then
                  vim.schedule(function()
                    vim.notify(
                      "Bibliography export failed for "
                        .. matching_ids[index]
                        .. " (exit code "
                        .. export_exit_code
                        .. ")",
                      vim.log.levels.ERROR
                    )
                  end)
                  return
                end

                export_next(index + 1)
              end,
            })
          end

          export_next(1)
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
    end,
  })
end, { desc = "Papis: export project bibliography" })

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
vim.keymap.set("n", "<leader>fs", function()
  require("snacks").vimtex_toc()
end, { desc = "VimTeX TOC" })
