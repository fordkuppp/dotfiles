#!/usr/bin/env bash
# Link the Stop hook from this repo into place so the repo stays the canonical
# source (edits are git-tracked, no drift), and build the picker.
set -euo pipefail

repo="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOOK_DIR="${HOOK_DIR:-$HOME/.claude/hooks}"

mkdir -p "$HOOK_DIR"
chmod +x "$repo/hooks/session-dashboard.sh"
ln -sfn "$repo/hooks/session-dashboard.sh" "$HOOK_DIR/session-dashboard.sh"
echo "Linked: $HOOK_DIR/session-dashboard.sh -> repo"

(cd "$repo" && go install ./cmd/claude-resume)
echo "Installed: $(go env GOPATH)/bin/claude-resume (ensure it is on your PATH)"
