#!/usr/bin/env bash
set -euo pipefail

DEST="$HOME/.local/lib/hyprland/plugins/scrolloverview.so"
SRC="/tmp/hyprland-scroll-overview"

rm -rf "$SRC"
git clone --depth 1 https://github.com/yayuuu/hyprland-scroll-overview "$SRC"
make -C "$SRC" -j"$(nproc)" all
mkdir -p "$(dirname "$DEST")"
cp "$SRC/scrolloverview.so" "$DEST"
rm -rf "$SRC"

hyprctl plugin unload "$DEST" 2>/dev/null || true
hyprctl plugin load "$DEST"
hyprctl reload
