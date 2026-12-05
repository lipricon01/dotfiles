# Dotfiles Repository Rules

Read `DOCS.md` first for the Hyprland/Niri layout, host overrides (`archbtw` vs `cons`), grouped stowed packages (`wm/`, `ui/`, `shell/`, `system/`), and system-wide notes.

Whenever adding, removing, or modifying Hyprland/Niri keybinds, window rules, scripts, or desktop configs:

1. **Reload & verify:** Run `hyprctl reload` (or `niri validate -c ~/.config/niri/config.kdl && niri msg action load-config-file` / restart `waybar`, `swaync`, etc.) to confirm the change loads cleanly. (`SUPER + /` in Hyprland reads `wm/hypr/.config/hypr/hyprland.lua` directly, so no separate `keybinds.txt` update is needed.)
2. **Commit changes:** Stage and commit all changes in `~/dotfiles` (`git -C ~/dotfiles add -A && git -C ~/dotfiles commit -m "..."`), and push or remind the user to push.
3. **New config packages:** Put new packages under `~/dotfiles/{wm,ui,shell,system}/<app>/...`, stow with `stow -R -d ~/dotfiles/<group> -t ~ <app>`, and add `<app>` to `install.sh`.
