return { -- Autocompletion
    "saghen/blink.cmp",
    event = "InsertEnter", -- Only load when you start typing
    version = "1.*", -- release tags ship the prebuilt Rust fuzzy matcher
    dependencies = {
        -- Snippet collection; blink's built-in snippet source (on top of
        -- Neovim's vim.snippet) picks it up automatically.
        "rafamadriz/friendly-snippets",
        "folke/lazydev.nvim",
    },
    --- @module 'blink.cmp'
    --- @type blink.cmp.Config
    opts = {
        keymap = {
            -- 'default': <c-y> accepts, <c-space> opens menu/docs, <c-n>/<c-p>
            -- select, <c-e> hides, <c-k> toggles signature help, <tab>/<s-tab>
            -- jump inside a snippet. See :h blink-cmp-config-keymap
            preset = "default",
        },

        appearance = {
            -- 'mono' (default) for 'Nerd Font Mono' or 'normal' for 'Nerd Font'
            nerd_font_variant = "mono",
        },

        completion = {
            -- <c-space> shows the documentation; set auto_show = true to show it after a delay.
            documentation = { auto_show = false, auto_show_delay_ms = 500 },
        },

        sources = {
            default = { "lsp", "path", "snippets", "lazydev" },
            providers = {
                lazydev = { module = "lazydev.integrations.blink", score_offset = 100 },
                snippets = { score_offset = -100 },
            },
        },

        snippets = { preset = "default" },

        -- Rust fuzzy matcher (faster, typo-tolerant); falls back to Lua with a
        -- warning if the prebuilt binary can't be downloaded.
        fuzzy = { implementation = "prefer_rust_with_warning" },

        -- Shows a signature help window while you type arguments for a function
        signature = { enabled = true },
    },
}
