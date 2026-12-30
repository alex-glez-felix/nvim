-- nvim-treesitter `main` branch: it only installs parsers and queries now.
-- Highlighting, folding and incremental selection are built into Neovim 0.12;
-- this file just turns them on per buffer.
--
-- Incremental selection (was gnn/grn/grc/grm) is native now: in visual mode
-- `an` grows the selection to the parent node, `in` shrinks it, and `]n`/`[n`
-- move to the next/previous sibling.

local ensure_installed = {
    "bash",
    "c",
    "diff",
    "html",
    "lua",
    "luadoc",
    "markdown",
    "markdown_inline",
    "query",
    "regex",
    "vim",
    "vimdoc",
    "typescript",
}

-- Filetypes that keep their regular indentexpr instead of tree-sitter's.
local no_ts_indent = { ruby = true }

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    dependencies = { "OXY2DEV/markview.nvim" },
    lazy = false,
    config = function()
        local ts = require("nvim-treesitter")
        if not vim.g.offline then
            ts.install(ensure_installed)
        end

        local available = {}
        for _, lang in ipairs(ts.get_available()) do
            available[lang] = true
        end

        local function attach(buf, lang)
            if not vim.api.nvim_buf_is_valid(buf) or not pcall(vim.treesitter.start, buf, lang) then
                return
            end
            if not no_ts_indent[vim.bo[buf].filetype] then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("alex-treesitter", { clear = true }),
            callback = function(args)
                local lang = vim.treesitter.language.get_lang(args.match)
                if not lang then
                    return
                end
                if vim.treesitter.language.add(lang) then
                    attach(args.buf, lang)
                elseif available[lang] and not vim.g.offline then
                    -- Same as the old `auto_install = true`.
                    ts.install(lang):await(function()
                        vim.schedule(function()
                            attach(args.buf, lang)
                        end)
                    end)
                end
            end,
        })
    end,
}
