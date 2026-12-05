#!/usr/bin/env python3
import json
import re
import subprocess
import threading
import time

MAX_WIDTH = 26
HOLD_SECS = 5.0
TICK_SECS = 0.18

lock = threading.Lock()
current_msg = ""
expires_at = 0.0


def emit(text: str, tooltip: str = "", cls: str = "empty") -> None:
    print(json.dumps({"text": text, "tooltip": tooltip, "class": cls}), flush=True)


def dbus_reader() -> None:
    global current_msg, expires_at
    proc = subprocess.Popen(
        [
            "dbus-monitor",
            "--session",
            "type='method_call',interface='org.freedesktop.Notifications',member='Notify'",
        ],
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
        bufsize=1,
    )
    strings: list[str] = []
    in_notify = False
    assert proc.stdout is not None
    for raw in proc.stdout:
        line = raw.strip()
        if "member=Notify" in line:
            in_notify = True
            strings = []
            continue
        if not in_notify:
            continue
        m = re.match(r'^string "(.*)"$', line)
        if m:
            strings.append(m.group(1))
            if len(strings) >= 4:
                app_name = strings[0].strip().lower()
                summary = strings[2].strip()
                body = re.sub(r"\s+", " ", strings[3]).strip()
                if app_name in {"satty", "flameshot", "osd"} or "copied to clipboard" in body.lower():
                    in_notify = False
                    continue
                msg = f"{summary}: {body}" if (summary and body) else (summary or body)
                if msg:
                    with lock:
                        current_msg = msg
                        expires_at = time.monotonic() + HOLD_SECS
                in_notify = False
        elif line.startswith("array [") or line.startswith("dict entry"):
            in_notify = False


def main() -> None:
    threading.Thread(target=dbus_reader, daemon=True).start()
    emit(" ", "", "empty")
    last_msg = ""
    offset = 0
    was_empty = True

    while True:
        now = time.monotonic()
        with lock:
            msg = current_msg if now < expires_at else ""

        if not msg:
            if not was_empty:
                emit(" ", "", "empty")
                was_empty = True
            last_msg = ""
            offset = 0
            time.sleep(0.25)
            continue

        was_empty = False
        if msg != last_msg:
            last_msg = msg
            offset = 0

        if len(msg) <= MAX_WIDTH:
            emit(msg.rjust(MAX_WIDTH), msg, "active")
            time.sleep(0.25)
        else:
            padded = msg + "   •   "
            doubled = padded + padded
            view = doubled[offset : offset + MAX_WIDTH]
            emit(view, msg, "active")
            offset = (offset + 1) % len(padded)
            time.sleep(TICK_SECS)


if __name__ == "__main__":
    main()
