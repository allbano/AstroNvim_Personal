---@type LazySpec
return {
  "mfussenegger/nvim-lint",
  event = "User AstroFile", -- Load only after AstroNvim identifies a real file.
  -- Ensure Mason's bin directory is on PATH before spawning managed linters.
  dependencies = { "mason-org/mason.nvim" },
  opts = {
    -- Each former none-ls diagnostic source now runs directly through nvim-lint.
    linters_by_ft = {
      lua = { "selene" },
      sh = { "shellcheck" },
      sql = { "sqlfluff" },
    },

    -- Project-sensitive linters only run when their configuration establishes
    -- both the intended rules and the subprocess working directory.
    config_files = {
      lua = "selene.toml",
      sql = ".sqlfluff",
    },
  },
  config = function(_, opts)
    local lint = require "lint"
    lint.linters_by_ft = opts.linters_by_ft

    -- Find the nearest project configuration without changing Neovim's cwd.
    local function config_root(bufnr, filename)
      local buffer_name = vim.api.nvim_buf_get_name(bufnr)
      local start = buffer_name ~= "" and vim.fs.dirname(buffer_name) or vim.uv.cwd()
      local config = vim.fs.find(filename, { path = start, upward = true, type = "file" })[1]
      return config and vim.fs.dirname(config) or nil
    end

    local function lint_buffer(bufnr)
      if not vim.api.nvim_buf_is_valid(bufnr) or vim.bo[bufnr].buftype ~= "" then return end

      local filetype = vim.bo[bufnr].filetype
      local linters = opts.linters_by_ft[filetype]
      if not linters then return end

      local cwd
      local config_file = opts.config_files[filetype]
      if config_file then
        cwd = config_root(bufnr, config_file)
        if not cwd then
          -- Clear diagnostics left from a previous project where the linter
          -- was enabled, without invoking an unconfigured external process.
          for _, name in ipairs(linters) do
            vim.diagnostic.reset(lint.get_namespace(name), bufnr)
          end
          return
        end
      end

      vim.api.nvim_buf_call(bufnr, function() lint.try_lint(linters, { cwd = cwd }) end)
    end

    -- Run once for the file that caused the plugin to load.
    lint_buffer(vim.api.nvim_get_current_buf())

    -- Re-run only after saves. In particular, this avoids spawning the Python
    -- SQLFluff process every time Insert mode is left.
    vim.api.nvim_create_autocmd("BufWritePost", {
      group = vim.api.nvim_create_augroup("user_lint", { clear = true }),
      desc = "Run configured external linters",
      callback = function(args) lint_buffer(args.buf) end,
    })
  end,
}
