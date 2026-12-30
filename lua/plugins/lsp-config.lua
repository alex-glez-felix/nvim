return {
    -- Main LSP Configuration.
    -- nvim-lspconfig only ships server configs now (lsp/<name>.lua); the setup
    -- itself is Neovim's own vim.lsp.config() / vim.lsp.enable() (0.11+).
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" }, -- Load on opening a file
    dependencies = {
        -- Automatically install LSPs and related tools to stdpath for Neovim
        { "mason-org/mason.nvim", opts = {} },
        "mason-org/mason-lspconfig.nvim",
        "WhoIsSethDaniel/mason-tool-installer.nvim",
        -- blink.cmp adds its completion capabilities to every server through
        -- vim.lsp.config("*"), so they need no wiring here.
        "saghen/blink.cmp",
        -- Catalog of JSON/YAML schemas (package.json, tsconfig, GitHub workflows...)
        "b0o/SchemaStore.nvim",
    },
    config = function()
        vim.api.nvim_create_autocmd("LspAttach", {
            group = vim.api.nvim_create_augroup("alex-lsp-attach", { clear = true }),
            callback = function(event)
                local map = function(keys, func, desc, mode)
                    mode = mode or "n"
                    vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
                end
                map("<leader>r", vim.lsp.buf.rename, "Rename")
                map("ga", vim.lsp.buf.code_action, "Go to code action", { "n", "x" })
                -- Highlighting the symbol under the cursor is done by snacks.words.
            end,
        })

        -- Diagnostic Config
        -- See :help vim.diagnostic.Opts
        vim.diagnostic.config({
            virtual_lines = { current_line = true },
            severity_sort = true,
            float = { border = "rounded", source = "if_many" },
            underline = { severity = vim.diagnostic.severity.ERROR },
            signs = {
                text = {
                    [vim.diagnostic.severity.ERROR] = "󰅚 ",
                    [vim.diagnostic.severity.WARN] = "󰀪 ",
                    [vim.diagnostic.severity.INFO] = "󰋽 ",
                    [vim.diagnostic.severity.HINT] = "󰌶 ",
                },
            },
            virtual_text = {
                source = "if_many",
                spacing = 2,
            },
        })

        -- Per-server overrides, merged on top of nvim-lspconfig's defaults.
        -- See `:help lspconfig-all` for the list of servers.
        local servers = {
            lua_ls = {
                settings = {
                    Lua = {
                        completion = {
                            callSnippet = "Replace",
                        },
                        -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
                        diagnostics = { disable = { "missing-fields" } },
                    },
                },
            },
            -- Replaces the archived tailwind-tools.nvim; with Neovim 0.12 the
            -- class colours come from the server (:h lsp-document_color).
            tailwindcss = {},
            -- JavaScript / TypeScript (+ React)
            ts_ls = {},
            -- Lint fallback when bun isn't installed; with bun, nvim-lint runs
            -- `bun lint` instead (lua/plugins/lint.lua).
            oxlint = {},
            rust_analyzer = {},
            bashls = {},
            dockerls = {},
            docker_compose_language_service = {},
            -- The schemas themselves are downloaded when a file needs one, so
            -- offline these only check syntax.
            jsonls = {
                settings = {
                    json = {
                        validate = { enable = true },
                        schemas = not vim.g.offline and require("schemastore").json.schemas() or nil,
                    },
                },
            },
            yamlls = {
                settings = {
                    yaml = {
                        schemaStore = { enable = false, url = "" }, -- use SchemaStore.nvim's catalog
                        schemas = not vim.g.offline and require("schemastore").yaml.schemas() or nil,
                    },
                },
            },
            -- C#: the Roslyn server VS Code's C# extension uses. Needs the .NET
            -- SDK; loads the .sln/.csproj it finds above the file.
            roslyn_ls = {},
        }

        for name, config in pairs(servers) do
            if next(config) then
                vim.lsp.config(name, config)
            end
        end

        local ensure_installed = vim.tbl_keys(servers)
        vim.list_extend(ensure_installed, {
            "stylua", -- Used to format Lua code
            "shfmt", -- Used to format shell scripts
            "oxfmt", -- JS/TS formatter when bun isn't installed
            "csharpier", -- C# formatter
        })
        require("mason-tool-installer").setup({
            ensure_installed = ensure_installed,
            run_on_start = not vim.g.offline,
        })

        -- Calls vim.lsp.enable() for every server installed through Mason.
        -- oxlint only runs when bun (and so `bun lint`) is not available.
        require("mason-lspconfig").setup({
            automatic_enable = {
                exclude = vim.fn.executable("bun") == 1 and { "oxlint" } or {},
            },
        })
    end,
}
