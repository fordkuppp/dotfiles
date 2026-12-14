# claude-resume

Keeps track of Claude Code sessions across shutdowns.

A `Stop` hook logs each session's live state (project, git branch, uncommitted
file count, topic, and last prompt) to a central dashboard, so in-flight work
stays recoverable even after an abrupt shutdown. `claude-resume` reads it:

- `claude-resume` — an interactive Bubble Tea picker: fuzzy-filter, select,
  and drop straight back into a session (`cd` + `claude --resume`).
- `claude-resume --list` — print every session as plain text (pipe/grep-friendly).

## Layout

| Path | What it is |
|------|------------|
| `main.go` | Picker + `--list` (Go / Bubble Tea) |
| `hooks/session-dashboard.sh` | Stop hook that logs sessions to the dashboard TSV |
| `hooks/session-dashboard.test.sh` | Regression tests for the hook |

## Install

From the dotfiles root:

```sh
mise run tools    # symlink the Stop hook into ~/.claude/hooks + go install the binary
```

Then register the hook in `~/.claude/settings.json`:

```json
"Stop": [{ "hooks": [{ "type": "command",
  "command": "bash \"$HOME/.claude/hooks/session-dashboard.sh\"", "timeout": 10 }] }]
```

## Dashboard format

Tab-separated, one row per session, at `~/.claude/session-dashboard.tsv`
(override with `CLAUDE_SESSION_DASHBOARD`):

```
last-active   project-dir   branch   dirty-file-count   session-id   topic   last-prompt
```

## Tests

```sh
mise run test
```
