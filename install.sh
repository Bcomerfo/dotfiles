#!/bin/bash
# Set up these dotfiles on Fedora. Safe to re-run; replaced files are backed up.
# Run as your normal user (not with sudo):  bash install.sh
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
warn() { echo "WARNING: $*" >&2; }

[ "$(id -u)" -ne 0 ] || { echo "Don't run this with sudo." >&2; exit 1; }

# --- Packages (Fedora only) ---
if command -v dnf >/dev/null; then
  # Git
  sudo dnf install -y git git-lfs curl
  # Shell
  sudo dnf install -y zsh python3-virtualenvwrapper
  # Kitty
  sudo dnf install -y kitty
  # Neovim and its tools
  sudo dnf install -y neovim fzf ripgrep fd-find
  # Tmux
  sudo dnf install -y tmux
  # Build tools
  sudo dnf install -y gcc gcc-c++ make
  # Node.js
  sudo dnf install -y nodejs npm
  # Niri
  sudo dnf install -y niri fuzzel
  # Yazi (community COPR repository)
  sudo dnf install -y dnf-plugins-core
  sudo dnf copr enable -y lihaohong/yazi
  sudo dnf install -y yazi

  # VS Code
  if ! command -v code >/dev/null; then
    sudo rpm --import https://packages.microsoft.com/keys/microsoft.asc &&
    printf '%s\n' '[code]' 'name=Visual Studio Code' \
      'baseurl=https://packages.microsoft.com/yumrepos/vscode' 'enabled=1' 'gpgcheck=1' \
      'gpgkey=https://packages.microsoft.com/keys/microsoft.asc' |
      sudo tee /etc/yum.repos.d/vscode.repo >/dev/null &&
    sudo dnf install -y code || warn "VS Code install failed"
  fi
else
  warn "dnf not found, skipping packages"
fi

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

link niri/theme.kdl "$HOME/.config/niri/theme.kdl"
link waybar/config.jsonc "$HOME/.config/waybar/config.jsonc"
link waybar/style.css "$HOME/.config/waybar/style.css"
link mako/config "$HOME/.config/mako/config"
link fuzzel/fuzzel.ini "$HOME/.config/fuzzel/fuzzel.ini"
link swaylock/config "$HOME/.config/swaylock/config"
link starship/starship.toml "$HOME/.config/starship.toml"
link nvim/.config/lua/plugins/theme.lua "$HOME/.config/nvim/lua/plugins/theme.lua"
link wallpapers/wallpaper.jpg "$HOME/Pictures/wallpaper.jpg"
# --- Niri desktop tools ---
sudo dnf install -y waybar fuzzel mako swaybg swaylock swayidle xwayland-satellite
command -v starship >/dev/null || curl -sS https://starship.rs/install.sh | sh -s -- -y
echo "Done. Log out and back in. Backups (if any): $BACKUP"
