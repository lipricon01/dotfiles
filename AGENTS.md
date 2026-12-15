# Dotfiles Repository Rules

Read `DOCS.md` first for the Hyprland Lua config, `hypr-sidebar` Quickshell desktop shell, host overrides (`archbtw` vs `cons`), grouped stowed packages (`wm/`, `ui/`, `shell/`, `system/`), and system-wide notes.

Whenever adding, removing, or modifying Hyprland keybinds, window rules, scripts, or `hypr-sidebar` configs:

1. **Keep the cheatsheet in sync:** Update `wm/hypr/.config/hypr/keybinds.txt` on any keybind or window-behavior change.
2. **Reload & verify:** Run `hyprctl reload` for Hyprland changes and `timeout 2 qs -c hypr-sidebar` (checking for `INFO: Configuration Loaded` and zero errors) for Quickshell shell changes.
3. **Commit changes:** Stage and commit all changes in `~/dotfiles` (`git -C ~/dotfiles add -A && git -C ~/dotfiles commit -m "..."`), and push or remind the user to push.
4. **New config packages:** Put new packages under `~/dotfiles/{wm,ui,shell,system}/<app>/...`, stow with `stow -R -d ~/dotfiles/<group> -t ~ <app>`, and add `<app>` to `install.sh`.
