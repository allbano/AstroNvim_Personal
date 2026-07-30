---@type LazySpec
return {
  "rebelot/heirline.nvim",
  opts = function(_, opts)
    local status = require "astroui.status"

    -- Resolve the current file's directory relative to Neovim's working directory.
    local relative_directory = status.provider.filename {
      modify = ":.:h",
      fallback = "",
    }

    -- Build a VS Code-like winbar directly from AstroUI's supported components.
    opts.winbar = {
      init = function(self) self.bufnr = vim.api.nvim_get_current_buf() end,
      fallthrough = false,

      -- Inactive windows show only a subdued path and filename.
      {
        condition = function() return not status.condition.is_active() end,
        status.component.separated_path {
          path_func = relative_directory,
          padding = { left = 2 },
        },
        status.component.file_info {
          file_icon = {
            hl = status.hl.file_icon "winbar",
            padding = { left = 0 },
          },
          filename = {},
          filetype = false,
          file_modified = false,
          file_read_only = false,
          hl = status.hl.get_attributes("winbarnc", true),
          surround = false,
          update = "BufEnter",
        },
      },

      -- The active window adds LSP breadcrumbs after the path and filename.
      {
        status.component.separated_path {
          path_func = relative_directory,
        },
        status.component.file_info {
          file_icon = {
            hl = status.hl.filetype_color,
            padding = { left = 0 },
          },
          filename = {},
          filetype = false,
          file_modified = false,
          file_read_only = false,
          hl = status.hl.get_attributes("winbar", true),
          surround = false,
          update = "BufEnter",
        },
        status.component.breadcrumbs {
          icon = { hl = true },
          hl = status.hl.get_attributes("winbar", true),
          prefix = true,
          padding = { left = 0 },
        },
      },
    }

    return opts
  end,
}
