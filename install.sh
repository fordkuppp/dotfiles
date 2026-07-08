#!/usr/bin/env bash
# Link the bash tools from this repo into place so the repo stays the canonical
# source (edits are git-tracked, no drift). The Go picker is installed
# separately with `go install ./cmd/claude-resume`.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN_DIR="${BIN_DIR:-$HOME/.local/bin}"
HOOK_DIR="${HOOK_DIR:-$HOME/.claude/hooks}"

mkdir -p "$BIN_DIR" "$HOOK_DIR"
chmod +x "$repo/bin/claude-sessions" "$repo/hooks/session-dashboard.sh"

ln -sfn "$repo/bin/claude-sessions"        "$BIN_DIR/claude-sessions"
ln -sfn "$repo/hooks/session-dashboard.sh" "$HOOK_DIR/session-dashboard.sh"

echo "Linked:"
echo "  $BIN_DIR/claude-sessions       -> repo"
echo "  $HOOK_DIR/session-dashboard.sh -> repo"
echo
echo "Build the picker with:  go install ./cmd/claude-resume"
echo "(ensure \$(go env GOBIN) or ~/go/bin is on your PATH)"
