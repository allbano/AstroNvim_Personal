-- Persist the user's last selected colorscheme across Neovim sessions.
--
-- AstroUI applies the configured fallback theme during startup, before the
-- editor is entered. This module restores the previously saved theme after
-- that point and records every subsequent `:colorscheme` change (including
-- the theme picker) so the next session opens with the same colors.

local M = {}

local state_file = vim.fn.stdpath "state" .. "/user/colorscheme"
local initialized = false

--- Read the last persisted colorscheme name, or nil when none exists.
---@return string?
function M.get_persisted()
  local handle = io.open(state_file, "r")
  if not handle then return nil end
  local name = handle:read "*l"
  handle:close()
  if not name or name == "" then return nil end
  return name
end

--- Write the current colorscheme to the state file.
function M.save()
  local name = vim.g.colors_name
  if not name or name == "" then return end
  vim.fn.mkdir(vim.fn.fnamemodify(state_file, ":h"), "p")
  local handle = io.open(state_file, "w")
  if not handle then return end
  handle:write(name, "\n")
  handle:close()
end

--- Restore the persisted theme after AstroUI has applied its fallback and
--- arm the persistence for the rest of the session.
function M.restore()
  if initialized then return end
  initialized = true
  local saved = M.get_persisted()
  if saved and saved ~= vim.g.colors_name then
    -- Defer until the lazy-load machinery is ready: running `:colorscheme`
    -- synchronously inside an autocmd during startup fails with E185 because
    -- the theme plugin (lazy) is not on the runtimepath yet.
    vim.schedule(function() pcall(vim.cmd.colorscheme, saved) end)
  end
end

--- Register the persistence autocmds. Idempotent: the AstroCore opts function
--- may run more than once while lazy.nvim resolves the plugin graph.
function M.setup()
  if vim.g.colorscheme_persist_setup then return end
  vim.g.colorscheme_persist_setup = true

  local group = vim.api.nvim_create_augroup("user_colorscheme_persist", { clear = true })

  -- Record every theme change, but not the fallback theme applied during the
  -- startup sequence: saving there would overwrite the user's previous choice
  -- with the default before the persisted theme is restored.
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    desc = "Persist the last selected colorscheme",
    callback = function()
      if initialized then M.save() end
    end,
  })

  -- Restore on the first UI entry or, without a UI (headless), on VimEnter.
  -- `M.restore` is idempotent, so whichever event fires first wins.
  vim.api.nvim_create_autocmd({ "UIEnter", "VimEnter" }, {
    group = group,
    desc = "Restore the last persisted colorscheme",
    callback = M.restore,
  })
end

return M
