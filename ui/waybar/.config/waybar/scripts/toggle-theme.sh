#!/usr/bin/env bash
set -euo pipefail

THEME_FILE="$HOME/.config/waybar/theme.css"

if grep -q 'dark-wallpaper' "$THEME_FILE" 2>/dev/null; then
  cat > "$THEME_FILE" <<'EOF'
/* light-wallpaper (dark text) */
@define-color foreground #161821;
@define-color background transparent;
EOF
else
  cat > "$THEME_FILE" <<'EOF'
/* dark-wallpaper (white text) */
@define-color foreground #f2effa;
@define-color background transparent;
EOF
fi

pkill -SIGUSR2 -x waybar || true
