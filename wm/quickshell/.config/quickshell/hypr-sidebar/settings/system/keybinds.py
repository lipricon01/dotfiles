#!/usr/bin/env python3
"""Hyprland keybinds bridge reusing ~/.config/hypr/keybinds-ui/keybinds.py."""
import importlib.util
import json
import os
from pathlib import Path
import sys

HYPR_KB_PATH = Path(os.environ.get("XDG_CONFIG_HOME", Path.home() / ".config")) / "hypr/keybinds-ui/keybinds.py"
spec = importlib.util.spec_from_file_location("hypr_keybinds", HYPR_KB_PATH)
hypr_kb = importlib.util.module_from_spec(spec)
spec.loader.exec_module(hypr_kb)


def _to_pond(binds):
    out = []
    for b in binds:
        if not b.get("editable", True):
            continue
        keys = ["Mod" if k == "Super" else k for k in b.get("keys", [])]
        out.append({
            "id": b["line"],
            "section": b["section"],
            "label": b["label"],
            "keys": keys,
        })
    return out


def load():
    return {"binds": _to_pond(hypr_kb.load_binds()), "names": {}}


def bind(identifier, combo, force=""):
    keys = ["Super" if k == "Mod" else k for k in combo.split("+") if k]
    res = hypr_kb.set_bind(int(identifier), keys)
    if "conflict" in res and not force:
        return {"conflict": res["conflict"]}
    if "error" in res:
        raise RuntimeError(res["error"])
    return load()


def reset():
    return load()


if __name__ == "__main__":
    try:
        action, *args = sys.argv[1:]
        print(json.dumps({"load": load, "bind": bind, "reset": reset}[action](*args)))
    except Exception as exc:
        print(json.dumps({"error": str(exc)}))
        sys.exit(1)
