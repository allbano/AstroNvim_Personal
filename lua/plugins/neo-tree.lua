---@type LazySpec
return {
  "nvim-neo-tree/neo-tree.nvim",
  opts = {
    -- Surface LSP diagnostics next to files in the explorer.
    enable_diagnostics = true,

    -- Use a consistent Nerd Font icon set for repository status.
    default_component_configs = {
      git_status = {
        symbols = {
          added = "󰬈",
          modified = "󰬔",
          deleted = "󰬋",
          renamed = "󰬙",
          untracked = "󰬛",
          ignored = "󰬐",
          unstaged = "󰬜",
          staged = "󰬚",
          conflict = "󰬊",
        },
      },
    },
  },
}
