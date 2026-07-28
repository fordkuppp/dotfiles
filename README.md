# dotfiles

**Disclaimer:** Configs itself is (mostly) editted by human, the rest AI. Also, some config copied from [end4's dots](https://github.com/end-4/dots-hyprland)

Plain config files managed with [GNU Stow](https://www.gnu.org/software/stow/) and pacman.
Migrated off Nix / home-manager.

## Layout

```
common/      # stowed on every machine
arch-pc/     # per-host package — only the matching machine's own dir is stowed
packages/    # pacman package lists
install.sh   # bootstrap: pacman + stow + fisher
```

Each package directory mirrors `$HOME`, so `common/.config/fish/config.fish` links to
`~/.config/fish/config.fish`.

## What's managed

| Config   | Notes                                                          |
|----------|----------------------------------------------------------------|
| fish     | `config.fish` + fisher plugins (`fish_plugins`), aliases, PATH |
| kitty    | `kitty.conf` + Catppuccin-Macchiato theme + search kittens     |
| neovim   | full kickstart config **including `lazy-lock.json`** (pinned)  |
| zellij   | `config.kdl` + `layouts/dev.kdl`                               |
| niri     | `config.kdl`                                                   |
| starship | `starship.toml`                                                |
| yazi     | `y` cd-on-exit wrapper (no config file)                        |
| game-mode| `~/.local/bin/game-mode` — TV output + Steam Big Picture toggle|

## Install on a new machine

```sh
git clone <repo> ~/Coding/dotfiles && cd ~/Coding/dotfiles
./install.sh              # uses $(hostname) as the host package
# or: ./install.sh arch-pc
```

## Day-to-day

- Edit files under `common/` (or a host dir) — they're symlinked, so changes are live.
- Add a package: `stow -t ~ <name>` from the repo root. Remove: `stow -D -t ~ <name>`.
- Re-link after adding new files: `stow -R -t ~ common`.

## Multi-machine drift (common + host)

`common/` holds everything shared. When a config differs between machines, move the
divergent file out of `common/` into the per-host package (`arch-pc/`, `laptop/`, …).
Only that host's package is stowed, so each machine gets shared files + its own overrides.
For configs that support includes (fish `conf.d/`, niri/kitty `include`), keep the shared
part in `common/` and put only the host-specific snippet in the host package. Monolithic
single-file configs that differ must live wholesale in the host package.

## Not managed here (owned by other tools)

- `~/.config/kitty/dank-*.conf` — written by DankMaterialShell / quickshell (needs system
  PAM + GPU drivers, so it stays outside the dotfiles).
- `~/.config/fish/functions/load_nvm`, `bass.fish` + `__bass.py` (nvm integration), and
  other live fish functions, `fish_variables`, `completions/`, `auto-Hypr.fish` —
  user/plugin-generated; left in place, not stowed. (bass is intentionally NOT a fisher
  plugin because these files already provide it.)
- Terminal colors: `~/.local/state/quickshell/.../sequences.txt` — sourced by `config.fish`.
