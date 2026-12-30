-- return {
--   "nvim-lualine/lualine.nvim",
--   event = "VeryLazy",
--   init = function()
--     vim.g.lualine_laststatus = vim.o.laststatus
--     if vim.fn.argc(-1) > 0 then
--       vim.o.statusline = " "
--     else
--       vim.o.laststatus = 0
--     end
--
--     -- VIMTEX STATUS LOGIC
--     _G.vimtex_compile_status_icon = " " -- Default idle icon
--
--     local group = vim.api.nvim_create_augroup("VimtexStatus", { clear = true })
--
--     vim.api.nvim_create_autocmd("User", {
--       pattern = { "VimtexEventCompileStarted", "VimtexEventCompiling" },
--       group = group,
--       callback = function()
--         _G.vimtex_compile_status_icon = " "
--       end,
--     })
--     vim.api.nvim_create_autocmd("User", {
--       pattern = "VimtexEventCompileSuccess",
--       group = group,
--       callback = function()
--         _G.vimtex_compile_status_icon = " "
--       end,
--     })
--     vim.api.nvim_create_autocmd("User", {
--       pattern = "VimtexEventCompileFailed",
--       group = group,
--       callback = function()
--         _G.vimtex_compile_status_icon = " "
--       end,
--     })
--     vim.api.nvim_create_autocmd("User", {
--       pattern = "VimtexEventCompileStopped",
--       group = group,
--       callback = function()
--         _G.vimtex_compile_status_icon = " "
--       end,
--     })
--   end,
--
--   opts = function()
--     -- local icons = LazyVim.config.icons
--     vim.o.laststatus = vim.g.lualine_laststatus
--
--
--     return {
--       options = {
--         theme = "auto",
--         globalstatus = vim.o.laststatus == 2,
--         component_separators = { left = "", right = "" },
--         section_separators = { left = "", right = "" },
--         disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard", "image", } },
--       },
--       sections = {
--         lualine_a = {
--           {
--             "mode",
--             -- fmt = function(str)
--             --   return str:sub(1, 1)
--             -- end,
--             color = function()
--               local mode_hl = {
--                 n = "String", -- Normal
--                 i = "Function", -- Insert
--                 v = "Statement", -- Visual
--                 V = "Statement", -- Visual Line
--                 ["\22"] = "Statement", -- Visual Block (Ctrl-V)
--                 c = "Constant", -- Command
--                 s = "Type", -- Select
--                 S = "Type",
--                 ["\19"] = "Type",
--                 R = "DiagnosticError", -- Replace
--                 t = "Special", -- Terminal
--               }
--               local hl_group = mode_hl[vim.fn.mode()] or "Normal"
--               return {
--                 fg = Snacks.util.color(hl_group),
--                 bg = vim.g.theme_surface,
--                 gui = "bold",
--               }
--             end,
--           },
--         },
--         lualine_b = {
--           LazyVim.lualine.root_dir(),
--         },
--         lualine_c = {},
--         lualine_x = {
--           -- <F1>: Autoformat on <C-s>
--           {
--             function()
--               return vim.b.save_format and "F" or ""
--             end,
--             cond = function()
--               return vim.b.save_format == true
--             end,
--           },
--
--           -- <F2>: LaTeX compile on <C-s>
--           {
--             function()
--               return vim.b.save_compile and "C" or ""
--             end,
--             cond = function()
--               local ft = vim.bo.filetype
--               local is_tex = ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
--               return is_tex and vim.b.save_compile == true
--             end,
--           },
--
--           -- Compile Status
--           {
--             function()
--               return _G.vimtex_compile_status_icon
--             end,
--             cond = function()
--               local ft = vim.bo.filetype
--               return ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
--             end,
--           },
--
--           Snacks.profiler.status(),
--
--           {
--             function()
--               return require("noice").api.status.command.get()
--             end,
--             cond = function()
--               return package.loaded["noice"] and require("noice").api.status.command.has()
--             end,
--           },
--         },
--         lualine_y = {
--           { "progress", separator = " ", padding = { left = 1, right = 0 } },
--           { "location", padding = { left = 0, right = 1 } },
--         },
--         lualine_z = {},
--       },
--     }
--   end,
-- }
return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  init = function()
    vim.g.lualine_laststatus = vim.o.laststatus
    if vim.fn.argc(-1) > 0 then
      vim.o.statusline = " "
    else
      vim.o.laststatus = 0
    end

    -- VIMTEX STATUS LOGIC
    _G.vimtex_compile_status_icon = " "

    local group = vim.api.nvim_create_augroup("VimtexStatus", { clear = true })

    vim.api.nvim_create_autocmd("User", {
      pattern = { "VimtexEventCompileStarted", "VimtexEventCompiling" },
      group = group,
      callback = function()
        _G.vimtex_compile_status_icon = " "
      end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "VimtexEventCompileSuccess",
      group = group,
      callback = function()
        _G.vimtex_compile_status_icon = " "
      end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "VimtexEventCompileFailed",
      group = group,
      callback = function()
        _G.vimtex_compile_status_icon = " "
      end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "VimtexEventCompileStopped",
      group = group,
      callback = function()
        _G.vimtex_compile_status_icon = " "
      end,
    })
  end,

  opts = function()
    vim.o.laststatus = vim.g.lualine_laststatus

    -- LTeX LANGUAGE
    local function ltex_language()
      local clients = vim.lsp.get_clients({
        bufnr = 0,
        name = "ltex",
      })

      for _, client in ipairs(clients) do
        local lang = client.config.settings
          and client.config.settings.ltex
          and client.config.settings.ltex.language

        if lang then
          return "󰗊 " .. lang
        end
      end

      return "󰗊 --"
    end

    return {
      options = {
        theme = "auto",
        globalstatus = vim.o.laststatus == 2,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
        disabled_filetypes = {
          statusline = {
            "dashboard",
            "alpha",
            "ministarter",
            "snacks_dashboard",
            "image",
          },
        },
      },

      sections = {
        lualine_a = {
          {
            "mode",
            color = function()
              local mode_hl = {
                n = "String",
                i = "Function",
                v = "Statement",
                V = "Statement",
                ["\22"] = "Statement",
                c = "Constant",
                s = "Type",
                S = "Type",
                ["\19"] = "Type",
                R = "DiagnosticError",
                t = "Special",
              }
              local hl_group = mode_hl[vim.fn.mode()] or "Normal"
              return {
                fg = Snacks.util.color(hl_group),
                bg = vim.g.theme_surface,
                gui = "bold",
              }
            end,
          },
        },

        lualine_b = {
          LazyVim.lualine.root_dir(),
        },

        lualine_c = {},

        lualine_x = {
          -- <F1>: Autoformat on <C-s>
          {
            function()
              return vim.b.save_format and "F" or ""
            end,
            cond = function()
              return vim.b.save_format == true
            end,
          },

          -- <F2>: LaTeX compile on <C-s>
          {
            function()
              return vim.b.save_compile and "C" or ""
            end,
            cond = function()
              local ft = vim.bo.filetype
              local is_tex = ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
              return is_tex and vim.b.save_compile == true
            end,
          },

          -- Compile Status
          {
            function()
              return _G.vimtex_compile_status_icon
            end,
            cond = function()
              local ft = vim.bo.filetype
              return ft == "tex" or ft == "plaintex" or ft == "latex" or ft == "sty"
            end,
          },

          Snacks.profiler.status(),

          {
            function()
              return require("noice").api.status.command.get()
            end,
            cond = function()
              return package.loaded["noice"] and require("noice").api.status.command.has()
            end,
          },
        },

        lualine_y = {
          {
            ltex_language,
            cond = function()
              return vim.tbl_contains({
                "tex",
                "bib",
                "markdown",
                "text",
                "gitcommit",
              }, vim.bo.filetype)
            end,
            padding = { left = 1, right = 1 },
          },
          { "location", padding = { left = 0, right = 1 } },
        },

        lualine_z = {},
      },
    }
  end,
}
