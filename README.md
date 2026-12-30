# nvim

A lazy.nvim config, with the colorscheme driven by [Omarchy](https://omarchy.org/)'s
system-wide theme.

## Install

```bash
git clone https://github.com/alex-glez-felix/nvim.git ~/.config/nvim
nvim   # lazy.nvim bootstraps itself and installs everything on first launch
```

## Offline install (no access to GitHub)

On a machine with internet and docker, build a bundle for Ubuntu 24.04 x86_64:

```bash
offline/build.sh ~/nvim-offline
```

Copy the resulting `.tar.gz` over, then on the offline machine, as your own user:

```bash
tar xzf nvim-offline-ubuntu24.04-*.tar.gz
./nvim-offline-ubuntu24.04-*/install.sh
```

It carries Neovim, plugins, parsers, language servers, Node, bun, ripgrep, fd,
lazygit and a Nerd Font. An existing config and data directory are kept as
`*.bak-<date>`. To update, build a new bundle and run its `install.sh` again.

The installer creates `~/.local/share/nvim/offline`, which makes the config skip
downloads and update checks. A filetype only gets a parser if it is listed in
`offline/populate.lua`. C# needs `dotnet-sdk-10.0` and Rust needs its toolchain.

## Omarchy theme integration

`omarchy theme set <name>` themes the terminal, bar, browser and editor together.
This config follows it: there is no colorscheme hardcoded anywhere, and a theme
switch is picked up by running Neovim instances without a restart.

On an Omarchy machine, install the hook that pushes the switch into Neovim:

```bash
omarchy hook install theme-set ~/.config/nvim/omarchy/neovim-theme
```

`omarchy hook install` *copies* the script into
`~/.config/omarchy/hooks/theme-set.d/`, so re-run that command after changing it.

Off Omarchy, nothing needs uninstalling. `lua/omarchy/theme.lua` finds no theme
file, leaves the colorscheme alone, and the rest of the config loads normally.

### How it works

| Piece | Role |
|---|---|
| `lua/omarchy/theme.lua` | Reads the theme Omarchy has applied and applies it here |
| `lua/plugins/omarchy-theme.lua` | Hands the theme's plugin to lazy; defines `:OmarchyThemeReload` |
| `lua/plugins/omarchy-all-themes.lua` | Declares every Omarchy colorscheme so a switch never waits on a clone |
| `plugin/omarchy-transparency.lua` | Clears backgrounds so the terminal shows through |
| `omarchy/neovim-theme` | Sends `:OmarchyThemeReload` to each running instance |

Omarchy generates a lazy.nvim spec per theme at
`~/.local/state/omarchy/current/theme/neovim.lua`, but writes the colorscheme
name into a `LazyVim/LazyVim` entry, since its own integration assumes LazyVim.
This config has no LazyVim, so `lua/omarchy/theme.lua` strips that entry out —
returning the spec unchanged would make lazy clone and load the whole
distribution — and keeps the colorscheme name separately.

Two things it has to get right:

- Omarchy 4 generates most themes from a single plugin (`aether`) with a
  different palette in `opts`, so switching themes often does not change *which*
  plugin is loaded. lazy skips `setup()` for an already-loaded plugin, so the
  plugin's Lua modules are dropped and the plugin force-reloaded — otherwise the
  previous theme's palette is replayed from cache.
- `background` is reset to `dark` before applying, so a light theme cannot leave
  it stuck on `light` for the next switch.

The reload is pushed in by the hook rather than polled for: lazy's change
detection only stats the spec modules under `lua/plugins/`, never the Omarchy
state directory, so it would not notice the theme changing on its own.
