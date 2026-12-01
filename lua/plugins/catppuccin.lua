---@type LazySpec
return {
  "catppuccin/nvim",
  name = "catppuccin", -- Give lazy.nvim the module name used by Catppuccin.
  -- Keep the plugin's colors directory on Neovim's runtimepath so every
  -- flavour appears in `:colorscheme` completion and in the theme picker.
  -- `lazy = true` hides them from completion: Neovim only scans `colors/`
  -- directories that are already on the runtimepath.
  lazy = false,
  priority = 1000, -- Configure the colorscheme before other startup plugins.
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
