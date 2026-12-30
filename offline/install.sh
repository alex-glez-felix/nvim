#!/bin/bash
# Installs the offline Neovim bundle for the current user. No root, no network.
# Re-running it (with a newer bundle) updates; what was there is kept as *.bak-<date>.
set -euo pipefail

src=$(cd "$(dirname "$0")" && pwd)
built_home=/home/builder
opt="$HOME/.local/opt/nvim-offline"
config="$HOME/.config/nvim"
data="$HOME/.local/share/nvim"
stamp=$(date +%Y%m%d-%H%M%S)

[[ $(uname -m) == x86_64 ]] || { echo "This bundle is for x86_64, not $(uname -m)." >&2; exit 1; }
if [[ -n ${XDG_CONFIG_HOME:-} && $XDG_CONFIG_HOME != "$HOME/.config" ]] || [[ -n ${XDG_DATA_HOME:-} && $XDG_DATA_HOME != "$HOME/.local/share" ]]; then
    echo "Custom XDG_CONFIG_HOME / XDG_DATA_HOME is not supported." >&2; exit 1
fi
if pgrep -u "$(id -u)" -x nvim >/dev/null 2>&1; then
    echo "Close Neovim first." >&2; exit 1
fi

echo "Copying files..."
mkdir -p "$HOME/.local/opt" "$HOME/.local/bin" "$HOME/.config" "$HOME/.local/share/fonts"
for dir in "$config" "$data"; do
    if [[ -e $dir || -L $dir ]]; then mv "$dir" "$dir.bak-$stamp"; echo "  previous $dir -> $dir.bak-$stamp"; fi
done
rm -rf "$opt"
cp -a "$src/opt" "$opt"
cp -a "$src/config" "$config"
cp -a "$src/data" "$data"
cp "$src"/fonts/*.ttf "$HOME/.local/share/fonts/"
touch "$data/offline" # read by init.lua: turns off every download

echo "Adjusting paths..."
# Symlinks and text files that point at the home directory of the build machine.
find "$data" -type l -lname "$built_home/*" -print0 | while IFS= read -r -d '' link; do
    ln -sfn "$HOME/$(readlink "$link" | sed "s|^$built_home/||")" "$link"
done
{ grep -rlIZ --exclude-dir=.git "$built_home/" "$data/mason" "$data/site" || true; } | xargs -0r sed -i "s|$built_home/|$HOME/|g"
# npm language servers use the bundled Node, whatever version the system has.
find "$data/mason/bin" -type l -print0 | while IFS= read -r -d '' bin; do
    target=$(readlink -f "$bin")
    if head -c 64 "$target" | head -n1 | grep -qa '^#!/usr/bin/env node'; then
        sed -i "1s|.*|#!$opt/node/bin/node|" "$target"
    fi
done

# Tools go at the end of PATH, so versions already on the system win.
cat > "$HOME/.local/bin/nvim" <<WRAPPER
#!/bin/sh
PATH="\$PATH:$opt/bin" exec "$opt/nvim/bin/nvim" "\$@"
WRAPPER
chmod +x "$HOME/.local/bin/nvim"
command -v fc-cache >/dev/null && fc-cache -f "$HOME/.local/share/fonts" || true

echo
echo "Done: $("$HOME/.local/bin/nvim" --version | head -1)"
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "- Add ~/.local/bin to PATH (Ubuntu does it at the next login)." ;; esac
command -v git >/dev/null || echo "- Missing git:  sudo apt install git"
command -v dotnet >/dev/null && dotnet --list-sdks | grep -q '^1[0-9]\.' || echo "- For C#:       sudo apt install dotnet-sdk-10.0"
command -v rustfmt >/dev/null || echo "- For Rust:     install the toolchain (rustfmt, cargo)"
command -v xclip >/dev/null || command -v wl-copy >/dev/null || echo "- For the system clipboard: sudo apt install wl-clipboard   (or xclip on X11)"
echo "- Set your terminal font to 'JetBrainsMono Nerd Font' to see the icons."
