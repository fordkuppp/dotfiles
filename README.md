# dotfiles

**Disclaimer:** Configs itself is (mostly) editted by human, the rest AI. Also, some config copied from [end4's dots](https://github.com/end-4/dots-hyprland)

Plain config files managed with [GNU Stow](https://www.gnu.org/software/stow/), pacman and [mise](https://mise.jdx.dev/).
Migrated off Nix / home-manager.

## Layout

```
.stowrc        # --dir=home --target=~  →  `stow <package>` works from the repo root
install.sh     # bootstrap: pacman packages, then `mise run setup`
mise.toml      # every other task: apply, plugins, tools, test
packages.txt   # pacman packages installed by install.sh
home/          # stow packages — each mirrors $HOME
  common/      #   stowed on every machine
  fa-arch/     #   per-host packages — only the matching machine's own dir is stowed
  arch-pc/
tools/         # source-built tools (not stowed), installed by `mise run tools`
  claude-resume/
```

Each package directory mirrors `$HOME`, so `home/common/.config/fish/config.fish` links to
`~/.config/fish/config.fish`.

## What's managed

| Config   | Notes                                                           |
|----------|-----------------------------------------------------------------|
| fish     | `config.fish` + fisher plugins (`fish_plugins`), aliases, PATH   |
| kitty    | `kitty.conf` + search kittens                                    |
| neovim   | full kickstart config **including `lazy-lock.json`** (pinned)    |
| zellij   | `config.kdl` + `layouts/dev.kdl`                                 |
| niri     | `config.kdl`                                                     |
| starship | `starship.toml`                                                  |
| yazi     | `y` cd-on-exit wrapper (no config file)                          |
| game-mode| `~/.local/bin/game-mode` — TV output + Steam Big Picture toggle   |
| pipewire | ROC client-mic bridge for Moonlight: receiver on `fa-arch`, sender + `host-mic` toggle on `arch-pc` |
| claude-resume | Claude Code session tracker: Stop hook + picker (`tools/claude-resume`) |

## Install on a new machine

```sh
git clone <repo> ~/Coding/dotfiles && cd ~/Coding/dotfiles
./install.sh              # pacman packages, then `mise run setup` (stows common + $(hostname))
```

## Day-to-day

- Edit files under `home/common/` (or a host dir) — they're symlinked, so changes are live.
- Re-link after adding new files: `mise run apply` (restows `common` + `$(hostname)`).
- Sync fish plugins after editing `fish_plugins`: `mise run plugins`.
- Rebuild/relink tools: `mise run tools`; run their tests: `mise run test`.
- Add a package manually: `stow <name>`. Remove: `stow -D <name>` (from the repo root, so `.stowrc` applies).

## Multi-machine drift (common + host)

`home/common/` holds everything shared. When a config differs between machines, move the
divergent file out of `common/` into the per-host package (`arch-pc/`, `laptop/`, …).
Only that host's package is stowed, so each machine gets shared files + its own overrides.
For configs that support includes (fish `conf.d/`, niri/kitty `include`), keep the shared
part in `common/` and put only the host-specific snippet in the host package. Monolithic
single-file configs that differ must live wholesale in the host package.

Note that host packages can only *add* files, never override a path `common/` already
provides — stow treats that as a conflict, not precedence.

niri uses exactly this split. The shared `config.kdl` ends with `include "host.kdl"`,
and every host package ships a `.config/niri/host.kdl` — arch-pc's holds the binds that
name its outputs by EDID string, fa-arch's is comments only. The file must exist on
every host: niri treats a missing include as a fatal error, though an empty one is fine
(DMS ships a zero-byte `dms/binds.kdl`).

Known hosts:

- `arch-pc` — desktop, 3 monitors, has `game-mode` plus `Mod+G` / `Mod+Shift+T`
  output-switching binds in its `host.kdl`.
- `fa-arch` — work laptop. Host package holds only the placeholder `host.kdl`.
  The shared `niri/config.kdl` carries both a `touchpad` and a `mouse` block, so it
  serves laptop and desktop alike.

## Theming

`kitty.conf` pulls DankMaterialShell's generated `dank-*.conf` with `globinclude`, then
overrides its colours with the dark-grey end-4 "ii" theme — the overrides must stay
after the `globinclude` so they win. niri likewise `include`s the DMS-generated
`~/.config/niri/dms/*.kdl`.

## Not managed here (owned by other tools)

- `~/.config/kitty/dank-*.conf` and `~/.config/niri/dms/*.kdl` — written by
  DankMaterialShell / quickshell (needs system PAM + GPU drivers, so it stays outside
  the dotfiles).
- `~/.config/fish/functions/` and `completions/` — fisher-generated, plus `fish_variables`.
  Only `functions/y.fish` is ours. (`bass` *is* a fisher plugin here; `config.fish` wraps
  nvm through it rather than relying on an unmanaged `load_nvm`.)
- Terminal colors: `~/.local/state/quickshell/.../sequences.txt` — sourced by `config.fish`.

## History

Previously a Nix home-manager flake; migrated to Stow. The Nix config is recoverable
from git history (commit `Snapshot Nix home-manager config before Stow migration`).
