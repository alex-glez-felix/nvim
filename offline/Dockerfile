# Assembles the offline bundle on the same Ubuntu release it will run on, so
# every native binary and tree-sitter parser matches its glibc.
FROM ubuntu:24.04

ARG NVIM_VERSION=v0.12.6
ENV DEBIAN_FRONTEND=noninteractive DOTNET_CLI_TELEMETRY_OPTOUT=1

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git build-essential unzip xz-utils jq dotnet-sdk-10.0

RUN useradd -m -s /bin/bash builder && mkdir /bundle && chown builder /bundle
USER builder
WORKDIR /bundle

# Neovim, Node (language servers need >= 22, Ubuntu ships 18) and CLI tools.
RUN set -eux; mkdir -p opt/bin opt/nvim opt/node fonts /tmp/t; \
    gh() { curl -fsSL "https://github.com/$1/releases/latest/download/$2"; }; \
    tag() { curl -fsSLI -o /dev/null -w '%{url_effective}' "https://github.com/$1/releases/latest" | sed 's|.*/||'; }; \
    curl -fsSL "https://github.com/neovim/neovim/releases/download/$NVIM_VERSION/nvim-linux-x86_64.tar.gz" | tar xz -C opt/nvim --strip-components=1; \
    node=$(curl -fsSL https://nodejs.org/dist/latest-v24.x/SHASUMS256.txt | grep -o 'node-v[0-9.]*-linux-x64.tar.xz'); \
    curl -fsSL "https://nodejs.org/dist/latest-v24.x/$node" | tar xJ -C opt/node --strip-components=1; \
    v=$(tag BurntSushi/ripgrep); gh BurntSushi/ripgrep "ripgrep-$v-x86_64-unknown-linux-musl.tar.gz" | tar xz -C /tmp/t; \
    v=$(tag sharkdp/fd); gh sharkdp/fd "fd-$v-x86_64-unknown-linux-musl.tar.gz" | tar xz -C /tmp/t; \
    v=$(tag jesseduffield/lazygit); gh jesseduffield/lazygit "lazygit_${v#v}_linux_x86_64.tar.gz" | tar xz -C /tmp/t; \
    gh oven-sh/bun bun-linux-x64-baseline.zip > /tmp/t/bun.zip; unzip -q /tmp/t/bun.zip -d /tmp/t; \
    gh tree-sitter/tree-sitter tree-sitter-cli-linux-x64.zip > /tmp/t/ts.zip; unzip -q /tmp/t/ts.zip -d /tmp/t; \
    find /tmp/t -type f \( -name rg -o -name fd -o -name lazygit -o -name bun \) -exec install -m755 {} opt/bin/ \; ; \
    mkdir -p "$HOME/.local/bin"; find /tmp/t -type f -name tree-sitter -exec install -m755 {} "$HOME/.local/bin/" \; ; \
    gh ryanoasis/nerd-fonts JetBrainsMono.tar.xz | tar xJ -C fonts --wildcards 'JetBrainsMonoNerdFont-Regular.ttf' 'JetBrainsMonoNerdFont-Bold.ttf' 'JetBrainsMonoNerdFont-Italic.ttf' 'JetBrainsMonoNerdFont-BoldItalic.ttf'; \
    rm -rf /tmp/t; ls opt/bin

ENV PATH=/home/builder/.local/bin:/bundle/opt/nvim/bin:/bundle/opt/node/bin:/bundle/opt/bin:/usr/local/bin:/usr/bin:/bin

# The config itself (a git clone made by build.sh), then everything it downloads.
COPY --chown=builder config /home/builder/.config/nvim
COPY --chown=builder populate.lua /tmp/populate.lua
RUN nvim --headless "+Lazy! restore" +qa && nvim --headless -c "luafile /tmp/populate.lua"

RUN set -eux; cp -a "$HOME/.config/nvim" config; cp -a "$HOME/.local/share/nvim" data; \
    rm -rf data/mason/staging data/lazy/*/.git/logs; \
    test -f data/lazy/blink.cmp/target/release/libblink_cmp_fuzzy.so; \
    ls data/lazy/codediff.nvim/libvscode_diff*.so data/lazy/codediff.nvim/codediff-watcher_*
COPY --chown=builder install.sh /bundle/install.sh
