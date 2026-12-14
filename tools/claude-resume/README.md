# session-tools

Tools for keeping track of Claude Code sessions across shutdowns.

A `Stop` hook logs each session's live state (project, git branch, uncommitted
file count, topic, and last prompt) to a central dashboard, so in-flight work
stays recoverable even after an abrupt shutdown. **`claude-resume`** reads that
dashboard:

- `claude-resume` — an interactive Bubble Tea picker: fuzzy-filter, select,
  and drop straight back into a session (`cd` + `claude --resume`).
- `claude-resume --list` — print every session as plain text (pipe/grep-friendly).

## Layout

| Path | What it is |
|------|------------|
| `hooks/session-dashboard.sh` | Stop hook that logs sessions to the dashboard TSV |
| `hooks/session-dashboard.test.sh` | Regression tests for the hook |
| `cmd/claude-resume/` | Picker + `--list` (Go / Bubble Tea) |

## Install

```sh
./install.sh    # symlink the Stop hook back to this repo + go install the picker
               # (needs ~/go/bin, or $(go env GOBIN), on PATH)
```

Then add the Stop hook to `~/.claude/settings.json` (see the snippet `install.sh` prints).

## Dashboard format

Tab-separated, one row per session, at `~/.claude/session-dashboard.tsv`
(override with `CLAUDE_SESSION_DASHBOARD`):

```
last-active   project-dir   branch   dirty-file-count   session-id   topic   last-prompt
```

## Tests

```sh
go test ./...
./hooks/session-dashboard.test.sh
```
