-- return {
--   {
--     "neovim/nvim-lspconfig",
--     opts = {
--       diagnostics = {
--         virtual_text = {
--           prefix = "",
--           -- prefix = "●",
--           source = false,
--           format = function()
--             return ""
--           end,
--         },
--         virtual_lines = false,
--         underline = true,
--       },
--
--       servers = {
--         texlab = {
--           on_attach = function(client)
--             client.server_capabilities.inlayHintProvider = false
--           end,
--         },
--       },
--     },
--   },
-- }
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        update_in_insert = true,
        underline = true,

        virtual_text = {
          prefix = "",
          source = false,
          format = function()
            return ""
          end,
        },

        virtual_lines = false,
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
