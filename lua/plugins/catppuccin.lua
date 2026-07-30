---@type LazySpec
return {
  "catppuccin/nvim",
  name = "catppuccin", -- Give lazy.nvim the module name used by Catppuccin.
  -- Keep the colors directory on Neovim's runtimepath so every flavour appears
  -- in :colorscheme completion and in the interactive theme picker.
  lazy = false,
  priority = 1000, -- Configure the colorscheme before other startup plugins.
  opts = {
    flavour = "mocha", -- Use Catppuccin's dark Mocha palette by default.

    -- Leave transparency to transparent.nvim so it can restore solid colors.
    transparent_background = false,
    float = {
      transparent = false, -- Keep floating windows solid when transparency is off.
    },
  },
}
