#!/usr/bin/env bash
# Records each Claude Code session's live state to a central dashboard so
# in-flight work stays recoverable across shutdowns — including abrupt ones,
# since this fires on every Stop (turn end), not just clean exits.
set -euo pipefail

DASHBOARD="${CLAUDE_SESSION_DASHBOARD:-$HOME/.claude/session-dashboard.tsv}"

input="$(cat)"
sid="$(printf '%s' "$input" | jq -r '.session_id // "unknown"')"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
[ -z "$cwd" ] && cwd="$PWD"
# What distinguishes multiple sessions in the SAME directory: prefer an
# explicit session name, else the auto-generated title from the transcript,
# else the first user prompt, else just the dir name.
name="$(printf '%s' "$input" | jq -r '.session_name // .sessionName // empty')"
transcript="$(printf '%s' "$input" | jq -r '.transcript_path // empty')"
if [ -z "$name" ] && [ -n "$transcript" ] && [ -f "$transcript" ]; then
  name="$(jq -rs 'map(.aiTitle // empty) | map(select(. != "")) | last // empty' "$transcript" 2>/dev/null || true)"
  if [ -z "$name" ]; then
    name="$(jq -r 'select(.type=="user" and (.isMeta|not)) | (.message.content | if type=="array" then (map(select(.type=="text").text)|join(" ")) else . end)' "$transcript" 2>/dev/null | grep -v '^[[:space:]]*$' | head -1 || true)"
  fi
fi
[ -z "$name" ] && name="$(basename "$cwd")"

# Truncate in jq, which counts code points. Bash's ${s:0:N} counts bytes in a
# non-UTF-8 locale and would split multibyte (e.g. Thai) characters.
clip() { jq -rn --arg s "$1" --argjson n "$2" '$s[:$n]'; }
name="$(clip "$name" 80)"

# aiTitle is frozen at session start; lastPrompt updates every turn, so it
# tracks where the session actually ended up (topic drift). Capture both.
last=""
if [ -n "$transcript" ] && [ -f "$transcript" ]; then
  last="$(jq -rs 'map(.lastPrompt // empty) | map(select(. != "")) | last // empty' "$transcript" 2>/dev/null || true)"
fi
last="$(clip "$last" 200)"

branch="-"
dirty=0
if git -C "$cwd" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch="$(git -C "$cwd" branch --show-current 2>/dev/null)"
  [ -z "$branch" ] && branch="$(git -C "$cwd" rev-parse --short HEAD 2>/dev/null || echo detached)"
  dirty="$(git -C "$cwd" status --porcelain 2>/dev/null | grep -c . || true)"
fi
# Keep every field on one TSV line no matter what.
branch="$(printf '%s' "$branch" | tr -d '\t\n')"
name="$(printf '%s' "$name" | tr -d '\t\n')"
last="$(printf '%s' "$last" | tr '\t\n' '  ')"

ts="$(date '+%Y-%m-%d %H:%M')"
mkdir -p "$(dirname "$DASHBOARD")"
touch "$DASHBOARD"

# Serialize the read-modify-write so two sessions stopping at once can't
# clobber each other; upsert keyed by session id (column 5).
exec 9>"$DASHBOARD.lock"
flock 9
# Temp file in the dashboard's own directory so mv is an atomic rename; across
# filesystems mv rewrites the destination in place, exposing a truncated file.
tmp="$(mktemp "$DASHBOARD.XXXXXX")"
trap 'rm -f "$tmp"' EXIT
{
  # Byte-wise awk: grep would treat a stray invalid UTF-8 byte as a binary file
  # and silently stop emitting rows. Any failure aborts before the mv.
  LC_ALL=C awk -F'\t' -v sid="$sid" '$5 != sid' "$DASHBOARD"
  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$ts" "$cwd" "$branch" "$dirty" "$sid" "$name" "$last"
} >"$tmp"
mv "$tmp" "$DASHBOARD"

exit 0
