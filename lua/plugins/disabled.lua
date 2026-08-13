---@type LazySpec
return {
  -- Preserve the existing choice to avoid `jj`/`jk` escape mappings.
  { "max397574/better-escape.nvim", enabled = false },

  -- Replacements are configured locally without plenary.nvim.
  { "nvimtools/none-ls.nvim", enabled = false },
  { "jay-babu/mason-null-ls.nvim", enabled = false },
  { "nvim-neo-tree/neo-tree.nvim", enabled = false },
  { "s1n7ax/nvim-window-picker", enabled = false },
  { "folke/todo-comments.nvim", enabled = false },

  -- Terminals are provided by Snacks.terminal; the AstroNvim default spec of
  -- toggleterm.nvim stays disabled so :Lazy clean can uninstall it.
  { "akinsho/toggleterm.nvim", enabled = false },
}
