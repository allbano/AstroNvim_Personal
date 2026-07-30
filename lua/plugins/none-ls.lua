---@type LazySpec
return {
  {
    "nvimtools/none-ls.nvim",
    opts = function(_, opts)
      local null_ls = require "null-ls"

      -- Only enable project-sensitive tools when their configuration exists.
      local has_selene_config = function(utils) return utils.root_has_file "selene.toml" end
      local has_sqlfluff_config = function(utils) return utils.root_has_file ".sqlfluff" end

      -- Register each formatter/linter once. AstroLSP consumes these sources as
      -- an LSP client and handles synchronous formatting before a file is saved.
      local sources = {
        null_ls.builtins.formatting.stylua,
        null_ls.builtins.diagnostics.selene.with { condition = has_selene_config },
        null_ls.builtins.diagnostics.sqlfluff.with { condition = has_sqlfluff_config },
        null_ls.builtins.formatting.sqlfluff.with { condition = has_sqlfluff_config },
      }

      opts.sources = require("astrocore").list_insert_unique(opts.sources or {}, sources)
      return opts
    end,
  },

  {
    "jay-babu/mason-null-ls.nvim",
    opts = {
      -- Disable Mason's catch-all source registration. Sources are explicitly
      -- selected above, avoiding duplicates and unexpected tools.
      handlers = {
        function() end,
      },
    },
  },
}
