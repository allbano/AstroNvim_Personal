---@type LazySpec
return {
  "folke/snacks.nvim",
  opts = {
    -- Image rendering is disabled because LaTeX/Mermaid renderers and all
    -- documentation parsers are not part of this focused configuration.
    image = {
      enabled = false,
      doc = { enabled = false },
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
}
