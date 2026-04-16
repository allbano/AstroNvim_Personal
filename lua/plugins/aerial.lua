---@type LazySpec
return {
  {
    "stevearc/aerial.nvim",
    opts = function(_, opts)
      opts.backends = vim.tbl_filter(function(backend)
        return backend ~= "treesitter"
      end, opts.backends or {})
      return opts
    end,
  },
}
