#!/usr/bin/env bash
# Export or restore explicitly installed native (pacman) and AUR packages.
# Usage:
#   ./pkg-sync.sh           # Export current system packages to pkglist.txt & aurlist.txt
#   ./pkg-sync.sh --export  # Same as above
#   ./pkg-sync.sh --restore # Install packages from pkglist.txt & aurlist.txt on a new machine

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PKGLIST="$DOTFILES_DIR/pkglist.txt"
AURLIST="$DOTFILES_DIR/aurlist.txt"

mode="${1:---export}"

case "$mode" in
  --export|export)
    pacman -Qqen > "$PKGLIST"
    pacman -Qqem | grep -vE -- '-debug$' > "$AURLIST" || true
    echo "[pkg-sync] Exported $(wc -l < "$PKGLIST") native packages -> $PKGLIST"
    echo "[pkg-sync] Exported $(wc -l < "$AURLIST") AUR packages -> $AURLIST"
    ;;
  --restore|restore)
    # 1. Enable [multilib] in /etc/pacman.conf if needed (required for steam & lib32-gamemode)
    if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
      echo "[pkg-sync] Enabling [multilib] repository in /etc/pacman.conf (needed for steam / lib32-*)..."
      sudo sed -i '/^#\[multilib\]/,/^#Include = \/etc\/pacman.d\/mirrorlist/ s/^#//' /etc/pacman.conf
    fi

    # 2. Install official packages (pass as arguments so interactive terminal stdin isn't closed by < redirect)
    if [[ -f "$PKGLIST" ]]; then
      echo "[pkg-sync] Installing official repository packages from $PKGLIST..."
      mapfile -t PKGS < "$PKGLIST"
      sudo pacman -Syu --needed "${PKGS[@]}"
    fi

    # 3. Bootstrap yay if needed and install AUR packages
    if [[ -f "$AURLIST" && -s "$AURLIST" ]]; then
      if ! command -v yay >/dev/null 2>&1 && ! command -v paru >/dev/null 2>&1; then
        echo "[pkg-sync] Bootstrapping 'yay' AUR helper..."
        sudo pacman -S --needed --noconfirm git base-devel
        rm -rf /tmp/yay-bin
        git clone https://aur.archlinux.org/yay-bin.git /tmp/yay-bin
        (cd /tmp/yay-bin && makepkg -si --noconfirm)
      fi
      mapfile -t AUR_PKGS < <(grep -vE -- '^(yay|yay-bin|paru|paru-bin|.*-debug)$' "$AURLIST")
      if (( ${#AUR_PKGS[@]} > 0 )); then
        if command -v yay >/dev/null 2>&1; then
          echo "[pkg-sync] Installing AUR packages with yay..."
          yay -S --needed "${AUR_PKGS[@]}"
        elif command -v paru >/dev/null 2>&1; then
          echo "[pkg-sync] Installing AUR packages with paru..."
          paru -S --needed "${AUR_PKGS[@]}"
        fi
      fi
    fi
    ;;
  *)
    echo "Usage: $0 [--export | --restore]"
    exit 1
    ;;
esac
