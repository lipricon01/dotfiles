# Dotfiles & System Quick Reference

> Read this before researching `~/.config/hypr/` or `~/dotfiles/` from scratch.

## 1. Hyprland Lua Config (`wm/hypr/.config/hypr/hyprland.lua`)
This setup uses **Hyprland's Lua config API** (NOT `.conf` syntax). Key patterns:
* **Keybinds:** `hl.bind(mainMod .. " + <Key>", hl.dsp.<dispatcher>(...))`
* **IPC commands (`hyprctl dispatch`):** Must use Lua syntax, e.g.:
  * `hyprctl dispatch 'hl.dsp.exec_cmd("qs -c hypr-sidebar")'`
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
* **`cons` (Laptop):**
  * Monitor: `eDP-1` `2880x1620@120`, `scale = "1.25"` (`hosts/cons.lua`)
  * Idle: `hypridle.conf` (`timeout = 300`)

## 3. Stowed Package Groups (`install.sh`)
* **`wm/`:** `hypr`, `quickshell` (`hypr-sidebar`, `pond-shell`)
* **`ui/`:** `vicinae`, `gtk`, `kde`, `wl-kbptr`, `wallpapers`
* **`shell/`:** `zsh`, `ghostty`, `starship`, `tmux`, `nvim`, `yazi`, `btop`, `lazygit`
* **`system/`:** `pipewire`, `gamemode`, `xdg-desktop-portal`, `vscode`

* **Scripts (`wm/hypr/.config/hypr/scripts/`):**
  * `float-squash.sh` — `SUPER + SHIFT + V`: toggles float; when floating, resizes to 55%×82% centered (75%×90% for Helium & Unity Editor)
  * `osd.sh` / `brightness.sh` — volume (with soft `button-pressed.oga` click), brightness (`ddcutil`/`brightnessctl`), mic mute, and Caps Lock triggers for `hypr-sidebar/OsdOverlay.qml`
  * `wallpaper.sh` (`awww` + `hyprpaper` fallback), `screenrecord.sh` (click notification to open in Nautilus), `replay.sh` (`gpu-screen-recorder`), `build-scrolloverview.sh` (builds `~/.local/lib/hyprland/plugins/scrolloverview.so`, toggled via Appearance settings + `SUPER + G`, alongside the `Dwindle | Scrolling` layout toggle)
* **Hyprland Shell (`wm/quickshell/.config/quickshell/hypr-sidebar/`):** Unified single-process Quickshell desktop shell (`TopBar.qml`, `Sidebar.qml`, `PanelHost.qml`, `OsdOverlay.qml`, `TrayCard.qml`/`TrayPanel.qml` via `UseQApplication` + `QsMenuAnchor`) symlinking shared Pond components/assets from `pond-shell/`. Supports Pond-style horizontal (`Top`/`Bottom`) and vertical (`Left`/`Right`) bar modes, Hyprland minimap (`NiriMsg.qml` via `hyprctl`/`.socket2.sock` + `activelayout` OSD), Settings/Theme/Keybinds/Power menu (`CTRL + ALT + Delete`, `SUPER + /`, gear icon, keyboard-navigable via Arrows/`HJKL`/`1`–`8`/`Enter`/`Esc`), `awww` wallpaper picker, and `hyprlock` session actions — zero Pond system plugin or Waybar dependency.
* **Auto-float (`hyprland.lua`, `hl.on("window.open")`, `archbtw` only):** first tiled window on an empty workspace opens floating, centered, 55%×82% (75%×90% for Helium & Unity Editor); opening a second tiled window re-tiles the auto-floated one. Windows already floating (rules/dialogs) are ignored. Errors log to `/tmp/hypr-autofloat.log`.
* **Notifications (`hypr-sidebar`):** `qs -c hypr-sidebar` owns `org.freedesktop.Notifications` (toasts, notification center, DND, clear all).
* **Wallpaper & Lock (`ui/wallpapers/Pictures/`):** `wallpaper.jpg` (`winter sunset_ales krivec_cropped.jpg`) and `lock.jpg` (`moonset at dawn_mohammad alizade.jpg`, also used by `hyprlock.conf`).

## 4. System-Wide / Non-Stowed Notes
* **SDDM Login Screen:** `/etc/sddm.conf.d/theme.conf` (`Current=silent`), theme at `/usr/share/sddm/themes/silent/` (`configs/default.conf` → `background = "windows-artboard.png"`).
* **Keyboard Mouse (`wl-kbptr`):** `SUPER + ;` (smart OpenCV detect), `SUPER + SHIFT + ;` (grid). Built against Arch `opencv5` (`<opencv2/geometry/2d.hpp>`) and installed in `~/.local/bin/wl-kbptr` with Vimium-style solid dark pill badges (`mode_floating.c`) and wider horizontal phrase merging (`8.5 * scale` in `target_detection.cpp`).
* **Windows Dual-Boot (`zsh/.zshrc`):** `winboot` sets one-shot UEFI `BootNext` via `efibootmgr` and reboots.
