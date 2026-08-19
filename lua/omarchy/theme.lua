-- Omarchy drives the colorscheme.
--
-- `omarchy theme set <name>` rewrites ~/.local/state/omarchy/current/theme/ in
-- place, including a generated neovim.lua holding the lazy.nvim spec for that
-- theme. Reading it is the whole integration; the theme-set hook in
-- ~/.config/omarchy/hooks/theme-set.d/ tells a running instance when to re-read.
--
-- Nothing here is memoised. Every call goes back to disk, because the file this
-- module reads is expected to change underneath a running Neovim.

local M = {}

M.file = vim.env.HOME .. "/.local/state/omarchy/current/theme/neovim.lua"

M.transparency = vim.fn.stdpath("config") .. "/plugin/omarchy-transparency.lua"

--- Read the generated spec for the theme Omarchy currently has applied.
---
--- Omarchy carries the colorscheme name in a `LazyVim/LazyVim` entry, which is
--- how its own LazyVim-based config picks it up. This config has no LazyVim, so
--- that entry is stripped out here -- leaving it in the returned specs would
--- have lazy.nvim clone and load the whole distribution.
---@return LazyPluginSpec[] specs, string? colorscheme
function M.read()
    local chunk = loadfile(M.file)
    if not chunk then
        return {}, nil
    end

    local ok, spec = pcall(chunk)
    if not ok or type(spec) ~= "table" then
        return {}, nil
    end

    local specs, colorscheme = {}, nil
    for _, plugin in ipairs(spec) do
        if plugin[1] == "LazyVim/LazyVim" then
            colorscheme = plugin.opts and plugin.opts.colorscheme
        else
            specs[#specs + 1] = plugin
        end
    end

    return specs, colorscheme
end

--- Name lazy.nvim knows the current theme's plugin by, or nil if the spec is
--- unreadable.
---@param specs LazyPluginSpec[]
---@return string?
local function plugin_name(specs)
    local spec = specs[1]
    return spec and (spec.name or spec[1]) or nil
end

--- Apply the theme Omarchy currently has set to this instance.
---@return boolean applied
function M.apply()
    local specs, colorscheme = M.read()
    if not colorscheme then
        return false
    end

    vim.cmd("highlight clear")
    if vim.fn.exists("syntax_on") == 1 then
        vim.cmd("syntax reset")
    end

    -- Light themes set this themselves. Resetting first keeps a light -> dark
    -- switch from leaving `background` stuck on "light".
    vim.o.background = "dark"

    local config = require("lazy.core.config")
    local loader = require("lazy.core.loader")

    local plugin = plugin_name(specs)
    plugin = plugin and config.plugins[plugin]

    if plugin and plugin._.loaded then
        -- Omarchy 4 generates nearly every theme from one plugin (aether) with a
        -- different palette in `opts`, so switching themes often does not change
        -- which plugin is loaded. lazy.nvim skips setup() for a plugin that is
        -- already loaded, so drop the plugin's Lua modules and force a reload --
        -- otherwise the previous theme's palette is replayed from cache.
        require("lazy.core.util").walkmods(plugin.dir .. "/lua", function(modname)
            package.loaded[modname] = nil
            package.preload[modname] = nil
        end)
        loader.reload(plugin)
    else
        loader.colorscheme(colorscheme)
    end

    local ok, err = pcall(vim.cmd.colorscheme, colorscheme)
    if not ok then
        vim.notify("Omarchy theme: " .. err, vim.log.levels.WARN)
        return false
    end

    -- The colorscheme repaints every highlight group, so transparency has to be
    -- re-applied on top of it rather than only at startup.
    if vim.fn.filereadable(M.transparency) == 1 then
        vim.cmd.source(M.transparency)
    end

    vim.api.nvim_exec_autocmds("ColorScheme", { modeline = false })
    vim.cmd("redraw!")

    return true
end

--- Re-read the theme from disk and apply it. Called by the theme-set hook.
function M.reload()
    -- Re-evaluate the spec modules first: `apply` reloads the theme plugin
    -- through lazy, which reads `opts` off the resolved spec, and those opts are
    -- what actually differ between two aether-based themes.
    require("lazy.core.plugin").load()
    vim.schedule(M.apply)
end

return M
