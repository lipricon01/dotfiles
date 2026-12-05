#!/usr/bin/env bash
set -euo pipefail

WALL_DIR="$HOME/Pictures/Wallpapers"
CACHE="$HOME/.cache/hypr-wallpaper"
DEFAULT_WALL="$WALL_DIR/wallpaper.jpg"

find_walls() {
  find "$WALL_DIR" -maxdepth 2 -type f \
    \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.jxl" \) \
    | sort
}

apply_wall() {
  local pick="$1"
  [[ -f "$pick" ]] || return 1
  mkdir -p "$(dirname "$CACHE")"
  printf '%s\n' "$pick" > "$CACHE"

  if command -v awww >/dev/null 2>&1; then
    pgrep -x awww-daemon >/dev/null 2>&1 || { awww-daemon >/dev/null 2>&1 & sleep 0.3; }
    awww img "$pick" \
      --transition-type fade \
      --transition-duration 0.5 \
      --transition-fps 165
  else
    pgrep -x hyprpaper >/dev/null 2>&1 || { hyprpaper >/dev/null 2>&1 & sleep 0.3; }
    while IFS= read -r mon; do
      [[ -z "$mon" ]] && continue
      hyprctl hyprpaper wallpaper "$mon,$pick" >/dev/null
    done < <(hyprctl monitors | awk '/^Monitor/ {print $2}')
  fi
}

case "${1:-}" in
  --restore)
    if [[ -s "$CACHE" && -f "$(cat "$CACHE")" ]]; then
      apply_wall "$(cat "$CACHE")"
    elif [[ -f "$DEFAULT_WALL" ]]; then
      apply_wall "$DEFAULT_WALL"
    fi
    ;;
  --pick)
    mapfile -t walls < <(find_walls)
    (( ${#walls[@]} > 0 )) || exit 0
    choice=$(printf '%s\n' "${walls[@]#$WALL_DIR/}" | vicinae dmenu -n 'Wallpaper' -p 'Pick wallpaper...' -s 'Wallpapers ({count})') || exit 0
    [[ -n "$choice" ]] && apply_wall "$WALL_DIR/$choice"
    ;;
  "")
    mapfile -t walls < <(find_walls)
    (( ${#walls[@]} > 0 )) || exit 0
    apply_wall "${walls[RANDOM % ${#walls[@]}]}"
    ;;
  *)
    apply_wall "$1"
    ;;
esac
