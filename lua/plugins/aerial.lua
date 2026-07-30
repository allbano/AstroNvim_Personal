---@type LazySpec
return {
  "stevearc/aerial.nvim",
  opts = function(_, opts)
    -- Prefer semantic LSP symbols and avoid duplicating Treesitter parsing work.
    opts.backends = vim.tbl_filter(function(backend) return backend ~= "treesitter" end, opts.backends or {})
    return opts
  end,
}
