-- Keep terminal buffers (`:terminal`, Snacks.terminal) transparent over the
-- real emulator background instead of painting them with the theme's base
-- color. The background of `Normal`/`NormalNC` is cleared while at least one
-- terminal is open and restored when the last one closes, so the rest of the
-- editor keeps the theme's solid palette.
--
-- Only the background is touched: `termguicolors` stays enabled globally and
-- the ANSI palette of the terminal buffer is left to the emulator (the
-- colorschemes are configured with their terminal-color integrations off).

local M = {}

local open_terminals = 0
local saved_bg

--- Clear the global background while a terminal buffer is open.
local function clear_terminal_background()
  if open_terminals == 0 then saved_bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg end
  open_terminals = open_terminals + 1
  vim.api.nvim_set_hl(0, "Normal", { bg = nil })
  vim.api.nvim_set_hl(0, "NormalNC", { bg = nil })
end

--- Restore the saved background once the last terminal buffer closes.
local function restore_terminal_background()
  open_terminals = math.max(0, open_terminals - 1)
  if open_terminals == 0 then
    vim.api.nvim_set_hl(0, "Normal", { bg = saved_bg })
    vim.api.nvim_set_hl(0, "NormalNC", { bg = saved_bg })
  end
end

--- Register the transparency autocmds. Idempotent like colorscheme.setup().
function M.setup()
  if vim.g.terminal_transparent_setup then return end
  vim.g.terminal_transparent_setup = true

  local group = vim.api.nvim_create_augroup("user_terminal_transparent", { clear = true })

  vim.api.nvim_create_autocmd("TermOpen", {
    group = group,
    desc = "Clear the terminal background over the emulator",
    callback = clear_terminal_background,
  })

  vim.api.nvim_create_autocmd("TermClose", {
    group = group,
    desc = "Restore the theme background after the last terminal closes",
    callback = restore_terminal_background,
  })
end

return M
