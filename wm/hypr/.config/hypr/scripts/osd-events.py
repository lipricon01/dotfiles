#!/usr/bin/env python3
"""Listen to Hyprland IPC socket2 for keyboard layout changes and show SwayOSD."""

import os
import socket
import subprocess

MAP = {
    "English (US)": "EN",
    "Russian": "RU",
}


import time

STATE_FILE = "/tmp/hypr-kbd-layout"
QML_PATH = os.path.expanduser("~/.config/hypr/scripts/keyboard-osd.qml")


def ensure_osd_daemon() -> None:
    if subprocess.run(["pgrep", "-f", "keyboard-osd.qml"], stdout=subprocess.DEVNULL).returncode != 0:
        subprocess.Popen(["qs", "-p", QML_PATH], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def show_layout(layout: str) -> None:
    ensure_osd_daemon()
    with open(STATE_FILE, "w", encoding="utf-8") as f:
        f.write(f"{layout}\n{time.monotonic_ns()}\n")


def main() -> None:
    sig = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    runtime = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
    if not sig:
        return
    sock_path = os.path.join(runtime, "hypr", sig, ".socket2.sock")

    last_layout = None
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as s:
        s.connect(sock_path)
        buf = ""
        while True:
            chunk = s.recv(4096)
            if not chunk:
                break
            buf += chunk.decode("utf-8", errors="replace")
            while "\n" in buf:
                line, buf = buf.split("\n", 1)
                if line.startswith("activelayout>>"):
                    payload = line[len("activelayout>>"):]
                    _, _, layout = payload.partition(",")
                    if layout and layout != last_layout:
                        if last_layout is not None:
                            show_layout(layout)
                        last_layout = layout


if __name__ == "__main__":
    main()
