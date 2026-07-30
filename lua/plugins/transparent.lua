---@type LazySpec
return {
  "xiyaowong/transparent.nvim",
  lazy = false, -- The plugin must observe every colorscheme change.
  opts = {
    -- Preserve transparent floating windows from the previous configuration.
    extra_groups = { "NormalFloat" },

    -- Keep the active line readable while the surrounding window is clear.
    exclude_groups = { "CursorLine", "CursorLineNr" },

    -- Snacks uses dedicated highlight groups instead of NormalFloat for its
    -- picker and explorer windows, so clear those only while transparency is on.
    on_clear = function() require("transparent").clear_prefix "SnacksPicker" end,
  },
}
