---@type LazySpec
return {
  "folke/tokyonight.nvim",
  lazy = true, -- lazy.nvim loads colorschemes automatically when requested.
  opts = {
    style = "moon", -- Use TokyoNight's higher-contrast moon palette.
    transparent = true, -- Use the terminal background without another transparency plugin.
    styles = {
      sidebars = "transparent",
      floats = "transparent",
    },
  },
}
