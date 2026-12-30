-- Run inside the build container: download what the config would otherwise
-- fetch on demand. Any failure exits non-zero and fails the build.
local function die(msg)
    io.stderr:write("\n" .. msg .. "\n")
    vim.cmd("cquit 1")
end

-- Everything here has to be listed: offline, opening a new filetype can't
-- install its parser.
-- stylua: ignore
local parsers = {
    "bash", "c", "c_sharp", "cpp", "css", "diff", "dockerfile", "git_config", "git_rebase", "gitattributes",
    "gitcommit", "gitignore", "go", "html", "javascript", "jsdoc", "json", "lua", "luadoc", "make", "markdown",
    "markdown_inline", "powershell", "python", "query", "razor", "regex", "rust", "scss", "sql", "ssh_config",
    "toml", "tsx", "typescript", "vim", "vimdoc", "xml", "yaml",
}
require("nvim-treesitter").install(parsers):wait(900000)
for _, lang in ipairs(parsers) do
    if #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".so", false) == 0 then
        die("parser missing: " .. lang)
    end
end

-- Language servers and formatters: the list in lua/plugins/lsp-config.lua.
require("lazy").load({ plugins = { "nvim-lspconfig" } })
vim.cmd("MasonToolsInstallSync")
-- stylua: ignore
local tools = {
    "bash-language-server", "csharpier", "docker-compose-language-service", "dockerfile-language-server",
    "json-lsp", "yaml-language-server",
    "lua-language-server", "oxfmt", "oxlint", "roslyn-language-server", "rust-analyzer", "shfmt", "stylua",
    "tailwindcss-language-server", "typescript-language-server",
}
for _, name in ipairs(tools) do
    if not require("mason-registry").is_installed(name) then
        die("mason package missing: " .. name)
    end
end

-- Native libraries of blink.cmp and codediff.nvim.
require("lazy").load({ plugins = { "blink.cmp", "neogit" } })
vim.cmd("CodeDiff install")
require("codediff.core.installer.watcher").ensure(function(path, err)
    if not path then
        die("codediff-watcher: " .. tostring(err))
    end
end)
vim.wait(120000, function()
    return #vim.fn.glob(vim.fn.stdpath("data") .. "/lazy/codediff.nvim/libvscode_diff*.so", false, true) > 0
        and vim.uv.fs_stat(vim.fn.stdpath("data") .. "/lazy/blink.cmp/target/release/version") ~= nil
end, 500)
vim.cmd("qa!")
