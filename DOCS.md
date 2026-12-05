# Dotfiles & System Quick Reference

> Read this before researching `~/.config/hypr/` or `~/dotfiles/` from scratch.

## 1. Hyprland Lua Config (`wm/hypr/.config/hypr/hyprland.lua`)
This setup uses **Hyprland's Lua config API** (NOT `.conf` syntax). Key patterns:
* **Keybinds:** `hl.bind(mainMod .. " + <Key>", hl.dsp.<dispatcher>(...))`
* **IPC commands (`hyprctl dispatch`):** Must use Lua syntax, e.g.:
  * `hyprctl dispatch 'hl.dsp.exec_cmd("swaync")'`
  * `hyprctl dispatch 'hl.dsp.window.float({ window = "address:0x...", action = "set" })'`
  * `hyprctl dispatch 'hl.dsp.window.resize({ window = "address:0x...", x = 1000, y = 700, exact = true })'`
  * `hyprctl dispatch 'hl.dsp.window.center({ window = "address:0x..." })'`
  * `hyprctl dispatch 'hl.dsp.window.alter_zorder({ mode = "top" })'`
* **Window rules:** `hl.window_rule({ name = "...", match = { class = "..." }, float = true, center = true })`
* **Type stubs:** `/usr/share/hypr/stubs/hl.meta.lua`

## 2. Host-Specific Overrides
* **`archbtw` (Desktop):**
  * Monitor: `DP-1` `3440x1440@165`, `bitdepth = 10` (`hosts/archbtw.lua`), `render = { direct_scanout = 0, cm_auto_hdr = 0, send_content_type = false }`
  * Idle: `hypridle-archbtw.conf` (`timeout = 3600`)
  * Logout (`wlogout`): `wlogout -b 4 -c 16 -r 16 -L 750 -R 750 -T 560 -B 560`
* **`cons` (Laptop):**
  * Monitor: `eDP-1` `2880x1620@120`, `scale = "1.25"` (`hosts/cons.lua`)
  * Idle: `hypridle.conf` (`timeout = 300`)
  * Logout (`wlogout`): `wlogout -b 1 -L 900 -R 900 -T 430 -B 430`

## 3. Stowed Package Groups (`install.sh`)
* **`wm/`:** `hypr`, `niri`, `quickshell` (`pond-shell`)
* **`ui/`:** `waybar`, `swaync`, `vicinae`, `wlogout`, `gsimplecal`, `gtk`, `kde`, `wl-kbptr`, `wallpapers`
* **`shell/`:** `zsh`, `ghostty`, `starship`, `tmux`, `nvim`, `yazi`, `btop`, `lazygit`, `fastfetch`
* **`system/`:** `pipewire`, `gamemode`, `xdg-desktop-portal`, `vscode`

* **Scripts (`wm/hypr/.config/hypr/scripts/`):**
  * `float-squash.sh` — `SUPER + SHIFT + V`: toggles float; when floating, resizes to 55%×82% centered (75%×90% for Helium & Unity Editor)
  * `osd.sh` / `osd-events.py` / `keyboard-osd.qml` — Pond-style bottom-center Quickshell OSD pills for volume (with soft `button-pressed.oga` click), brightness (`ddcutil`/`brightnessctl`), mic mute, Caps Lock, and `EN`/`RU` layout switches
  * `wallpaper.sh` (`awww` + `hyprpaper` fallback), `screenrecord.sh` (click notification to open in Nautilus), `replay.sh` (`gpu-screen-recorder`)
* **Keybinds UI (`wm/hypr/.config/hypr/keybinds-ui/`):** `SUPER + /` opens a Pond-style Quickshell keybinds viewer/editor parsed live from `hyprland.lua`.
* **Auto-float (`hyprland.lua`, `hl.on("window.open")`, `archbtw` only):** first tiled window on an empty workspace opens floating, centered, 55%×82% (75%×90% for Helium & Unity Editor); opening a second tiled window re-tiles the auto-floated one. Windows already floating (rules/dialogs) are ignored. Errors log to `/tmp/hypr-autofloat.log`.
* **Notifications (`swaync` + Waybar ticker/bell):** `0.94` dark control center (`480px` height); ignores `Antigravity` (shown only in Waybar's `notif-ticker`), `dota|steam`, `satty`, and `flameshot`; `gamemode.ini` toggles DND (`swaync-client -dn` / `-df`) during games.
* **Wallpaper & Lock (`ui/wallpapers/Pictures/`):** `wallpaper.jpg` (`winter sunset_ales krivec_cropped.jpg`) and `lock.jpg` (`moonset at dawn_mohammad alizade.jpg`, also used by `hyprlock.conf`).

## 4. System-Wide / Non-Stowed Notes
* **SDDM Login Screen:** `/etc/sddm.conf.d/theme.conf` (`Current=silent`), theme at `/usr/share/sddm/themes/silent/` (`configs/default.conf` → `background = "windows-artboard.png"`).
* **Keyboard Mouse (`wl-kbptr`):** `SUPER + ;` (smart OpenCV detect), `SUPER + SHIFT + ;` (grid). Built against Arch `opencv5` (`<opencv2/geometry/2d.hpp>`) and installed in `~/.local/bin/wl-kbptr` with Vimium-style solid dark pill badges (`mode_floating.c`) and wider horizontal phrase merging (`8.5 * scale` in `target_detection.cpp`).
* **Windows Dual-Boot (`zsh/.zshrc`):** `winboot` sets one-shot UEFI `BootNext` via `efibootmgr` and reboots.
