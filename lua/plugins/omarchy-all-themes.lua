-- Every colorscheme Omarchy can switch to, declared so lazy has them installed
-- but left unloaded until lua/omarchy/theme.lua asks for one. Without this, the
-- first switch to a given theme would block on a git clone.
--
-- Omarchy 4 generates most theme specs on top of aether; the single-theme
-- entries are what Omarchy 3.8 and a few standalone themes still use.

local function theme(repo, opts)
    return vim.tbl_extend("error", { repo, lazy = true, priority = 1000 }, opts or {})
end

return {
    theme("bjarneo/aether.nvim", { branch = "v3", name = "aether" }),
    theme("bjarneo/ethereal.nvim"),
    theme("bjarneo/hackerman.nvim"),
    theme("bjarneo/vantablack.nvim"),
    theme("bjarneo/white.nvim"),
    theme("catppuccin/nvim", { name = "catppuccin" }),
    theme("EdenEast/nightfox.nvim"),
    theme("ellisonleao/gruvbox.nvim"),
    theme("ficcdaf/ashen.nvim"),
    theme("folke/tokyonight.nvim"),
    theme("gthelding/monokai-pro.nvim"),
    theme("kepano/flexoki-neovim"),
    theme("neanias/everforest-nvim"),
    theme("omacom-io/lumon.nvim"),
    theme("OldJobobo/miasma.nvim"),
    theme("OldJobobo/retro-82.nvim"),
    theme("rebelot/kanagawa.nvim"),
    theme("ribru17/bamboo.nvim"),
    theme("rose-pine/neovim", { name = "rose-pine" }),
    theme("tahayvr/matteblack.nvim"),
}
