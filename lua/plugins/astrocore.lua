---@type LazySpec
return {
  "AstroNvim/astrocore",
  ---@type AstroCoreOpts
  opts = function(_, opts)
    -- Register the colorscheme persistence and terminal transparency hooks
    -- before any theme is applied or any terminal buffer is opened.
    require("config.colorscheme").setup()
    require("config.terminal").setup()

    local config = {
      -- Enable editor-wide AstroNvim features and protect expensive features on large files.
      features = {
        large_buf = { size = 1024 * 256, lines = 10000 },
        autopairs = true,
        cmp = true,
        diagnostics = { virtual_text = true, virtual_lines = false },
        highlighturl = true,
        notifications = true,
      },

      -- Show concise inline diagnostics while retaining underlines for visibility.
      diagnostics = {
        virtual_text = true,
        underline = true,
      },

      -- Install only the parsers used by the configured language servers.
      -- AstroCore v6 enables highlighting and indentation with Neovim's native
      -- Treesitter APIs; nvim-treesitter is only responsible for the parsers.
      treesitter = {
        ensure_installed = {
          "bash",
          "json",
          "lua",
          "luadoc",
          "markdown",
          "markdown_inline",
          "query",
          "rust",
          "sql",
          "toml",
          "vim",
          "vimdoc",
          "yaml",
        },
        highlight = true,
        indent = true,
      },

      -- Treat PostgreSQL scripts as SQL without requiring a modeline.
      filetypes = {
        extension = {
          pg = "sql",
        },
      },

      -- Apply global Neovim options through AstroCore.
      options = {
        opt = {
          relativenumber = true,
          number = true,
          spell = false,
          signcolumn = "yes",
          wrap = false,
          cursorline = true,
        },

        -- Configure only providers used by this plugin graph.
        g = {
          python3_host_prog = vim.fn.exepath "python",
          loaded_node_provider = 0,
          loaded_perl_provider = 0,
          loaded_ruby_provider = 0,
        },
      },

      -- Add buffer navigation mappings while keeping AstroNvim's defaults.
      mappings = {
        n = {
          ["]b"] = { function() require("astrocore.buffer").nav(vim.v.count1) end, desc = "Next buffer" },
          ["[b"] = { function() require("astrocore.buffer").nav(-vim.v.count1) end, desc = "Previous buffer" },

          -- Pick a visible buffer and close it without switching to it first.
          ["<Leader>bd"] = {
            function()
              require("astroui.status.heirline").buffer_picker(
                function(bufnr) require("astrocore.buffer").close(bufnr) end
              )
            end,
            desc = "Close buffer from tabline",
          },
        },
      },
    }

    -- Merge local settings after AstroNvim defaults, then remove the v6.0.6
    -- compatibility key deprecated by Neovim 0.12 in favor of `on_jump`.
    opts = vim.tbl_deep_extend("force", opts, config)
    if opts.diagnostics.jump then opts.diagnostics.jump.float = nil end
    return opts
  end,
}
