#!/usr/bin/env bash
set -euo pipefail

STEP=5
BUS_CACHE="/tmp/waybar-ddc-bus"
LOCK_FILE="/tmp/waybar-ddc.lock"

pick_icon() {
  local pct="$1"
  if   (( pct < 25 )); then echo "󰃞"
  elif (( pct < 50 )); then echo "󰃝"
  elif (( pct < 75 )); then echo "󰃟"
  else echo "󰃠"
  fi
}

emit_json() {
  local pct="$1"
  local icon
  icon="$(pick_icon "$pct")"
  printf '{"text":"%s","tooltip":"Brightness: %d%%","percentage":%d}\n' "$icon" "$pct" "$pct"
}

if compgen -G "/sys/class/backlight/*" >/dev/null; then
  case "${1:-get}" in
    up)   brightnessctl -e4 -n2 set "${STEP}%+" >/dev/null ;;
    down) brightnessctl -e4 -n2 set "${STEP}%-" >/dev/null ;;
  esac
  pct=$(brightnessctl -m | awk -F, '{gsub(/%/, "", $4); print $4}')
  emit_json "${pct:-0}"
  exit 0
fi

get_bus() {
  if [[ -s "$BUS_CACHE" ]]; then
    cat "$BUS_CACHE"
    return
  fi
  local bus
  bus=$(ddcutil detect --brief --skip-ddc-checks 2>/dev/null | awk '/I2C bus:/ {sub(/.*i2c-/, "", $NF); print $NF; exit}')
  if [[ -n "$bus" ]]; then
    printf '%s\n' "$bus" >"$BUS_CACHE"
    echo "$bus"
  fi
}

exec 9>"$LOCK_FILE"
flock 9

bus="$(get_bus || true)"
if [[ -z "$bus" ]]; then
  printf '{"text":"󰃞","tooltip":"Brightness unavailable","percentage":0}\n'
  exit 0
fi

read_ddc() {
  ddcutil -b "$bus" getvcp 10 --brief --skip-ddc-checks 2>/dev/null | awk '/VCP 10 C/ {print $4; exit}'
}

pct="$(read_ddc || true)"
if [[ -z "$pct" ]]; then
  rm -f "$BUS_CACHE"
  exit 0
fi

case "${1:-get}" in
  up)
    pct=$(( pct + STEP ))
    (( pct > 100 )) && pct=100
    ddcutil -b "$bus" --noverify --enable-dynamic-sleep --sleep-multiplier=0.05 setvcp 10 "$pct" >/dev/null 2>&1 || true
    ;;
  down)
    pct=$(( pct - STEP ))
    (( pct < 1 )) && pct=1
    ddcutil -b "$bus" --noverify --enable-dynamic-sleep --sleep-multiplier=0.05 setvcp 10 "$pct" >/dev/null 2>&1 || true
    ;;
esac

emit_json "$pct"
