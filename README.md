# con's dotfiles 0.1.0

Modular Arch Linux + **Hyprland** dotfiles and a unified **Quickshell desktop shell** (`hypr-sidebar`), managed with **GNU Stow** across desktop (`archbtw`) and laptop (`cons`).

## Directory Structure

```text
~/dotfiles/
├── wm/                          # Window manager & Quickshell desktop shell
│   ├── hypr/                    # Hyprland Lua config, scripts/, hosts/, keybinds.txt
│   └── quickshell/              # Unified hypr-sidebar shell (TopBar, Sidebar, Minimap, OSDs, Panels) + shared pond-shell base
├── ui/                          # Launchers, themes, cursor & visuals
│   ├── vicinae/                 # Vicinae launcher settings + Pond themes
│   ├── wallpapers/              # Wallpapers & lock screen image
│   ├── gtk/, kde/               # GTK3 & KDE/Qt theme settings
│   └── wl-kbptr/                # Keyboard-driven mouse pointer
├── shell/                       # Terminal, editor & CLI tools
│   ├── zsh/, starship/, tmux/
│   ├── ghostty/, nvim/, yazi/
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
