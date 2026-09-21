return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    window = {
      width = 33,
      position = "float",
    },

    filesystem = {
      window = {
        fuzzy_finder_mappings = {
          ["<C-j>"] = "move_cursor_down",
          ["<C-k>"] = "move_cursor_up",
        },
      },
    },
  },
}
