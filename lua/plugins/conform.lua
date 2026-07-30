---@type LazySpec
return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre", -- Load immediately before the first automatic format.
    cmd = "ConformInfo", -- Also load when inspecting formatter availability.
    -- Loading Mason first places its managed executables on PATH, including
    -- when the first action after the dashboard is saving a new file.
    dependencies = { "mason-org/mason.nvim" },
    opts = function()
      local util = require "conform.util"

      return {
        -- Use dedicated formatters where they are more predictable than LSP
        -- formatting. Other filetypes fall back to their language server.
        formatters_by_ft = {
          lua = { "stylua" },
          sql = { "sqlfluff" },
        },

        -- SQLFluff needs a project dialect, so do not run it without its
        -- configuration file. Conform then tries the configured LSP fallback.
        formatters = {
          sqlfluff = {
            cwd = util.root_file { ".sqlfluff" },
            require_cwd = true,
          },
        },

        -- Apply the same selection for manual and automatic formatting.
        default_format_opts = {
          lsp_format = "fallback",
          timeout_ms = 2000,
        },

        -- `nil` means enabled. Dedicated Conform flags avoid colliding with
        -- AstroLSP's `autoformat` state, which stays disabled below.
        format_on_save = function(bufnr)
          if vim.g.conform_autoformat == false or vim.b[bufnr].conform_autoformat == false then return end
          return {
            lsp_format = "fallback",
            timeout_ms = 2000,
          }
        end,

        notify_on_error = true,
        notify_no_formatters = false,
      }
    end,
  },

  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      local maps = opts.mappings

      -- Format the whole buffer in normal mode or the current selection in
      -- visual mode. Conform infers the visual range when none is supplied.
      local format = function()
        require("conform").format {
          async = true,
          lsp_format = "fallback",
          timeout_ms = 2000,
        }
      end
      maps.n["<Leader>lf"] = { format, desc = "Format buffer" }
      maps.x["<Leader>lf"] = { format, desc = "Format selection" }

      -- Preserve AstroNvim's previous buffer and global autoformat toggles.
      maps.n["<Leader>uf"] = {
        function()
          vim.b.conform_autoformat = vim.b.conform_autoformat == false
          local state = vim.b.conform_autoformat and "on" or "off"
          require("astrocore").notify(("Buffer autoformatting %s"):format(state))
        end,
        desc = "Toggle autoformatting (buffer)",
      }
      maps.n["<Leader>uF"] = {
        function()
          vim.g.conform_autoformat = vim.g.conform_autoformat == false
          local state = vim.g.conform_autoformat and "on" or "off"
          require("astrocore").notify(("Global autoformatting %s"):format(state))
        end,
        desc = "Toggle autoformatting (global)",
      }

      return opts
    end,
  },
}
