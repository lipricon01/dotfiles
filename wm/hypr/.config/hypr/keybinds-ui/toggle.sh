#!/usr/bin/env bash
pkill -f 'qs -p .*keybinds-ui' && exit 0
exec qs -p "$HOME/.config/hypr/keybinds-ui"
