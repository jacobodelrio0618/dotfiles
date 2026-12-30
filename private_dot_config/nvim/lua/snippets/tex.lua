local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local rep = require("luasnip.extras").rep

local MATH_NODES = {
  displayed_equation = true,
  inline_formula = true,
  math_environment = true,
}

local TEXT_NODES = {
  text_mode = true,
  label_definition = true,
  label_reference = true,
}

local function in_math()
  local node = vim.treesitter.get_node()
  while node do
    local node_type = node:type()
    if TEXT_NODES[node_type] then
      return false
    elseif MATH_NODES[node_type] then
      return true
    end
    node = node:parent()
  end
  return false
end

return {

  -- Language
  -- Language
  s("\\ltex", {
    t("% LTeX: language="),
    i(1, "it-IT", {
      node_callbacks = {
        [events.enter] = function()
          vim.schedule(function()
            if _G.select_ltex_language then
              _G.select_ltex_language(function(choice)
                if choice then
                  local node = ls.session.current_nodes[vim.api.nvim_get_current_buf()]
                  if node then
                    node:set_text({ choice })
                  end
                end
              end)
            else
              vim.notify("LTeX language picker not found", vim.log.levels.ERROR)
            end
          end)
        end,
      },
    }),
    t({ "", "" }),
  }),

  -- Main snippets

  s({ trig = "\\dm", dscr = "Display math block" }, {
    t({ "", "\\begin{equation}%" }),
    t({ "", "  " }),
    i(0, "[MATH]"),
    t({ "", "\\end{equation}%" }),
  }),

  s({ trig = "\\latin", dscr = "Italic Latin text" }, {
    t("\\textlatin{\\textit{"),
    i(0, "[T]"),
    t("}}"),
  }),

  s({ trig = "\\greek", dscr = "Greek text" }, {
    t("\\textgreek{"),
    i(0, "[T]"),
    t("}"),
  }),

  s({ trig = "\\are", dscr = "Automatic reference" }, {
    t("\\autoref{"),
    i(0, "[L]"),
    t("}"),
  }),

  --- Subfiles
  s({
    trig = "\\sc",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Subfile document template",
  }, {
    t({
      "\\documentclass[../main.tex]{subfiles}%",
      "\\ifSubfilesClassLoaded{\\addbibresource{../bibliography.bib}}{}",
      "",
      "\\begin{document}",
      "  ",
    }),
    i(0, "[TEXT]"),
    t({
      "",
      "\\end{document}",
    }),
  }),
  s({
    trig = "\\subf",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Insert project-relative subfile path",
  }, {
    t("\\subfile{"),
    i(1, "", {
      node_callbacks = {
        [events.enter] = function(node)
          local root = LazyVim.root()

          vim.schedule(function()
            Snacks.explorer({
              cwd = root,

              on_show = function(picker)
                vim.schedule(function()
                  picker:focus("list")
                  picker.input:stopinsert()
                end)
              end,

              actions = {
                insert_subfile_path = function(picker)
                  local item = picker:current()

                  if not item or not item.file or item.dir then
                    return
                  end

                  local path = vim.fs.relpath(root, item.file)

                  if not path then
                    return
                  end

                  picker:close()

                  vim.schedule(function()
                    node:set_text({ "./" .. path })
                  end)
                end,
              },

              win = {
                list = {
                  keys = {
                    ["<C-y>"] = {
                      "insert_subfile_path",
                      mode = { "n" },
                      desc = "Insert subfile path",
                    },
                  },
                },
              },
            })
          end)
        end,
      },
    }),
    t("}"),
    i(0),
  }),
  -- s({
  --   trig = "\\subf",
  --   snippetType = "autosnippet",
  --   wordTrig = false,
  --   dscr = "Include subfile and trigger blink",
  -- }, {
  --   t("\\subfile{./"),
  --   i(1, {
  --     node_callbacks = {
  --       [events.enter] = function()
  --         vim.schedule(function()
  --           vim.schedule(function()
  --             require("blink.cmp").show()
  --           end)
  --         end)
  --       end,
  --     },
  --   }),
  --   t("}"),
  --   i(0),
  -- }),

  --- Headings

  s({
    trig = "\\s1",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Section",
  }, {
    t("\\section{"),
    i(1, "[TITLE]"),
    t("}"),
    t({ "", "\t" }),
    i(0),
  }),
  s({
    trig = "\\s2",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Subsection",
  }, {
    t("\\subsection{"),
    i(1, "[TITLE]"),
    t("}"),
    t({ "", "\t" }),
    i(0),
  }),
  s({
    trig = "\\s3",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Subsubsection",
  }, {
    t("\\subsubsection{"),
    i(1, "[TITLE]"),
    t("}"),
    t({ "", "\t" }),
    i(0),
  }),

  -- Environments

  s({
    trig = "\\bmr",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Beamer frame",
  }, {
    t("\\begin{frame}{"),
    i(1, "[TITLE]"),
    t("}"),
    t({ "", "\t" }),
    i(2, "[TEXT]"),
    t({ "", "\\end{frame}" }),
  }),

  s({
    trig = "\\blo",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Beamer block",
  }, {
    t("\\begin{block}{"),
    i(1, "[TITLE]"),
    t("}"),
    t({ "", "\t" }),
    i(0, "[TEXT]"),
    t({ "", "\\end{block}" }),
  }),

  -- Text formatting

  s({
    trig = "\\ms",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Inline math",
  }, {
    t("$"),
    i(0, "[M]"),
    t("$"),
  }),

  s({
    trig = "\\is",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Italic text",
  }, {
    t("\\textit{"),
    i(0, "[T]"),
    t("}"),
  }),

  s({
    trig = "\\es",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Emphasized text",
  }, {
    t("\\emph{"),
    i(0, "[T]"),
    t("}"),
  }),

  s({
    trig = "\\qs",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Block quotation",
  }, {
    t("\\bsq{"),
    i(0, "[T]"),
    t("}"),
  }),

  s({
    trig = "\\ts",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
    dscr = "Inline quotation",
  }, {
    t("\\textquote{"),
    i(0, "[T]"),
    t("}"),
  }),

  -- Characters

  s({
    trig = "o0",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = true,
    dscr = "Insert ö",
  }, {
    t("ö"),
  }),

  s({
    trig = "¹",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = true,
    dscr = "Insert braces",
  }, {
    t("{"),
    i(1, "[T]"),
    t("}"),
  }),

  s({
    trig = "²",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = true,
    dscr = "Insert square brackets",
  }, {
    t("["),
    i(1, "[T]"),
    t("]"),
  }),

  s({
    trig = "³",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = true,
    dscr = "Insert parentheses",
  }, {
    t("("),
    i(1, "[T]"),
    t(")"),
  }),

  -- Custom environments

  s({
    trig = "\\bse",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "BSQ quotation environment",
  }, {
    t("\\begin{bsqenv}"),
    t({ "", "  " }),
    i(1, "[TEXT]"),
    t({ "", "\\end{bsqenv}" }),
    i(2, "[TEXT]"),
    t({ "" }),
    i(0, "[PUNCT]"),
  }),

  s({
    trig = "\\ftn",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Footnote environment",
  }, {
    t({ "\\begin{ftnenv}" }),
    t({ "", "  " }),
    i(1, "[TEXT]"),
    t({ "", "\\end{ftnenv}" }),
    i(2, "[PUNCT]"),
    t({ "" }),
    i(0, "[TEXT]"),
  }),

  s(
    {
      trig = "\\bqo",
      snippetType = "autosnippet",
      wordTrig = false,
      dscr = "Block quotation with citation",
    },
    (function()
      return {
        t({ "\\begin{bqenv}", "" }),
        t("[{{\\autocite["),
        i(2, "[POST]"),
        t("]{"),
        i(
          1,
          "",
          (function()
            local opened_papis = false
            return {
              node_callbacks = {
                [events.enter] = function()
                  if opened_papis then
                    return
                  end
                  opened_papis = true

                  vim.defer_fn(function()
                    if vim.fn.exists(":Papis") == 2 and vim.api.nvim_get_mode().mode:match("^i") then
                      pcall(vim.cmd, "Papis search")
                    end
                  end, 50)
                end,
              },
            }
          end)()
        ),
        t("}}}"),
        i(4, "[PUNCT]"),
        t("]%"),
        t({ "", "  " }),
        i(3, "[TEXT]"),
        t({ "", "\\end{bqenv}" }),
        i(0),
      }
    end)()
  ),
  -- s({
  --   trig = "\\bqo",
  --   snippetType = "autosnippet",
  --   wordTrig = false,
  --   dscr = "Block quotation with citation",
  -- }, {
  --   t({ "\\begin{bqenv}", "" }),
  --   t("[{{\\autocite["),
  --   i(2, "[POST]"),
  --   t("]{"),
  --   i(1, "", {
  --     node_callbacks = {
  --       [events.enter] = function()
  --         vim.defer_fn(function()
  --           if vim.fn.exists(":Papis") == 2 then
  --             pcall(vim.cmd, "Papis search")
  --           else
  --             vim.notify("Papis command not found", vim.log.levels.WARN)
  --           end
  --         end, 50)
  --       end,
  --     },
  --   }),
  --   t("}}}"),
  --   i(4, "[PUNCT]"),
  --   t("]%"),
  --   t({ "", "  " }),
  --   i(3, "[TEXT]"),
  --   t({ "", "\\end{bqenv}" }),
  --   i(0),
  -- }),

  s({
    trig = "\\tqe",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Text quotation environment",
  }, {
    t({ "\\begin{textqenv}", "  " }),
    i(1, "[TEXT]"),
    t({ "", "\\end{textqenv}" }),
    i(2, "[PUNCT]"),
    t({ "" }),
    i(0),
  }),

  -- Lists

  s({
    trig = "\\+",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "List item",
  }, {
    t({ "", "", "\\item " }),
    i(1, "", {
      node_callbacks = {
        [events.enter] = function()
          vim.schedule(function()
            vim.defer_fn(function()
              vim.cmd("normal! ==")
              require("luasnip").jump(1)
            end, 50)
          end)
        end,
      },
    }),
    i(0, "[T]"),
  }),

  s({
    trig = "\\ben",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Enumerated list",
  }, {
    t({ "\\begin{enumerate}" }),
    t({ "", "  \\item " }),
    i(0, "[T]"),
    t({ "", "\\end{enumerate}" }),
  }),

  -- Commands

  s({
    trig = "\\auc",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Citation with postnote",
  }, {
    t({ "%", "\\autocite[" }),
    i(2, "[POST]"),
    t("]{"),
    i(
      1,
      "",
      (function()
        local opened_papis = false
        return {
          node_callbacks = {
            [events.enter] = function()
              if opened_papis then
                return
              end
              opened_papis = true

              vim.defer_fn(function()
                if vim.fn.exists(":Papis") == 2 and vim.api.nvim_get_mode().mode:match("^i") then
                  pcall(vim.cmd, "Papis search")
                end
              end, 50)
            end,
          },
        }
      end)()
    ),
    t("}"),
    i(3, "[PUNCT]"),
    t({ "%", "" }),
    i(0, "[TEXT]"),
  }),

  s({
    trig = "\\cfr",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Cross-reference citation",
  }, {
    t({ " %", "\\autocite[\\autocap{c}fr." }),
    t("]["),
    i(2, "[POST]"),
    t("]{"),
    i(
      1,
      "",
      (function()
        local opened_papis = false
        return {
          node_callbacks = {
            [events.enter] = function()
              if opened_papis then
                return
              end
              opened_papis = true

              vim.defer_fn(function()
                if vim.fn.exists(":Papis") == 2 and vim.api.nvim_get_mode().mode:match("^i") then
                  pcall(vim.cmd, "Papis search")
                end
              end, 50)
            end,
          },
        }
      end)()
    ),
    t("}"),
    i(3, "[PUNCT]"),
    t({ " %" }),
    i(0, "[TEXT]"),
  }),

  s({
    trig = "\\ipe",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Initialize person",
  }, {
    t("\\InitPerson"),
    i(3, "[OPTION]"),
    t("{"),
    i(1, "[NAME]"),
    t("}{"),
    i(2, "[DESCRIPTION]"),
    t("}"),
    i(0, "[TEXT]"),
  }),

  s({
    trig = "\\per",
    snippetType = "autosnippet",
    wordTrig = false,
    dscr = "Person reference",
  }, {
    t("\\Person{"),
    i(1, "[NAME]"),
    t("}"),
    i(0, "[TEXT]"),
  }),

  -- Math mode

  s({
    trig = "^",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Superscript",
  }, {
    t("^{"),
    i(1, "[TEXT]"),
    t("}"),
  }, {
    condition = in_math,
  }),

  s({
    trig = "_",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Subscript",
  }, {
    t("_{"),
    i(1, "[TEXT]"),
    t("}"),
  }, {
    condition = in_math,
  }),

  s({
    trig = "?",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Combined super/subscript",
  }, {
    t("^{"),
    i(1, "[SUPER]"),
    t("}_{"),
    i(2, "[SUB]"),
    t("}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
  }),

  s({
    trig = "mc",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Calligraphic math",
  }, {
    t("\\mathcal{"),
    i(1, "[TEXT]"),
    t("}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "mf",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Fraktur math",
  }, {
    t("\\mathfrak{"),
    i(1, "[TEXT]"),
    t("}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "mb",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Blackboard bold",
  }, {
    t("\\mathbb{"),
    i(1, "[TEXT]"),
    t("}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "ms",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Sans-serif math",
  }, {
    t("\\mathsf{"),
    i(1, "[TEXT]"),
    t("}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "zf",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Zermelo-Fraenkel",
  }, {
    t("\\mathrm{ZF}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "pa",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Peano arithmetic",
  }, {
    t("\\mathrm{PA}"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "al",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Greek alpha",
  }, {
    t("\\alpha"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "ph",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Greek phi",
  }, {
    t("\\phi"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "ps",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Greek psi",
  }, {
    t("\\psi"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "om",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Greek omega",
  }, {
    t("\\omega"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "fa",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Universal quantifier",
  }, {
    t("\\fall"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "eg",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Existential quantifier",
  }, {
    t("\\fexists"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "ln",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Logical negation",
  }, {
    t("\\lnot"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "la",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Logical conjunction",
  }, {
    t("\\land"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "lo",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Logical disjunction",
  }, {
    t("\\lor"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "ne",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Not equal",
  }, {
    t("\\neq"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "geq",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Greater than or equal",
  }, {
    t("\\geqslant"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "leq",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Less than or equal",
  }, {
    t("\\leqslant"),
    i(0, "[TEXT]"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "bx",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Barred x",
  }, {
    t("\\bar{x}"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "by",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Barred y",
  }, {
    t("\\bar{y}"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),

  s({
    trig = "...",
    wordTrig = false,
    snippetType = "autosnippet",
    hidden = false,
    dscr = "Ellipsis",
  }, {
    t("\\dots"),
  }, {
    condition = in_math,
    show_condition = in_math,
  }),
}
