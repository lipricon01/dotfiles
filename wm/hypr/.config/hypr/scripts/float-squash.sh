#!/usr/bin/env bash
# Toggle float on the active window; when floating, squash to 75%x90% and center.

exec python3 - <<'PY'
import json
import subprocess

win = json.loads(subprocess.check_output(["hyprctl", "activewindow", "-j"]))
addr = win.get("address")
if not addr:
    raise SystemExit(0)

if win.get("floating"):
    subprocess.run(["hyprctl", "dispatch", "hl.dsp.window.float({ action = 'toggle' })"], check=False)
    raise SystemExit(0)

mons = json.loads(subprocess.check_output(["hyprctl", "monitors", "-j"]))
mon = next((m for m in mons if m.get("focused")), mons[0])
scale = mon.get("scale") or 1
cls = (win.get("class") or "").lower()
is_big = cls == "helium" or "unity-editor" in cls or cls == "unity"
rw, rh = (0.75, 0.90) if is_big else (0.55, 0.82)
w = int((mon["width"] / scale) * rw)
h = int((mon["height"] / scale) * rh)

target = f"address:{addr}"
for cmd in (
    f"hl.dsp.window.float({{ window = '{target}', action = 'set' }})",
    f"hl.dsp.window.resize({{ window = '{target}', x = {w}, y = {h}, exact = true }})",
    f"hl.dsp.window.center({{ window = '{target}' }})",
):
    subprocess.run(["hyprctl", "dispatch", cmd], check=False)
PY
