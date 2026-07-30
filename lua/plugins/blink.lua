---@type LazySpec
return {
  "saghen/blink.cmp",
  opts = {
    -- Keep the compact single-line borders used by the previous completion UI.
    completion = {
      menu = { border = "single" },
      documentation = {
        window = { border = "single" },
      },
    },

    -- Match signature-help borders with completion and documentation windows.
    signature = {
      window = { border = "single" },
    },
  },
}
