#!/bin/bash
# Builds nvim-offline-ubuntu24.04-<date>.tar.gz with the committed config.
# Usage: offline/build.sh [output directory]     (needs docker and internet)
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
out=$(realpath "${1:-$PWD}")
name=nvim-offline-ubuntu24.04-$(date +%Y%m%d)
ctx=$(mktemp -d)
trap 'rm -rf "$ctx"' EXIT

git clone -q --no-hardlinks "$here/.." "$ctx/config"
git -C "$ctx/config" remote set-url origin "$(git -C "$here" remote get-url origin)"
cp "$here"/{Dockerfile,populate.lua,install.sh} "$ctx/"

# --no-cache: otherwise a rebuild would reuse old plugin and tool downloads.
docker build --no-cache --platform linux/amd64 -t nvim-offline-build "$ctx"
docker run --rm nvim-offline-build tar c -C / --transform "s|^bundle|$name|" bundle | gzip -6 > "$out/$name.tar.gz"
echo "$out/$name.tar.gz ($(du -h "$out/$name.tar.gz" | cut -f1))"
