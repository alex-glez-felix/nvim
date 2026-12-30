return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = "",
            desc = "[F]ormat buffer",
        },
    },
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            -- Conform will run multiple formatters sequentially
            python = { "isort", "black" },
            -- You can customize some of the format options for the filetype (:help conform.format)
            rust = { "rustfmt", lsp_format = "fallback" },

            go = { "gofumpt", lsp_format = "fallback" },
            -- Conform will run the first available formatter
            javascript = { "biome", "prettier", stop_after_first = true },
            typescript = { "biome", "prettier", stop_after_first = true },
            javascriptreact = { "biome", "prettier", stop_after_first = true },
            typescriptreact = { "biome", "prettier", stop_after_first = true },
        },
        format_on_save = {
            -- These options will be passed to conform.format()
            timeout_ms = 500,
            lsp_format = "fallback",
        },
    },
}
