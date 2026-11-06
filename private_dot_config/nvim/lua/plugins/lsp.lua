return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = {
          prefix = "●",
          source = false,
          format = function()
            return ""
          end,
        },
        virtual_lines = false,
        underline = true,
      },

      servers = {
        texlab = {
          on_attach = function(client)
            client.server_capabilities.inlayHintProvider = false
          end,
        },
      },
    },
  },
}
