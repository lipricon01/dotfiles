#!/usr/bin/env python3
import json
import os
import re
import subprocess
import sys
from pathlib import Path

HYPR_LUA = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "hypr/hyprland.lua"

KEY_LABELS = {
    "Return": "Enter",
    "bracketleft": "[",
    "bracketright": "]",
    "semicolon": ";",
    "apostrophe": "'",
    "SLASH": "/",
    "Escape": "Esc",
    "left": "←",
    "right": "→",
    "up": "↑",
    "down": "↓",
    "Caps_Lock": "CapsLock",
    "XF86AudioRaiseVolume": "Vol+",
    "XF86AudioLowerVolume": "Vol−",
    "XF86AudioMute": "Mute",
    "XF86AudioMicMute": "MicMute",
    "XF86MonBrightnessUp": "Bri+",
    "XF86MonBrightnessDown": "Bri−",
    "XF86AudioNext": "Next",
    "XF86AudioPrev": "Prev",
    "XF86AudioPlay": "Play",
    "XF86AudioPause": "Pause",
}

LUA_KEY_FROM_QT = {
    "Enter": "Return",
    "Return": "Return",
    "Esc": "Escape",
    "Escape": "Escape",
    "[": "bracketleft",
    "]": "bracketright",
    ";": "semicolon",
    "'": "apostrophe",
    "/": "SLASH",
    "←": "left",
    "→": "right",
    "↑": "up",
    "↓": "down",
    "Space": "space",
    "Tab": "Tab",
    "Backtab": "Tab",
}

MOD_DISPLAY = {"SUPER": "Super", "MAINMOD": "Super", "SHIFT": "Shift", "CTRL": "Ctrl", "CONTROL": "Ctrl", "ALT": "Alt"}
MOD_LUA = {"Super": "mainMod", "Ctrl": "CTRL", "Shift": "SHIFT", "Alt": "ALT"}

BIND_RE = re.compile(
    r'^(\s*(?:local\s+\w+\s*=\s*)?hl\.bind\()(.+?)(,\s*(?:hl\.dsp\.|function\().*)$'
)


def parse_expr_to_keys(expr: str):
    expr = expr.strip()
    uses_main = "mainMod" in expr
    # Extract quoted parts
    parts = re.findall(r'"([^"]*)"', expr)
    raw_tokens = []
    if uses_main:
        raw_tokens.append("Super")
    for p in parts:
        for tok in p.split("+"):
            t = tok.strip()
            if t:
                raw_tokens.append(t)
    keys = []
    for t in raw_tokens:
        up = t.upper()
        if up in MOD_DISPLAY:
            lbl = MOD_DISPLAY[up]
            if lbl not in keys:
                keys.append(lbl)
        else:
            keys.append(KEY_LABELS.get(t, t.upper() if len(t) == 1 else t))
    return keys


def human_label(rhs: str):
    rules = [
        ("terminal .. \" --class=com.ghostty.float\"", ("Applications", "Floating terminal (Ghostty)")),
        ("exec_cmd(terminal)", ("Applications", "Terminal (Ghostty)")),
        ("exec_cmd(fileManager)", ("Applications", "File manager (Nautilus)")),
        ("exec_cmd(\"helium-browser\")", ("Applications", "Browser (Helium)")),
        ("vicinae cmd launch system:browse-apps", ("Applications", "Browse apps (Vicinae)")),
        ("vicinae cmd launch wm:switch-windows", ("Applications", "Switch windows (Vicinae)")),
        ("vicinae cmd launch clipboard:history", ("Applications", "Clipboard history (Vicinae)")),
        ("open keybinds", ("Applications", "Keybinds overlay")),
        ("sidebar toggle", ("Applications", "Toggle sidebar")),
        ("keybinds.txt", ("Applications", "Keybinds overlay")),
        ("hyprlock", ("Session", "Lock screen")),
        ("dsp.exit()", ("Session", "Quit Hyprland")),
        ("settings toggle", ("Session", "System / Power menu")),
        ("wallpaper.sh --pick", ("Applications", "Pick wallpaper")),
        ("grim - | satty", ("Capture", "Screenshot (full)")),
        ("slurp", ("Capture", "Screenshot (region)")),
        ("screenrecord.sh audio", ("Capture", "Record screen (with audio)")),
        ("screenrecord.sh", ("Capture", "Record screen (no audio)")),
        ("replay.sh mic", ("Capture", "Save 3m replay (audio + mic)")),
        ("replay.sh", ("Capture", "Save 3m replay (desktop audio)")),
        ("wl-kbptr -o", ("Utilities", "Keyboard mouse (smart detect)")),
        ("wl-kbptr", ("Utilities", "Keyboard mouse (grid)")),
        ("float-squash.sh", ("Windows & Layout", "Toggle float (centered squash)")),
        ("window.close()", ("Windows & Layout", "Close window")),
        ("mode = \"maximized\"", ("Windows & Layout", "Maximize window (keep bar)")),
        ("mode = \"fullscreen\"", ("Windows & Layout", "True fullscreen")),
        ("window.pseudo()", ("Windows & Layout", "Pseudo-tile window")),
        ("togglesplit", ("Windows & Layout", "Toggle split (side/top)")),
        ("swapsplit", ("Windows & Layout", "Swap split sides")),
        ("x = -20", ("Windows & Layout", "Resize window narrower")),
        ("x = 20", ("Windows & Layout", "Resize window wider")),
        ("y = 20", ("Windows & Layout", "Resize window taller")),
        ("y = -20", ("Windows & Layout", "Resize window shorter")),
        ("direction = \"left\"", ("Focus & Move", "Focus left")),
        ("direction = \"right\"", ("Focus & Move", "Focus right")),
        ("direction = \"up\"", ("Focus & Move", "Focus up")),
        ("direction = \"down\"", ("Focus & Move", "Focus down")),
        ("direction = \"l\"", ("Focus & Move", "Focus left (Vim)")),
        ("direction = \"r\"", ("Focus & Move", "Focus right (Vim)")),
        ("direction = \"u\"", ("Focus & Move", "Focus up (Vim)")),
        ("direction = \"d\"", ("Focus & Move", "Focus down (Vim)")),
        ("toggle_special(\"magic\")", ("Workspaces", "Toggle magic workspace")),
        ("workspace = \"special:magic\"", ("Workspaces", "Send to magic workspace")),
        ("toggle_special(\"extra\")", ("Workspaces", "Toggle extra workspace")),
        ("workspace = \"special:extra\"", ("Workspaces", "Send to extra workspace")),
        ("workspace = \"e+1\"", ("Workspaces", "Next workspace")),
        ("workspace = \"e-1\"", ("Workspaces", "Previous workspace")),
        ("ALT + Tab", ("Workspaces", "Cycle windows forward")),
        ("osd.sh vol-up", ("Media & Keys", "Volume up")),
        ("osd.sh vol-down", ("Media & Keys", "Volume down")),
        ("osd.sh vol-mute", ("Media & Keys", "Mute audio")),
        ("osd.sh mic-mute", ("Media & Keys", "Mute microphone")),
        ("osd.sh bri-up", ("Media & Keys", "Brightness up")),
        ("osd.sh bri-down", ("Media & Keys", "Brightness down")),
        ("osd.sh caps-lock", ("Media & Keys", "Caps Lock OSD")),
        ("ipc call media next", ("Media & Keys", "Next track")),
        ("ipc call media previous", ("Media & Keys", "Previous track")),
        ("ipc call media playPause", ("Media & Keys", "Play / Pause")),
    ]
    for needle, res in rules:
        if needle in rhs:
            return res
    if "window.move" in rhs:
        if '"l"' in rhs: return ("Focus & Move", "Move window left")
        if '"r"' in rhs: return ("Focus & Move", "Move window right")
        if '"u"' in rhs: return ("Focus & Move", "Move window up")
        if '"d"' in rhs: return ("Focus & Move", "Move window down")
    return ("Other", rhs.strip()[:48])


def load_binds():
    lines = HYPR_LUA.resolve().read_text().splitlines()
    binds = []
    for idx, line in enumerate(lines, start=1):
        m = BIND_RE.match(line)
        if not m:
            continue
        expr, rhs = m.group(2), m.group(3)
        if "mouse:" in expr or "mouse_down" in expr or "mouse_up" in expr or ".. key" in expr:
            continue
        keys = parse_expr_to_keys(expr)
        if not keys:
            continue
        section, label = human_label(expr + " " + rhs)
        if "ALT + SHIFT + Tab" in expr:
            section, label = ("Workspaces", "Cycle windows backward")
        elif "ALT + Tab" in expr:
            section, label = ("Workspaces", "Cycle windows forward")
        elif "window.move" in rhs:
            section, label = human_label(rhs)
        binds.append({
            "line": idx,
            "section": section,
            "label": label,
            "keys": keys,
            "combo": " + ".join(keys),
            "editable": not keys[-1].startswith(("Vol", "Bri", "Mute", "MicMute", "Next", "Prev", "Play", "Pause", "CapsLock")),
        })
    return binds


def build_lua_expr(keys):
    mods = [k for k in keys[:-1] if k in MOD_LUA]
    main_key = LUA_KEY_FROM_QT.get(keys[-1], keys[-1])
    if "Super" in mods:
        rest = [MOD_LUA[m] for m in mods if m != "Super"] + [main_key]
        return 'mainMod .. " + ' + " + ".join(rest) + '"'
    rest = [MOD_LUA[m] for m in mods] + [main_key]
    return '"' + " + ".join(rest) + '"'


def set_bind(target_line: int, keys: list[str]):
    target_path = HYPR_LUA.resolve()
    lines = target_path.read_text().splitlines()
    if target_line < 1 or target_line > len(lines):
        return {"error": "Invalid bind line"}

    new_combo = " + ".join(keys)
    for b in load_binds():
        if b["line"] != target_line and b["combo"] == new_combo:
            return {"conflict": b["label"]}

    m = BIND_RE.match(lines[target_line - 1])
    if not m:
        return {"error": "Could not match hl.bind on that line"}

    new_expr = build_lua_expr(keys)
    lines[target_line - 1] = f"{m.group(1)}{new_expr}{m.group(3)}"
    target_path.write_text("\n".join(lines) + "\n")
    subprocess.run(["hyprctl", "reload"], check=False, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return {"binds": load_binds()}


def main():
    cmd = sys.argv[1] if len(sys.argv) > 1 else "load"
    if cmd == "load":
        print(json.dumps({"binds": load_binds()}))
    elif cmd == "set" and len(sys.argv) >= 4:
        line_no = int(sys.argv[2])
        keys = [k for k in sys.argv[3].split(",") if k]
        print(json.dumps(set_bind(line_no, keys)))
    else:
        print(json.dumps({"error": "Invalid arguments"}))


if __name__ == "__main__":
    main()
