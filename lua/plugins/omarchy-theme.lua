-- Colorscheme, tracking whatever theme Omarchy currently has applied.
-- The reading and reloading lives in lua/omarchy/theme.lua.

local omarchy = require("omarchy.theme")

local specs = omarchy.read()

-- Applying the colorscheme is a spec of its own so that it runs after lazy has
-- resolved the theme plugin's opts, whichever plugin this theme is built on.
specs[#specs + 1] = {
    name = "omarchy-theme",
    dir = vim.fn.stdpath("config"),
    lazy = false,
    priority = 1000,
    config = function()
        omarchy.apply()

        vim.api.nvim_create_user_command("OmarchyThemeReload", function()
            omarchy.reload()
        end, { desc = "Re-read and apply the current Omarchy theme" })

        -- Reloading the config drops every highlight group, so put the theme
        -- back afterwards.
        vim.api.nvim_create_autocmd("User", {
            pattern = "LazyReload",
            callback = function()
                vim.schedule(omarchy.apply)
            end,
        })
    end,
}

return specs
