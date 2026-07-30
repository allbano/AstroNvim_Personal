---@type LazySpec
return {
  "AstroNvim/astrolsp",
  ---@type AstroLSPOpts
  opts = function(_, opts)
    local config = {
      -- Enable LSP features through AstroLSP's Neovim 0.12-native implementation.
      features = {
        codelens = true,
        inlay_hints = true,
        semantic_tokens = true,
      },

      -- Enable the language servers that correspond to the parsers and tools
      -- installed through Mason.
      servers = {
        "jsonls",
        "lua_ls",
        "marksman",
        "rust_analyzer",
        "sqls",
        "taplo",
        "yamlls",
      },

      -- Conform owns format-on-save. AstroLSP still exposes LSP formatters as
      -- Conform fallbacks, except for the intentionally disabled Lua and SQL ones.
      formatting = {
        format_on_save = { enabled = false },
        disabled = { "lua_ls", "sqls" },
      },

      -- Remove AstroLSP's buffer-local formatter mappings so the equivalent
      -- global Conform mappings remain authoritative after an LSP attaches.
      mappings = {
        n = {
          ["<Leader>lf"] = false,
          ["<Leader>uf"] = false,
          ["<Leader>uF"] = false,
        },
        v = {
          ["<Leader>lf"] = false,
        },
      },

      -- Merge repository-specific preferences into Neovim's native LSP configs.
      config = {
        lua_ls = {
          settings = {
            Lua = {
              workspace = { checkThirdParty = false },
              completion = { callSnippet = "Replace" },
              hint = {
                enable = true,
                arrayIndex = "Disable",
              },
            },
          },
        },

        -- Schema lists are populated below after SchemaStore has loaded.
        jsonls = {
          settings = {
            json = {
              validate = { enable = true },
            },
          },
        },

        -- Disable yamlls' remote schema store because schemastore.nvim supplies
        -- the same data locally and keeps it current through Lazy updates.
        yamlls = {
          settings = {
            yaml = {
              schemaStore = {
                enable = false,
                url = "",
              },
            },
          },
        },

        -- Run Clippy without checking dependencies on each Rust save.
        rust_analyzer = {
          settings = {
            ["rust-analyzer"] = {
              files = {
                exclude = {
                  ".direnv",
                  ".git",
                  "target",
                },
              },
              check = {
                command = "clippy",
                extraArgs = { "--no-deps" },
              },
            },
          },
        },

        -- sqls formatting is intentionally disabled because its formatter is
        -- unreliable; SQLFluff is enabled when a project provides `.sqlfluff`.
        sqls = {
          on_attach = function(client)
            client.server_capabilities.documentFormattingProvider = false
            client.server_capabilities.documentRangeFormattingProvider = false
          end,
        },
      },
    }

    -- Native `vim.lsp.config` does not run the legacy `on_new_config`
    -- callbacks, so materialize the current catalogs before merging the opts.
    config.config.jsonls.settings.json.schemas = require("schemastore").json.schemas()
    config.config.yamlls.settings.yaml.schemas = require("schemastore").yaml.schemas()
    return vim.tbl_deep_extend("force", opts, config)
  end,

  -- SchemaStore is a direct dependency, loaded on demand by jsonls/yamlls.
  dependencies = {
    { "b0o/schemastore.nvim", lazy = true },
  },
}
