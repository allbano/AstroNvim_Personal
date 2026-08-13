---@type LazySpec
return {
  "catppuccin/nvim",
  name = "catppuccin", -- Give lazy.nvim the module name used by Catppuccin.
  -- Load on demand through `:colorscheme` or the theme picker so the plugin
  -- is not installed or configured at startup unless the user selects it.
  lazy = true,
  opts = {
    flavour = "mocha", -- Use Catppuccin's dark Mocha palette by default.

    -- Leave transparency to transparent.nvim so it can restore solid colors.
    transparent_background = false,
    float = {
      transparent = false, -- Keep floating windows solid when transparency is off.
    },

    -- Preserve the terminal emulator's ANSI palette inside `:terminal`: the
    -- default is already false, kept explicit to document the intent.
    term_colors = false,
  },
}
