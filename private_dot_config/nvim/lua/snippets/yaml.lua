local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

return {
  -- BOOK
  s("book", {
    t("author: "),
    i(1),
    t({
      "",
      "editor: ",
    }),
    i(2),
    t({
      "",
      "year: ",
    }),
    i(3),
    t({
      "",
      "date: ",
    }),
    i(4),
    t({
      "",
      "type: book",
      "publisher: ",
    }),
    i(5),
    t({
      "",
      "location: ",
    }),
    i(6),
    t({
      "",
      "langid: ",
    }),
    i(7),
    t({
      "",
      "keywords: ",
    }),
    i(8),
  }),

  -- ARTICLE
  s("article", {
    t("author: "),
    i(1),
    t({
      "",
      "editor: ",
    }),
    i(2),
    t({
      "",
      "year: ",
    }),
    i(3),
    t({
      "",
      "date: ",
    }),
    i(4),
    t({
      "",
      "type: article",
      "journaltitle: ",
    }),
    i(5),
    t({
      "",
      "volume: ",
    }),
    i(6),
    t({
      "",
      "number: ",
    }),
    i(7),
    t({
      "",
      "pages: ",
    }),
    i(8),
    t({
      "",
      "publisher: ",
    }),
    i(9),
    t({
      "",
      "keywords: ",
    }),
    i(10),
  }),

  -- INCOLLECTION
  s("incollection", {
    t("author: "),
    i(1),
    t({
      "",
      "editor: ",
    }),
    i(2),
    t({
      "",
      "year: ",
    }),
    i(3),
    t({
      "",
      "date: ",
    }),
    i(4),
    t({
      "",
      "type: incollection",
      "booktitle: ",
    }),
    i(5),
    t({
      "",
      "pages: ",
    }),
    i(6),
    t({
      "",
      "publisher: ",
    }),
    i(7),
    t({
      "",
      "location: ",
    }),
    i(8),
    t({
      "",
      "langid: ",
    }),
    i(9),
    t({
      "",
      "keywords: ",
    }),
    i(10),
  }),

  -- INREFERENCE
  s("inreference", {
    t("author: "),
    i(1),
    t({
      "",
      "editor: ",
    }),
    i(2),
    t({
      "",
      "year: ",
    }),
    i(3),
    t({
      "",
      "date: ",
    }),
    i(4),
    t({
      "",
      "type: inreference",
      "booktitle: ",
    }),
    i(5),
    t({
      "",
      "edition: ",
    }),
    i(6),
    t({
      "",
      "pages: ",
    }),
    i(7),
    t({
      "",
      "publisher: ",
    }),
    i(8),
    t({
      "",
      "location: ",
    }),
    i(9),
    t({
      "",
      "langid: ",
    }),
    i(10),
    t({
      "",
      "keywords: ",
    }),
    i(11),
  }),

  -- INBOOK
  s("inbook", {
    t("author: "),
    i(1),
    t({
      "",
      "editor: ",
    }),
    i(2),
    t({
      "",
      "year: ",
    }),
    i(3),
    t({
      "",
      "date: ",
    }),
    i(4),
    t({
      "",
      "type: inbook",
      "booktitle: ",
    }),
    i(5),
    t({
      "",
      "publisher: ",
    }),
    i(6),
    t({
      "",
      "location: ",
    }),
    i(7),
    t({
      "",
      "bookauthor: ",
    }),
    i(8),
    t({
      "",
      "langid: ",
    }),
    i(9),
    t({
      "",
      "keywords: ",
    }),
    i(10),
  }),
}
