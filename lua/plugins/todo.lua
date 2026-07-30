-- Keep one canonical keyword set for highlighting, project search and movement.
local keyword_groups = {
  DiagnosticError = { "FIX", "FIXME", "FIXIT", "BUG", "ISSUE" },
  DiagnosticWarn = { "TODO", "HACK", "WARN", "WARNING" },
  DiagnosticInfo = { "NOTE", "INFO" },
  DiagnosticHint = { "PERF", "OPTIM", "PERFORMANCE", "TEST", "TESTING", "PASSED", "FAILED" },
}

local keywords = {}
for _, group_keywords in pairs(keyword_groups) do
  vim.list_extend(keywords, group_keywords)
end
table.sort(keywords)

-- Snacks passes this Rust-compatible regular expression directly to ripgrep.
local picker_pattern = ([[\b(%s)\b]]):format(table.concat(keywords, "|"))

-- Neovim's search uses Vim regex syntax and powers the next/previous mappings.
local search_pattern = ([[\C\<\(%s\)\>]]):format(table.concat(keywords, [[\|]]))

---@type LazySpec
return {
  {
    "nvim-mini/mini.hipatterns",
    version = "*", -- Track the stable branch instead of development snapshots.
    event = "User AstroFile",
    opts = function()
      local highlighters = {}

      -- MiniHipatterns uses Lua frontier patterns to highlight standalone
      -- keywords without matching them inside longer identifiers.
      for group, group_keywords in pairs(keyword_groups) do
        for _, keyword in ipairs(group_keywords) do
          highlighters[keyword:lower()] = {
            pattern = ("%%f[%%w]()%s()%%f[%%W]"):format(keyword),
            group = group,
          }
        end
      end

      return { highlighters = highlighters }
    end,
  },

  {
    "AstroNvim/astrocore",
    opts = function(_, opts)
      local maps = opts.mappings.n

      -- Search all configured TODO-style keywords without Todo Comments.
      maps["<Leader>fT"] = {
        function()
          require("snacks").picker.grep {
            title = "TODOs",
            search = picker_pattern,
            live = false,
          }
        end,
        desc = "Find TODOs",
      }

      -- Preserve sequential TODO navigation with Neovim's native search.
      maps["]T"] = {
        function() vim.fn.search(search_pattern, "W") end,
        desc = "Next TODO comment",
      }
      maps["[T"] = {
        function() vim.fn.search(search_pattern, "bW") end,
        desc = "Previous TODO comment",
      }

      return opts
    end,
  },
}
