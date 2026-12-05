#!/usr/bin/env bash
set -euo pipefail

OSD_FILE="/tmp/hypr-osd"
QML_PATH="$HOME/.config/hypr/scripts/keyboard-osd.qml"

ensure_daemon() {
  if ! pgrep -f '/scripts/keyboard-osd\.qml' >/dev/null 2>&1; then
    qs -p "$QML_PATH" >/dev/null 2>&1 &
  fi
}

emit_json() {
  ensure_daemon
  printf '%s\n' "$1" > "$OSD_FILE"
}

ts() { date +%s%N; }

case "${1:-}" in
  vol-up)
    wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+
    ;;
  vol-down)
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
    ;;
  vol-mute)
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
    ;;
  mic-mute)
    wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle
    out=$(wpctl get-volume @DEFAULT_AUDIO_SOURCE@)
    if [[ "$out" == *"[MUTED]"* ]]; then
      emit_json "{\"kind\":\"status\",\"icon\":\"󰍭\",\"label\":\"Mic Muted\",\"accent\":true,\"ts\":$(ts)}"
    else
      emit_json "{\"kind\":\"status\",\"icon\":\"󰍬\",\"label\":\"Mic Active\",\"accent\":false,\"ts\":$(ts)}"
    fi
    exit 0
    ;;
  bri-up|bri-down)
    if compgen -G "/sys/class/backlight/*" >/dev/null; then
      [[ "$1" == "bri-up" ]] && brightnessctl -e4 -n2 set 5%+ >/dev/null || brightnessctl -e4 -n2 set 5%- >/dev/null
      pct=$(brightnessctl -m | awk -F, '{gsub(/%/, "", $4); print $4}')
    else
      arg=$([[ "$1" == "bri-up" ]] && echo "up" || echo "down")
      pct=$("$HOME/.config/waybar/scripts/brightness.sh" "$arg" | sed -n 's/.*"percentage":\([0-9]*\).*/\1/p')
      pkill -RTMIN+8 waybar 2>/dev/null || true
    fi
    val=$(awk -v p="${pct:-0}" 'BEGIN { printf "%.2f", p / 100.0 }')
    emit_json "{\"kind\":\"dots\",\"icon\":\"󰃠\",\"value\":$val,\"accent\":false,\"ts\":$(ts)}"
    exit 0
    ;;
  caps-lock)
    state=""
    for p in /sys/class/leds/*::capslock; do
      [ -e "$p" ] || continue
      name=$(cat "$p/device/name" 2>/dev/null || true)
      case "${name,,}" in
        *mouse*|*g502*|*receiver*) continue ;;
      esac
      state=$(cat "$p/brightness" 2>/dev/null || echo "")
      break
    done
    if [[ "$state" == "1" ]]; then
      emit_json "{\"kind\":\"status\",\"icon\":\"󰪛\",\"label\":\"Caps Lock ON\",\"accent\":true,\"ts\":$(ts)}"
    else
      emit_json "{\"kind\":\"status\",\"icon\":\"󰪛\",\"label\":\"Caps Lock OFF\",\"accent\":false,\"ts\":$(ts)}"
    fi
    exit 0
    ;;
esac

if [[ "${1:-}" == vol-* ]]; then
  out=$(wpctl get-volume @DEFAULT_AUDIO_SINK@)
  vol=$(awk '{printf "%.2f", $2}' <<< "$out")
  if [[ "$out" == *"[MUTED]"* ]]; then
    emit_json "{\"kind\":\"dots\",\"icon\":\"󰖁\",\"value\":$vol,\"accent\":true,\"ts\":$(ts)}"
  else
    emit_json "{\"kind\":\"dots\",\"icon\":\"󰕾\",\"value\":$vol,\"accent\":false,\"ts\":$(ts)}"
  fi
  if [[ "${1:-}" == vol-up || "${1:-}" == vol-down ]]; then
    pkill -f "[p]w-play.*button-pressed" 2>/dev/null || true
    pw-play --volume 0.35 /usr/share/sounds/ocean/stereo/button-pressed.oga >/dev/null 2>&1 &
  fi
fi
