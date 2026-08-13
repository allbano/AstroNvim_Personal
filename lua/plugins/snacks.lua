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

      -- Terminals replace toggleterm.nvim. Keep their windows transparent
      -- (no dimmed backdrop) and flush so the emulator background shows
      -- through; `lua/config/terminal.lua` clears the Normal background.
      terminal = {
        win = {
          backdrop = false,
          wo = { winblend = 0 },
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
      local maps = opts.mappings

      -- Snacks.terminal replaces the removed toggleterm.nvim. Each direction
      -- uses a distinct instance count so its window position is remembered
      -- and toggled independently.
      local terminal_toggle = function(win_opts)
        return function() require("snacks").terminal.toggle(nil, win_opts) end
      end

      local toggle = terminal_toggle()
      maps.n["<F7>"] = { toggle, desc = "Toggle terminal" }
      maps.t["<F7>"] = { "<Cmd>lua Snacks.terminal.toggle()<CR>", desc = "Toggle terminal" }
      maps.i["<F7>"] = { "<Esc><Cmd>lua Snacks.terminal.toggle()<CR>", desc = "Toggle terminal" }
      -- Requires a terminal emulator that supports binding <C-'>.
      maps.n["<C-'>"] = { toggle, desc = "Toggle terminal" }
      maps.t["<C-'>"] = { "<Cmd>lua Snacks.terminal.toggle()<CR>", desc = "Toggle terminal" }
      maps.i["<C-'>"] = { "<Esc><Cmd>lua Snacks.terminal.toggle()<CR>", desc = "Toggle terminal" }

      maps.n["<Leader>tf"] =
        { terminal_toggle { count = 2, win = { position = "float" } }, desc = "Toggle terminal float" }
      maps.n["<Leader>th"] =
        { terminal_toggle { count = 3, win = { position = "bottom" } }, desc = "Toggle terminal horizontal split" }
      maps.n["<Leader>tv"] =
        { terminal_toggle { count = 4, win = { position = "right" } }, desc = "Toggle terminal vertical split" }

      if vim.fn.executable "lazygit" == 1 then
        maps.n["<Leader>tl"] = {
          function() require("snacks").terminal.toggle("lazygit", { interactive = false }) end,
          desc = "ToggleTerm lazygit",
        }
      end

      -- Calling the same picker source again toggles the explorer closed.
      maps.n["<Leader>e"] = {
        function() require("snacks").explorer() end,
        desc = "Toggle Explorer",
      }

      -- Match the previous focus mapping: return to the editing window when
      -- focused in the explorer, otherwise reveal and focus the current file.
      maps.n["<Leader>o"] = {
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
