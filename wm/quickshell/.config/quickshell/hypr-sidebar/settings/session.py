#!/usr/bin/env python3
"""Run session actions using hyprlock on Hyprland."""
import subprocess
import sys


def run(action):
    if action == "reboot":
        subprocess.run(["systemctl", "reboot"], check=True)
    elif action == "shutdown":
        subprocess.run(["systemctl", "poweroff"], check=True)
    elif action == "lock":
        if subprocess.run(["pgrep", "-x", "hyprlock"], stdout=subprocess.DEVNULL).returncode != 0:
            subprocess.Popen(["hyprlock"], start_new_session=True)
    elif action == "logout":
        subprocess.run(["hyprctl", "dispatch", "exit"], check=True)
    elif action == "suspend":
        if subprocess.run(["pgrep", "-x", "hyprlock"], stdout=subprocess.DEVNULL).returncode != 0:
            subprocess.Popen(["hyprlock"], start_new_session=True)
        subprocess.run(["systemctl", "suspend"], check=True)
    else:
        raise ValueError("Unsupported session action")


if __name__ == "__main__":
    run(sys.argv[1])
