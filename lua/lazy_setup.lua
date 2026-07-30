-- Build the plugin graph from AstroNvim and the local plugin specifications.
require("lazy").setup({
  {
    "AstroNvim/AstroNvim",
    version = "^6", -- Follow stable AstroNvim v6 releases instead of nightly commits.
    import = "astronvim.plugins",
    opts = {
      mapleader = " ", -- Configure the leader before plugin mappings are created.
      maplocalleader = ",", -- Use comma for filetype-local mappings.
      icons_enabled = true, -- Enable Nerd Font icons throughout AstroNvim.
      pin_plugins = nil, -- Use the plugin snapshot associated with the selected v6 release.
      update_notifications = true, -- Notify when a second update is needed for a new snapshot.
    },
  },
  { import = "plugins" }, -- Apply repository-specific plugins and overrides.
} --[[@as LazySpec]], {
  -- Keep safe fallback colorschemes available while plugins are installed.
  install = { colorscheme = { "astrotheme", "habamax" } },
  -- Make the Lazy UI opaque so it remains readable with a transparent theme.
  ui = { backdrop = 100 },
  performance = {
    rtp = {
      -- Disable bundled runtime plugins that this configuration does not use.
      disabled_plugins = {
        "gzip",
        "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "zipPlugin",
      },
    },
  },
} --[[@as LazyConfig]])
