#!/usr/bin/env bash
# Deploy grouped dotfiles using GNU Stow (with automatic backup of existing non-symlink files
# and optional package restoration for cloning onto a new Arch machine).
#
# Usage:
#   ./install.sh              # Back up conflicts & stow all packages
#   ./install.sh --packages   # Restore pacman/AUR packages first, then stow all packages

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d_%H%M%S)"

WM_PKGS=(hypr niri quickshell)
UI_PKGS=(waybar swaync vicinae wlogout gsimplecal gtk kde wl-kbptr wallpapers)
SHELL_PKGS=(zsh ghostty starship tmux nvim yazi btop lazygit fastfetch)
SYSTEM_PKGS=(pipewire gamemode xdg-desktop-portal vscode)

if [[ "${1:-}" == "--packages" ]]; then
  "$DOTFILES_DIR/pkg-sync.sh" --restore
fi

backup_if_real() {
  local target="$1"
  if [[ -e "$target" && ! -L "$target" ]]; then
    mkdir -p "$BACKUP_DIR/$(dirname "${target#$HOME/}")"
    echo "[install] Backing up existing $target -> $BACKUP_DIR/${target#$HOME/}"
    mv "$target" "$BACKUP_DIR/${target#$HOME/}"
  fi
}

mkdir -p "$HOME/.config" "$HOME/.local/share/vicinae"
backup_if_real "$HOME/.zshrc"
backup_if_real "$HOME/.config/hypr"
backup_if_real "$HOME/.config/niri"
backup_if_real "$HOME/.config/quickshell"
backup_if_real "$HOME/.config/waybar"
backup_if_real "$HOME/.config/swaync"
backup_if_real "$HOME/.config/vicinae"
backup_if_real "$HOME/.local/share/vicinae/themes"
backup_if_real "$HOME/.config/wlogout"
backup_if_real "$HOME/.config/gsimplecal"
backup_if_real "$HOME/.config/gtk-3.0"
backup_if_real "$HOME/.config/kdeglobals"
backup_if_real "$HOME/.config/wl-kbptr"
backup_if_real "$HOME/.config/ghostty"
backup_if_real "$HOME/.config/starship.toml"
backup_if_real "$HOME/.config/tmux"
backup_if_real "$HOME/.config/nvim"
backup_if_real "$HOME/.config/yazi"
backup_if_real "$HOME/.config/btop"
backup_if_real "$HOME/.config/lazygit"
backup_if_real "$HOME/.config/fastfetch"
backup_if_real "$HOME/.config/pipewire"
backup_if_real "$HOME/.config/wireplumber"
backup_if_real "$HOME/.config/gamemode.ini"
backup_if_real "$HOME/.config/xdg-desktop-portal"

if command -v stow >/dev/null 2>&1; then
  stow -R -v -d "$DOTFILES_DIR/wm"     -t "$HOME" "${WM_PKGS[@]}"
  stow -R -v -d "$DOTFILES_DIR/ui"     -t "$HOME" "${UI_PKGS[@]}"
  stow -R -v -d "$DOTFILES_DIR/shell"  -t "$HOME" "${SHELL_PKGS[@]}"
  stow -R -v -d "$DOTFILES_DIR/system" -t "$HOME" "${SYSTEM_PKGS[@]}"
else
  echo "[install] Error: GNU Stow ('sudo pacman -S stow') is required." >&2
  exit 1
fi

echo "[install] Done! Symlinks active in $HOME and $HOME/.config."
