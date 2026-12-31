#!/bin/bash
# Set up these dotfiles on Ubuntu 24.04. Safe to re-run; replaced files are backed up.
# Run as your normal user (not with sudo):  bash install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
warn() { echo "WARNING: $*" >&2; }

[ "$(id -u)" -ne 0 ] || { echo "Don't run this with sudo." >&2; exit 1; }

# --- Packages ---
sudo apt-get update
# Git
sudo apt-get install -y git git-lfs curl
# Shell
sudo apt-get install -y zsh virtualenvwrapper
# Kitty
sudo apt-get install -y kitty
# Neovim and its tools
sudo apt-get install -y fzf ripgrep fd-find
# Tmux
sudo apt-get install -y tmux
# Build tools
sudo apt-get install -y build-essential
# Node.js
sudo apt-get install -y nodejs npm
# Ubuntu 24.04's apt Neovim is too old for LazyVim
command -v nvim >/dev/null || sudo snap install nvim --classic || warn "Neovim install failed"
# Yazi
command -v yazi >/dev/null || sudo snap install yazi --classic || warn "Yazi install failed"
# Niri is not installed here: Ubuntu 24.04 has no official package

# --- Oh My Zsh and plugins ---
[ -d "$HOME/.oh-my-zsh" ] ||
  git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
for p in zsh-autosuggestions zsh-syntax-highlighting; do
  dir="$HOME/.oh-my-zsh/custom/plugins/$p"
  [ -d "$dir" ] || git clone --depth 1 "https://github.com/zsh-users/$p" "$dir"
done

# --- Link helper ---
link() {  # link <path in repo> <target>
  local src="$DOTFILES/$1" dst="$2"
  [ -e "$src" ] || return 0
  [ "$(readlink "$dst" 2>/dev/null)" = "$src" ] && return 0
  if [ -e "$dst" ] || [ -L "$dst" ]; then
    local saved="$BACKUP/${dst#"$HOME"/}"
    mkdir -p "$(dirname "$saved")"
    mv "$dst" "$saved"
  fi
  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
}

# --- Shell ---
link shell/.bashrc   "$HOME/.bashrc"
link shell/.zshrc    "$HOME/.zshrc"
link shell/.profile  "$HOME/.profile"

# --- Git ---
link git/.gitconfig  "$HOME/.gitconfig"

# --- Kitty ---
link kitty/.config/kitty/kitty.conf         "$HOME/.config/kitty/kitty.conf"
link kitty/.config/kitty/current-theme.conf "$HOME/.config/kitty/current-theme.conf"

# --- Neovim ---
# nvim/.config/ is the nvim config folder itself, so it maps to ~/.config/nvim
link nvim/.config    "$HOME/.config/nvim"

# --- Tmux ---
link tmux/.tmux.conf "$HOME/.tmux.conf"

# --- Niri ---
link niri/config.kdl "$HOME/.config/niri/config.kdl"

# --- Yazi ---
link yazi/yazi.toml   "$HOME/.config/yazi/yazi.toml"
link yazi/keymap.toml "$HOME/.config/yazi/keymap.toml"
link yazi/theme.toml  "$HOME/.config/yazi/theme.toml"

# --- VS Code ---
link vscode/settings.json    "$HOME/.config/Code/User/settings.json"
link vscode/keybindings.json "$HOME/.config/Code/User/keybindings.json"

if command -v git-lfs >/dev/null; then git lfs install --skip-repo >/dev/null || warn "git lfs setup failed"; fi

# --- VS Code extensions ---
if command -v code >/dev/null; then
  while read -r ext || [ -n "$ext" ]; do
    [ -z "$ext" ] || code --install-extension "$ext" || warn "skipped extension $ext"
  done < "$DOTFILES/vscode/extensions.txt"
fi

echo "Done. Log out and back in. Backups (if any): $BACKUP"
