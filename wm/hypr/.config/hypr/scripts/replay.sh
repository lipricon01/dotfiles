#!/usr/bin/env bash
# ShadowPlay-style 5-minute rolling replay buffer using gpu-screen-recorder.
# Usage: replay.sh      -> desktop audio only (start if stopped, save last 5 min if running)
#        replay.sh mic  -> desktop audio + mic (start if stopped, save last 5 min if running)
#        replay.sh auto -> start desktop-audio buffer only if not already running (for gamemode)
#        replay.sh stop -> stop replay buffer

MODE="${1:-nomic}"
MODE_FILE="/tmp/gsr-replay.mode"
OUT_DIR="$HOME/Videos/Replays"
mkdir -p "$OUT_DIR"

if [ "$MODE" = "stop" ]; then
  if pgrep -f '^gpu-screen-recorder' > /dev/null; then
    pkill -INT -f '^gpu-screen-recorder'
    rm -f "$MODE_FILE"
  fi
  exit 0
fi

if [ "$MODE" = "auto" ]; then
  pgrep -f '^gpu-screen-recorder' > /dev/null && exit 0
  MODE="nomic"
fi

if pgrep -f '^gpu-screen-recorder' > /dev/null; then
  CUR_MODE=$(cat "$MODE_FILE" 2>/dev/null || echo "")
  if [ "$CUR_MODE" = "$MODE" ]; then
    pkill -USR1 -f '^gpu-screen-recorder'
    notify-send "Replay Buffer" "Saved last 3 minutes to $OUT_DIR"
    exit 0
  fi
  # Switching between mic / nomic mode
  pkill -INT -f '^gpu-screen-recorder'
  sleep 0.5
fi

AUDIO=(-a "default_output")
LABEL="desktop audio"
if [ "$MODE" = "mic" ]; then
  AUDIO+=(-a "default_input")
  LABEL="desktop audio + mic"
fi

echo "$MODE" > "$MODE_FILE"
exec gpu-screen-recorder -w screen -f 60 -c mp4 -r 180 "${AUDIO[@]}" -o "$OUT_DIR"
