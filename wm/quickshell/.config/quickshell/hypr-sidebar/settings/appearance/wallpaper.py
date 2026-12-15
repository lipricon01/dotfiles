#!/usr/bin/env python3
"""Wallpaper picker/setter bridge using ~/.config/hypr/scripts/wallpaper.sh (awww)."""
import json
import os
from pathlib import Path
import random
import subprocess
import sys

WALL_DIR = Path.home() / "Pictures/Wallpapers"
CACHE = Path.home() / ".cache/hypr-wallpaper"
SCRIPT = Path.home() / ".config/hypr/scripts/wallpaper.sh"
EXTS = {".jpg", ".jpeg", ".png", ".webp", ".jxl"}


def _find_walls():
    items = []
    if not WALL_DIR.is_dir():
        return items
    for p in sorted(WALL_DIR.rglob("*")):
        if p.is_file() and p.suffix.lower() in EXTS:
            rel = p.relative_to(WALL_DIR)
            if len(rel.parts) > 2:
                continue
            parts = p.stem.split("_", 1)
            title = parts[0].strip()
            subtitle = parts[1].strip() if len(parts) > 1 else (rel.parts[0] if len(rel.parts) > 1 else "")
            items.append({
                "path": str(p.resolve()),
                "url": p.resolve().as_uri(),
                "title": title,
                "subtitle": subtitle,
            })
    return items


def _current():
    if CACHE.is_file():
        p = Path(CACHE.read_text().strip())
        if p.is_file():
            return str(p.resolve())
    return ""


def _apply(path):
    p = Path(path).resolve()
    subprocess.run([str(SCRIPT), str(p)], check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    return {"mode": "custom", "path": str(p), "url": p.as_uri()}


def cmd_list():
    cur = _current()
    return {
        "mode": "custom",
        "path": cur,
        "url": Path(cur).as_uri() if cur else "",
        "wallpapers": _find_walls(),
    }


def cmd_set(mode, path=""):
    if mode == "dynamic":
        walls = _find_walls()
        if not walls:
            raise RuntimeError("No wallpapers found in ~/Pictures/Wallpapers")
        return _apply(random.choice(walls)["path"])
    if not path:
        raise ValueError("Missing wallpaper path")
    return _apply(path)


def cmd_pick():
    p = subprocess.run(
        ["zenity", "--file-selection", "--title=Choose wallpaper",
         f"--filename={WALL_DIR}/", "--file-filter=Images | *.jpg *.jpeg *.png *.webp *.jxl"],
        capture_output=True, text=True,
    )
    chosen = p.stdout.strip()
    if p.returncode != 0 or not chosen:
        return {}
    res = _apply(chosen)
    res["wallpapers"] = _find_walls()
    return res


if __name__ == "__main__":
    try:
        action, *args = sys.argv[1:]
        if action == "list":
            print(json.dumps(cmd_list()))
        elif action == "set":
            print(json.dumps(cmd_set(*args)))
        elif action == "pick":
            print(json.dumps(cmd_pick()))
        else:
            raise ValueError(f"Unknown action: {action}")
    except Exception as exc:
        print(json.dumps({"error": str(exc)}))
        sys.exit(1)
