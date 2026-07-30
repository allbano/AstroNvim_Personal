---@type LazySpec
return {
  "mfussenegger/nvim-lint",
  event = "User AstroFile", -- Load only after AstroNvim identifies a real file.
  opts = {
    -- ShellCheck is the only linter not represented by an active none-ls source.
    linters_by_ft = {
      sh = { "shellcheck" },
    },
  },
  config = function(_, opts)
    local lint = require "lint"
    lint.linters_by_ft = opts.linters_by_ft

    -- Run once for the file that caused the plugin to load.
    lint.try_lint()

    -- Re-run after meaningful editing events. No private nvim-lint functions
    -- or global libuv timers are needed for this lightweight linter.
    vim.api.nvim_create_autocmd({ "BufWritePost", "InsertLeave" }, {
      group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
      desc = "Run configured external linters",
      callback = function(args)
        if vim.bo[args.buf].buftype ~= "" then return end
        vim.api.nvim_buf_call(args.buf, function() lint.try_lint() end)
      end,
    })
  end,
}
