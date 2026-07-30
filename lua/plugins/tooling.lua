---@type LazySpec
return {
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    opts = function(_, opts)
      -- Mason package names intentionally differ from some LSP config names.
      local tools = {
        "json-lsp",
        "lua-language-server",
        "marksman",
        "rust-analyzer",
        "selene",
        "shellcheck",
        "sqlfluff",
        "sqls",
        "stylua",
        "taplo",
        "yaml-language-server",
      }

      -- Extend AstroNvim defaults without creating duplicate installation jobs.
      opts.ensure_installed = require("astrocore").list_insert_unique(opts.ensure_installed or {}, tools)

      -- Install missing tools automatically in interactive sessions. Headless
      -- validation stays deterministic and can still invoke Mason commands.
      opts.run_on_start = #vim.api.nvim_list_uis() > 0
      return opts
    end,
  },
}
