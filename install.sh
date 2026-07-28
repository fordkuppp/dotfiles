#!/usr/bin/env bash
# Bootstrap the dotfiles on a fresh (or migrating) Arch machine.
# Usage: ./install.sh [host-package]   e.g. ./install.sh arch-pc
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOST_PKG="${1:-$(hostname)}"

echo "==> Installing pacman packages from packages/common.txt"
mapfile -t PKGS < <(grep -vE '^\s*#|^\s*$' "$DOTFILES/packages/common.txt")
sudo pacman -S --needed "${PKGS[@]}"

echo "==> Stowing: common + $HOST_PKG"
cd "$DOTFILES"
stow -t "$HOME" common
if [ -d "$HOST_PKG" ]; then
    stow -t "$HOME" "$HOST_PKG"
else
    echo "    (no host package '$HOST_PKG' yet — skipping)"
fi

echo "==> Installing fisher + fish plugins"
if ! type -q fisher 2>/dev/null && ! fish -c 'type -q fisher' 2>/dev/null; then
    fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher install jorgebucaran/fisher'
fi
fish -c 'fisher update'

echo "==> Done. Open a new fish shell (and reload niri: 'niri msg action reload-config')."
