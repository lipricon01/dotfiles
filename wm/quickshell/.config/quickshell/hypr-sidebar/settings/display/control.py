#!/usr/bin/env python3
"""Hyprland display settings status bridge for Settings.Window."""
import json
import subprocess
import sys


def status():
    raw = subprocess.check_output(["hyprctl", "-j", "monitors"], text=True, timeout=5)
    raw_monitors = json.loads(raw)
    monitors = []
    primary = ""
    for m in raw_monitors:
        name = m.get("name", "")
        if m.get("focused") and not primary:
            primary = name
        w = int(m.get("width", 0))
        h = int(m.get("height", 0))
        hz = float(m.get("refreshRate", 60.0))
        scale = float(m.get("scale", 1.0))
        mode = f"{w}x{h}@{hz:.3f}"
        monitors.append({
            "name": name,
            "label": f"{name} ({w}×{h} @ {hz:.0f}Hz)",
            "model": m.get("description", name),
            "mode": mode,
            "modes": [{"id": mode, "label": f"{w} × {h} ({hz:.0f} Hz)", "width": w, "height": h, "refresh": hz}],
            "scale": scale,
            "scales": [0.5, 0.75, 1, 1.25, 1.5, 1.75, 2],
            "transform": "Normal",
            "x": int(m.get("x", 0)),
            "y": int(m.get("y", 0)),
            "width": w / scale if scale else w,
            "height": h / scale if scale else h,
            "primary": bool(m.get("focused")),
        })
    if not primary and monitors:
        primary = monitors[0]["name"]
    return {"monitors": monitors, "geometry": monitors, "primary": primary, "error": ""}


if __name__ == "__main__":
    try:
        action = sys.argv[1] if len(sys.argv) > 1 else "status"
        if action == "status":
            print(json.dumps(status()))
        else:
            res = status()
            res["error"] = "Edit monitor settings in ~/.config/hypr/hosts/*.lua"
            print(json.dumps(res))
    except Exception as exc:
        print(json.dumps({"error": str(exc)}))
        sys.exit(1)
