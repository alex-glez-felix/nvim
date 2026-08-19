-- Let the terminal's background (and Hyprland's blur) show through Neovim, the
-- way the rest of Omarchy's themed apps do.
--
-- Sourced automatically at startup, and again by lua/omarchy/theme.lua after
-- every theme switch, since applying a colorscheme repaints these groups.

--- Clear a group's background while keeping its other attributes.
local function make_transparent(name)
    local ok, hl = pcall(vim.api.nvim_get_hl, 0, { name = name, link = false })
    if ok then
        hl.bg = nil
        vim.api.nvim_set_hl(0, name, hl)
    end
end

local groups = {
    "Normal",
    "NormalNC",
    "NormalFloat",
    "FloatBorder",
    "Pmenu",
    "Terminal",
    "EndOfBuffer",
    "FoldColumn",
    "Folded",
    "SignColumn",
    "LineNr",
    "CursorLineNr",
    "WhichKeyFloat",
    -- snacks
    "SnacksNormal",
    "SnacksNormalNC",
    "SnacksWinBar",
    "SnacksDashboardNormal",
    "SnacksPickerNormal",
    "SnacksPickerPreviewNormal",
    "SnacksPickerListNormal",
    "SnacksPickerInputNormal",
    -- notify
    "NotifyINFOBody",
    "NotifyERRORBody",
    "NotifyWARNBody",
    "NotifyTRACEBody",
    "NotifyDEBUGBody",
    "NotifyINFOTitle",
    "NotifyERRORTitle",
    "NotifyWARNTitle",
    "NotifyTRACETitle",
    "NotifyDEBUGTitle",
    "NotifyINFOBorder",
    "NotifyERRORBorder",
    "NotifyWARNBorder",
    "NotifyTRACEBorder",
    "NotifyDEBUGBorder",
}

for _, name in ipairs(groups) do
    make_transparent(name)
end
