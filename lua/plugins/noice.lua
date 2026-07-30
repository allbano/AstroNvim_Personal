---@type LazySpec
return {
  "folke/noice.nvim",
  event = "VeryLazy", -- Defer message UI setup until the editor is ready.
  dependencies = {
    "MunifTanjim/nui.nvim", -- Provide the popup primitives used by Noice.
  },
  opts = {
    -- Render the command line in a popup near the bottom of the screen.
    cmdline = {
      enabled = true,
      view = "cmdline_popup",
    },

    -- Route regular messages through `vim.notify`, which Snacks provides.
    messages = {
      enabled = true,
      view = "notify",
    },

    -- Keep the command popup and its completion menu aligned.
    views = {
      cmdline_popup = {
        position = {
          row = "95%",
          col = "50%",
        },
        size = {
          width = "60%",
          height = "auto",
        },
      },
      popupmenu = {
        position = {
          row = "99%",
          col = "50%",
        },
        size = {
          width = "60%",
        },
      },
    },

    -- Let Noice render hover and signature help without deprecated overrides.
    lsp = {
      hover = { enabled = true },
      signature = { enabled = true },
    },
  },
}
