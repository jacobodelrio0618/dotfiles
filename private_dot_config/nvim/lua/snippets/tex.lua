local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node
local rep = require("luasnip.extras").rep

local in_math = function()
  return vim.fn["vimtex#syntax#in_mathzone"]() == 1
end

local not_in_math = function()
  return not in_math()
end

return {

  s("\\dm", {
    t({ "", "\\[%" }), -- Start of command
    t({ "", "  " }), -- New line and 2 spaces of indentation
    i(0), -- Cursor lands here and exits snippet mode
    t({ "", "\\]%" }), -- New line and end of command
  }),

  s("\\latin", {
    t("\\textlatin{\\textit{"),
    i(0),
    t("}}"),
  }),

  s("\\greek", {
    t("\\textgreek{"),
    i(0),
    t("}"),
  }),

  s("\\are", {
    t("\\autoref{"),
    i(0),
    t("}"),
  }),
  -- Subfile Snippet

  s("\\sub", {
    t({
      "\\documentclass[../main.tex]{subfiles}%",
      "\\ifSubfilesClassLoaded{\\addbibresource{../bibliography.bib}}{}",
      "",
      "\\begin{document}",
      "  ",
    }),
    i(0),
    t({
      "",
      "\\end{document}",
    }),
  }),

  -- Beamer Snippets

  s("\\fra", {
    t({ "\\begin{frame}" }),
    i(1), -- Title position
    t({ "", "\t" }),
    i(2), -- Content position
    t({ "", "\\end{frame}" }),
    i(0), -- Final exit point after the frame
  }),

  s("blo", {
    t("\\begin{block}{"),
    i(1), -- First position: Block Title
    t("}"),
    t({ "", "\t" }),
    i(2), -- Second (and final) position: Block Content
    t({ "", "\\end{block}" }),
  }),

  -- Logic - Fitch Proof
  --
  -- s("fitch", {
  --   t({ "", "\\begin{align*}", "$\\begin{nd}" }),
  --   t({ "", "    " }),
  --   i(0),
  --   t({ "", "\\end{nd}$", "\\end{align*}" }),
  -- }),
  --
  -- s("h", {
  --   t("\\hypo{"),
  --   i(1, "Label"),
  --   t("}{"),
  --   i(2, "Formula"),
  --   t("}"),
  --   i(0),
  -- }),
  --
  -- s("j", {
  --   t("\\have{"),
  --   i(1, "Label"),
  --   t("}{"),
  --   i(2, "Formula"),
  --   t("}"),
  --   i(0),
  -- }),
  --
  -- s("s", {
  --   t({ "\\open", "   " }),
  --   i(0),
  --   t({ "", "\\close" }),
  -- }),

  -- Ebproof synthetic

  -- s("sproof", {
  --   t({
  --     "\\begin{prooftree}",
  --     "    ",
  --   }),
  --   i(0),
  --   t({
  --     "",
  --     "\\end{prooftree}",
  --   }),
  -- }),
  --
  -- s("sh", {
  --   t("\\hypo{"),
  --   i(1, "Formula"),
  --   t({ "}%", "" }),
  --   i(0),
  -- }),
  --
  -- s("sj", {
  --   t("\\infer"),
  --   i(1, "From"),
  --   t("[$"),
  --   i(2, "Rule"),
  --   t("$]{"),
  --   i(3, "Formula"),
  --   t({ "}%", "" }),
  --   i(0),
  -- }),
  --
  -- -- Ebproof analytic
  -- s("aproof", {
  --   t({
  --     "\\begin{prooftree}[proof style = downwards]%",
  --     "    ",
  --   }),
  --   i(0),
  --   t({
  --     "",
  --     "\\end{prooftree}",
  --   }),
  -- }),
  --
  -- s("aj", {
  --   i(0),
  --   t({ "", "\\hypo{\\begin{gathered} " }),
  --   i(1, "Formula"),
  --   t({ " \\\\", "    " }),
  --   i(2, "Status"),
  --   t({ "", "\\end{gathered}}%" }),
  -- }),
  --
  -- s("ah", {
  --   i(0),
  --   t({ "", "\\infer" }),
  --   i(1, "Branching"),
  --   t("[$"),
  --   i(2, "Rule"),
  --   t("$]{"),
  --   i(3, "Formula"),
  --   t("}%"),
  -- }),
  --
  -- -- Forest trees
  -- s("tree", {
  --   t({ "\\begin{center}", "    \\begin{forest}", "    for tree={l sep=-2pt, l=-2pt, no edge}", "    %" }),
  --   t({ "    [" }),
  --   t("$ "),
  --   i(1, "Formula"),
  --   t({ " $%" }),
  --   t({ "    [\\langle " }),
  --   i(2, "Rule"),
  --   t({ " \\rangle $" }),
  --   i(0),
  --   t({ "]", "    %", "    \\end{forest}", "\\end{center}" }),
  -- }),
  --
  -- s("sbranch", {
  --   t({ "", "    %" }),
  --   t({ "    [" }),
  --   t("$ "),
  --   i(1, "Formula"),
  --   t({ " $%" }),
  --   t({ "    [\\langle " }),
  --   i(2, "Rule"),
  --   t({ " \\rangle $" }),
  --   i(0),
  --   t({ "]" }),
  -- }),
  --
  -- s("obranch", {
  --   t({ "", "%" }),
  --   t({ "[" }),
  --   t("$ "),
  --   i(1, "Formula"),
  --   t({ " $%" }),
  --   t({ "[\\langle " }),
  --   i(2, "Rule"),
  --   t({ " \\rangle $" }),
  --   i(0),
  --   t({ "]" }),
  -- }),
  --
  -- s("fbranch", {
  --   t({ "%" }),
  --   t({ "[" }),
  --   t("$ "),
  --   i(1, "Formula"),
  --   t({ "]" }),
  -- }),
}, {
  -- AUTOSNIPPETS TABLE

  --No Filter

  -- s("\\m", { t("$"), i(1), t("$") }),
  -- s("\\i", { t("\\textit{"), i(1), t("}") }),
  -- s("\\e", { t("\\emph{"), i(1), t("}") }),
  -- s("\\q", { t("\\bsq{"), i(1), t("}") }),

  s({
    trig = "\\ms",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
  }, { t("$"), i(0, " "), t("$") }),

  s({
    trig = "\\is",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
  }, { t("\\textit{"), i(0), t("}") }),

  s({
    trig = "\\es",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
  }, { t("\\emph{"), i(0), t("}") }),

  s({
    trig = "\\qs",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
  }, { t("\\bsq{"), i(0), t("}") }),

  s({
    trig = "\\ts",
    snippetType = "autosnippet",
    wordTrig = false,
    hidden = false,
  }, { t("\\textquote{"), i(0), t("}") }),

  s( --
    { trig = "o0", wordTrig = false, snippetType = "autosnippet", hidden = true }, --
    { t("ö") } --
  ),

  s( --
    { trig = "¹", wordTrig = false, snippetType = "autosnippet", hidden = true }, --
    { t("{"), i(1), t("}") } --
  ),

  s( --
    { trig = "²", wordTrig = false, snippetType = "autosnippet", hidden = true }, --
    { t("["), i(1), t("]") } --
  ),

  s( --
    { trig = "³", wordTrig = false, snippetType = "autosnippet", hidden = true }, --
    { t("("), i(1), t(")") } --
  ),

  -- Environments
  --
  s({
    trig = "\\bse",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t("\\begin{bsqenv}"),
    t({ "", "  " }),
    i(1, "TEXT"),
    t({ "", "\\end{bsqenv}" }),
    i(2),
    t({ "" }),
    i(0, "PUNCT"),
  }),

  s({
    trig = "\\ftn",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t({ "\\begin{ftnenv}" }),
    t({ "", "  " }),
    i(1, "TEXP"),
    t({ "", "\\end{ftnenv}" }),
    i(2, "PUNCT"),
    t({ "" }),
    i(0),
  }),

  s({
    trig = "\\bqo",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t({ "\\begin{bqenv}", "" }),
    t("[{{\\autocite["),
    i(2, "POST"),
    t("]{"),
    i(1, "", {
      node_callbacks = {
        [events.enter] = function()
          vim.schedule(function()
            vim.schedule(function()
              require("blink.cmp").show()
            end)
          end)
        end,
      },
    }),
    t("}}}"),
    i(4, "PUNCT"),
    t("]%"),
    t({ "", "  " }),
    i(3, "TEXT"),
    t({ "", "\\end{bqenv}~%" }),
    i(0),
  }),

  s({
    trig = "\\tqe",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t({ "\\begin{textqenv}", "  " }),
    i(1, "TEXT"),
    t({ "", "\\end{textqenv}" }),
    i(2, "PUNCT"),
    t({ "" }),
    i(0),
  }),

  -- Commands

  s({
    trig = "\\auc",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t({ "%", "\\autocite[" }),
    i(2, "POST"),
    t("]{"),
    i(1, "", {
      node_callbacks = {
        [events.enter] = function()
          vim.schedule(function()
            vim.schedule(function()
              require("blink.cmp").show()
            end)
          end)
        end,
      },
    }),
    t("}"),
    i(3, "PUNCT"),
    t({ "%", "" }),
    i(0),
  }),

  s({
    trig = "\\cfr",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t({ " %", "\\autocite[\\autocap{c}fr." }),
    t("]["),
    i(2, "POST"),
    t("]{"),
    i(1, "", {
      node_callbacks = {
        [events.enter] = function()
          vim.schedule(function()
            vim.schedule(function()
              require("blink.cmp").show()
            end)
          end)
        end,
      },
    }),
    t("}"),
    i(3, "PUNCT"),
    t({ " %" }),
    i(0),
  }),
  s({
    trig = "\\ipe",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t("\\InitPerson"),
    i(3),
    t("{"),
    i(1),
    t("}{"),
    i(2),
    t("}"),
    i(0),
  }),

  s({
    trig = "\\per",
    snippetType = "autosnippet",
    wordTrig = false,
  }, {
    t("\\Person{"),
    i(1),
    t("}"),
    i(0),
  }),

  -- Math Mode
  s(
    { trig = "^", wordTrig = false, snippetType = "autosnippet", hidden = true },
    { t("^{"), i(1), t("}") },
    { condition = in_math }
  ),

  s(
    { trig = "_", wordTrig = false, snippetType = "autosnippet", hidden = true },
    { t("_{"), i(1), t("}") },
    { condition = in_math }
  ),

  s(

    { trig = "?", wordTrig = false, snippetType = "autosnippet", hidden = true },
    { t("^{"), i(1), t("}_{"), i(2), t("}"), i(0) },
    { condition = in_math }
  ),

  s(
    { trig = "mc", wordTrig = false, snippetType = "autosnippet", hidden = false },
    { t("\\mathcal{"), i(1), t("}"), i(0) },
    { --
      condition = in_math,
      show_condition = in_math, --
    }
  ),

  s(
    { trig = "mf", wordTrig = false, snippetType = "autosnippet", hidden = false },
    { t("\\mathfrak{"), i(1), t("}"), i(0) },
    { --
      condition = in_math,
      show_condition = in_math, --
    }
  ),

  s(
    { trig = "mb", wordTrig = false, snippetType = "autosnippet", hidden = false },
    { t("\\mathbb{"), i(1), t("}"), i(0) },
    { --
      condition = in_math,
      show_condition = in_math, --
    }
  ),

  s(
    { trig = "ms", wordTrig = false, snippetType = "autosnippet", hidden = false },
    { t("\\mathsf{"), i(1), t("}"), i(0) },
    { --
      condition = in_math,
      show_condition = in_math, --
    }
  ),

  s({ trig = "zf", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\mathrm{ZF}"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s( --
    { trig = "pa", wordTrig = false, snippetType = "autosnippet", hidden = false }, --
    { t("\\mathrm{PA}"), i(0) },
    { --
      condition = in_math,
      show_condition = in_math, --
    }
  ),

  s({ trig = "al", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\alpha"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "ph", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\phi"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "ps", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\psi"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "om", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\omega"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "fa", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\fall"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "eg", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\fexists"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "ln", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\lnot"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "la", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\land"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "lo", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\lor"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "ne", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\neq"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "al", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\alpha"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "geq", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\geqslant"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "leq", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\leqslant"), i(0) }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "bx", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\bar{x}") }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "by", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\bar{y}") }, { --
    condition = in_math,
    show_condition = in_math, --
  }),

  s({ trig = "...", wordTrig = false, snippetType = "autosnippet", hidden = false }, { t("\\dots") }, { --
    condition = in_math,
    show_condition = in_math, --
  }),
}
