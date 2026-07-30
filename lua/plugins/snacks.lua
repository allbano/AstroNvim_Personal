---@type LazySpec
return {
  {
    "folke/snacks.nvim",
    opts = {
      -- Image rendering is disabled because LaTeX/Mermaid renderers and all
      -- documentation parsers are not part of this focused configuration.
      image = {
        enabled = false,
        doc = { enabled = false },
      },

      -- Replace netrw and Neo-tree with the explorer already provided by
      -- Snacks. File watching, Git status, diagnostics and follow-file stay on.
      explorer = {
        enabled = true,
        replace_netrw = true,
        trash = true,
      },
      picker = {
        sources = {
          explorer = {
            watch = true,
            diagnostics = true,
            git_status = true,
            follow_file = true,
          },
        },
      },

      -- Preserve the personalized AstroNvim dashboard header.
      dashboard = {
        preset = {
          header = table.concat({
            " █████  ███████ ████████ ██████   ██████ ",
            "██   ██ ██         ██    ██   ██ ██    ██",
            "███████ ███████    ██    ██████  ██    ██",
            "██   ██      ██    ██    ██   ██ ██    ██",
            "██   ██ ███████    ██    ██   ██  ██████ ",
            "",
            "███    ██ ██    ██ ██ ███    ███",
            "████   ██ ██    ██ ██ ████  ████",
            "██ ██  ██ ██    ██ ██ ██ ████ ██",
            "██  ██ ██  ██  ██  ██ ██  ██  ██",
            "██   ████   ████   ██ ██      ██",
          }, "\n"),
        },
      },
    },
  },

  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      local maps = opts.mappings.n

      -- Calling the same picker source again toggles the explorer closed.
      maps["<Leader>e"] = {
        function() require("snacks").explorer() end,
        desc = "Toggle Explorer",
      }

      -- Match the previous focus mapping: return to the editing window when
      -- focused in the explorer, otherwise reveal and focus the current file.
      maps["<Leader>o"] = {
        function()
          local snacks = require "snacks"
          local explorer = (snacks.picker.get { source = "explorer" })[1]
          if explorer and explorer:is_focused() then
            vim.cmd.wincmd "p"
          else
            explorer = snacks.explorer.reveal()
            if explorer then explorer:focus "list" end
          end
        end,
        desc = "Toggle Explorer Focus",
      }

      return opts
    end,
  },
}
