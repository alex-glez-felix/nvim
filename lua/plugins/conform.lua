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
            -- You can customize some of the format options for the filetype (:help conform.format)
            rust = { "rustfmt", lsp_format = "fallback" },
            sh = { "shfmt" },
            bash = { "shfmt" },
            cs = { "csharpier" },
            -- `bun fmt` when bun is installed, oxfmt otherwise (first available wins)
            javascript = { "bun_fmt", "oxfmt", stop_after_first = true },
            typescript = { "bun_fmt", "oxfmt", stop_after_first = true },
            javascriptreact = { "bun_fmt", "oxfmt", stop_after_first = true },
            typescriptreact = { "bun_fmt", "oxfmt", stop_after_first = true },
            json = { "bun_fmt", "oxfmt", stop_after_first = true },
            jsonc = { "bun_fmt", "oxfmt", stop_after_first = true },
            css = { "bun_fmt", "oxfmt", stop_after_first = true },
            yaml = { "bun_fmt", "oxfmt", stop_after_first = true },
        },
        formatters = {
            -- Bun's built-in formatter. It reads the project's Prettier/oxfmt
            -- config if there is one. --no-script keeps it from running the
            -- package.json "fmt" script instead.
            bun_fmt = {
                command = "bun",
                args = { "fmt", "--no-script", "--stdin-filepath", "$FILENAME" },
                stdin = true,
            },
        },
        format_on_save = {
            -- These options will be passed to conform.format()
            timeout_ms = 500,
            lsp_format = "fallback",
        },
    },
}
