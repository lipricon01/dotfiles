# Arch Linux Dotfiles (Hyprland + Niri/Pond + GNU Stow)

Modular dotfiles organized by category and managed with **GNU Stow**, supporting both **Hyprland** (`archbtw` / `cons`) and **Niri + vendored Pond Shell**.

## Directory Structure

```text
~/dotfiles/
├── wm/                          # Window managers & desktop shells
│   ├── hypr/                    # Hyprland Lua config, scripts/, hosts/, keybinds-ui/
│   ├── niri/                    # Niri KDL config & Pond shell integration
│   └── quickshell/              # Vendored pond-shell + animated wallpaper & cleaned Info panel
├── ui/                          # Bars, launchers, notifications, popups & themes
│   ├── waybar/                  # Status bar, dark/light theme toggle, ddcutil brightness, notif-ticker & bell
│   ├── swaync/                  # Notification center & popups
│   ├── vicinae/                 # Vicinae settings + Pond themes
│   ├── wlogout/                 # Translucent 4-button logout menu
│   ├── gsimplecal/              # Centered calendar popup
│   ├── gtk/, kde/               # GTK3 & KDE/Qt theme settings
│   └── wl-kbptr/                # Keyboard-driven mouse pointer
├── shell/                       # Terminal, editor & CLI tools
│   ├── zsh/, starship/, tmux/
│   ├── ghostty/, nvim/, yazi/
│   ├── fastfetch/               # Pond-styled Arch PNG logos & config
│   └── btop/, lazygit/
├── system/                      # Audio, gaming, portals & IDE
│   ├── pipewire/                # Hi-res PipeWire + WirePlumber idle-suspend disable
│   ├── gamemode/                # Gamemode hooks (DND + replay buffer)
│   ├── xdg-desktop-portal/
│   └── vscode/
├── pkglist.txt / aurlist.txt    # Official & AUR package lists
├── pkg-sync.sh                  # Export (--export) or install (--restore) packages
└── install.sh                   # Back up conflicts & stow all groups
```

## Cloning & Deploying to a New PC

```bash
git clone git@github.com:lipricon01/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh --packages   # or ./install.sh for symlinks only
```
