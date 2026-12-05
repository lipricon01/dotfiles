#!/usr/bin/env bash
# Toggle screen recording: first call starts (region select), second call stops.
# Usage: screenrecord.sh        -> video only
#        screenrecord.sh audio  -> video + desktop audio

STATE_FILE="/tmp/last-screenrecord"

if pgrep -x wf-recorder > /dev/null; then
  pkill -INT -x wf-recorder
  VIDEO=$(cat "$STATE_FILE" 2>/dev/null || echo "$HOME/Videos")
  (
    action=$(notify-send -i video-x-generic "Screen Recording" "Saved: $(basename "$VIDEO")" \
      --action="default=Open in Files" --action="open=Show in Files")
    if [[ "$action" == "default" || "$action" == "open" ]]; then
      nautilus --select "$VIDEO" >/dev/null 2>&1 &
    fi
  ) >/dev/null 2>&1 &
  exit 0
fi

VIDEO="$HOME/Videos/recording_$(date +%Y%m%d_%H%M%S).mp4"
GEOM=$(slurp)
if [ -z "$GEOM" ]; then
  notify-send "Screen Recording" "Cancelled"
  exit 1
fi

AUDIO=()
if [ "$1" = "audio" ]; then
  AUDIO=(-a"$(pactl get-default-sink).monitor")
fi

printf '%s\n' "$VIDEO" > "$STATE_FILE"
notify-send -i video-x-generic "Screen Recording" "Started: $(basename "$VIDEO")"
exec wf-recorder -g "$GEOM" -f "$VIDEO" "${AUDIO[@]}"
