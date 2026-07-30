---@type LazySpec
return {
  "HiPhish/rainbow-delimiters.nvim",
  event = "User AstroFile", -- Start after AstroNvim has classified the buffer.
  submodules = false, -- Development-only submodules are not needed at runtime.
  main = "rainbow-delimiters.setup",

  -- HTML tags already convey nesting visually, so skip rainbow highlights there.
  opts = {
    blacklist = {
      "html",
    },

    -- Avoid parsing special buffers and files above AstroCore's large-file limit.
    condition = function(bufnr)
      local buffer = require "astrocore.buffer"
      return buffer.is_valid(bufnr) and not buffer.is_large(bufnr)
    end,
  },
}
