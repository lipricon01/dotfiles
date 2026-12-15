export PATH="$HOME/.nvm/versions/node/v26.4.0/bin:$PATH"
# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

# Path to your Oh My Zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# Set name of the theme to load
ZSH_THEME="robbyrussell"

# Which plugins would you like to load?
plugins=(git)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# User configuration

export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"  # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# kilo
export PATH="$HOME/.kilo/bin:$PATH"

alias s='sudo'
alias pinstall='s pacman -Syu'
alias premove='s pacman -Rns'
alias pupgrade='s pacman -Syu'

alias ki='kilo'
alias lg='lazygit'
alias n='nvim'
alias dotfiles='git -C "$HOME/dotfiles"'
alias dotstow='"$HOME/dotfiles/install.sh"'
alias dotpkgs='"$HOME/dotfiles/pkg-sync.sh"'

# OpenClaw Completion
[ -f "$HOME/.openclaw/completions/openclaw.zsh" ] && source "$HOME/.openclaw/completions/openclaw.zsh"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# kimi-code
export PATH="$HOME/.kimi-code/bin:$PATH"

# opencode
export PATH="$HOME/.opencode/bin:$PATH"

# Added by Antigravity CLI installer
export PATH="$HOME/.local/bin:$PATH"

# ---------------------------------------------------------------------------
# Machine-Specific Environment Configuration
# Reads /etc/hostname first (safe inside containers/sandboxes) with uname -n fallback
# ---------------------------------------------------------------------------
_DOTFILES_HOST="$(cat /etc/hostname 2>/dev/null || uname -n)"
if [[ "$_DOTFILES_HOST" == "cons" || "$(uname -n)" == "my-laptop" || "$_DOTFILES_HOST" == "laptop" ]]; then
  export DOTFILES_MACHINE_ROLE="laptop"
  # Laptop-specific environment variables (e.g., prime-run / battery / HiDPI)
elif [[ "$_DOTFILES_HOST" == "desktop" ]]; then
  export DOTFILES_MACHINE_ROLE="desktop"
  # Desktop-specific environment variables (e.g., dedicated GPU / multi-monitor)
fi
unset _DOTFILES_HOST

# One-shot reboot straight into Windows via UEFI BootNext (returns to Arch on next boot)
winboot() {
  local id
  id=$(efibootmgr | awk -F'[* ]' '/Windows Boot Manager/ {sub(/^Boot/, "", $1); print $1; exit}')
  if [[ -z "$id" ]]; then
    echo "Windows Boot Manager entry not found in efibootmgr" >&2
    return 1
  fi
  sudo efibootmgr --bootnext "$id" && systemctl reboot
}

# Load optional untracked machine-local overrides if present
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"


# Added by Antigravity CLI installer
export PATH="/home/con/.local/bin:$PATH"

# ---------------------------------------------------------------------------
# Modern Terminal Stack (starship, zoxide, eza, bat, fzf)
# ---------------------------------------------------------------------------
command -v starship >/dev/null 2>&1 && eval "$(starship init zsh)"
command -v zoxide   >/dev/null 2>&1 && eval "$(zoxide init zsh)"
command -v fzf      >/dev/null 2>&1 && source <(fzf --zsh)

if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -la --icons=auto --group-directories-first --git'
  alias lt='eza --tree --level=2 --icons=auto'
fi

if command -v bat >/dev/null 2>&1; then
  alias cat='bat --style=plain --paging=never'
fi

command -v btop >/dev/null 2>&1 && alias htop='btop'
alias mouse='upower -d | grep -E "model:|percentage:|state:"'
sidebar() {
  pgrep -f "qs -c hypr-sidebar" >/dev/null || { setsid qs -c hypr-sidebar >/tmp/hypr-sidebar.log 2>&1 < /dev/null & sleep 0.6; }
  qs -c hypr-sidebar ipc call sidebar open >/dev/null
}

# yazi wrapper: quit with 'q' to cd into the last visited directory (use 'Q' to stay put)
if command -v yazi >/dev/null 2>&1; then
  function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ -n "$cwd" ] && [ "$cwd" != "$PWD" ] && builtin cd -- "$cwd"
    rm -f -- "$tmp"
  }
fi

# dotnetup: begin
if [ -x '/home/con/.dotnetup/dotnetup' ]; then
    eval "$('/home/con/.dotnetup/dotnetup' env script --shell zsh --dotnet --dotnetup)"
fi
# dotnetup: end
