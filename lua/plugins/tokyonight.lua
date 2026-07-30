---@type LazySpec
return {
  "folke/tokyonight.nvim",
  lazy = true, -- lazy.nvim loads colorschemes automatically when requested.
  opts = {
    style = "moon", -- Use TokyoNight's higher-contrast moon palette.
    -- Keep a solid palette as the restore target for TransparentDisable.
    -- transparent.nvim removes the selected backgrounds while it is enabled.
    transparent = false,
    styles = {
      sidebars = "dark",
      floats = "dark",
    },
  },
}
