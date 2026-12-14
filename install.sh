#!/usr/bin/env bash
# Bootstrap the dotfiles on a fresh Arch machine. Only installs the pacman
# packages (mise among them) — everything after that is `mise run setup`.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "==> Installing pacman packages from packages/common.txt"
mapfile -t PKGS < <(grep -vE '^\s*#|^\s*$' "$DOTFILES/packages/common.txt")
sudo pacman -S --needed "${PKGS[@]}"

cd "$DOTFILES"
mise trust
mise install
mise run setup

echo "==> Done. Open a new fish shell (and reload niri: 'niri msg action reload-config')."
