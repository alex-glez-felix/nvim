-- `bun lint` (Bun's built-in, ESLint-compatible linter). It has no language
-- server, so nvim-lint runs it on the buffer and reads its ESLint-style JSON.
-- Without bun, the oxlint language server takes over (lua/plugins/lsp-config.lua).
local js_filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" }

return {
    "mfussenegger/nvim-lint",
    ft = js_filetypes,
    cond = function()
        return vim.fn.executable("bun") == 1
    end,
    config = function()
        local lint = require("lint")

        lint.linters.bun_lint = {
            name = "bun_lint",
            cmd = "bun",
            stdin = true,
            args = {
                "lint",
                "--no-script", -- lint the buffer, not the package.json "lint" script
                "--format",
                "json",
                "--stdin",
                "--stdin-filename",
                function()
                    return vim.api.nvim_buf_get_name(0)
                end,
            },
            ignore_exitcode = true, -- exits 1 when it finds problems
            parser = function(output, bufnr)
                local diagnostics = require("lint.linters.eslint").parser(output, bufnr)
                for _, d in ipairs(diagnostics) do
                    d.source = "bun lint"
                end
                return diagnostics
            end,
        }

        lint.linters_by_ft = {}
        for _, ft in ipairs(js_filetypes) do
            lint.linters_by_ft[ft] = { "bun_lint" }
        end

        vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
            group = vim.api.nvim_create_augroup("alex-lint", { clear = true }),
            callback = function()
                if vim.bo.modifiable then
                    lint.try_lint()
                end
            end,
        })
        lint.try_lint()
    end,
}
