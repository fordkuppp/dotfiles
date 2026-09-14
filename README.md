# dotfiles

Cross-platform dotfiles (Arch Linux + macOS), managed with [GNU Stow](https://www.gnu.org/software/stow/).

Each top-level directory is a **Stow package** mirroring the layout under `$HOME`.
`stow <package>` symlinks its contents into your home directory.

## Layout

| Package    | Symlinks to                     | Notes                          |
|------------|---------------------------------|--------------------------------|
| `fish`     | `~/.config/fish/`               | plugins via Fisher             |
| `kitty`    | `~/.config/kitty/`              | terminal + Catppuccin theme    |
| `nvim`     | `~/.config/nvim/`               |                                |
| `starship` | `~/.config/starship.toml`       | prompt                         |
| `zellij`   | `~/.config/zellij/`             |                                |
| `niri`     | `~/.config/niri/config.kdl`     | **Linux only**                 |

## Install

Stow only symlinks config — install the tools first.

**macOS:**
```sh
brew bundle --file=./Brewfile
```

**Arch:**
```sh
sudo pacman -S --needed - < packages.arch.txt   # AUR packages: see comments in the file
```

Then symlink the packages (run from this directory):
```sh
# both platforms
stow fish kitty nvim starship zellij

# Linux only
stow niri
```

Finally, install fish plugins:
```sh
fisher update   # reads fish/.config/fish/fish_plugins
```

## macOS notes

- **Window manager:** [AeroSpace](https://github.com/nikitabobko/AeroSpace) replaces niri. Config lives at `~/.aerospace.toml` (translated from the niri binds).
- **Key remapping:** Karabiner-Elements for Caps→Hyper/Ctrl; Thai input via System Settings → Input Sources.
- **Middle-click autoscroll:** "Drag to Scroll" (Mac App Store — not in Brewfile).

## History

Previously a Nix home-manager flake; migrated to Stow. The Nix config is
recoverable from git history (commit `Snapshot Nix home-manager config before
Stow migration`).
