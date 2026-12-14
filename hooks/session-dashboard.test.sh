#!/usr/bin/env bash
# Regression tests for session-dashboard.sh. Run: ./hooks/session-dashboard.test.sh
set -uo pipefail

hook="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/session-dashboard.sh"
failures=0

# The dashboard must live on the same filesystem as $HOME (not tmpfs /tmp) to
# reproduce the cross-device mv that rewrites the file in place.
work="$(mktemp -d "${XDG_CACHE_HOME:-$HOME/.cache}/session-dashboard-test.XXXXXX")"
trap 'rm -rf "$work"' EXIT
export CLAUDE_SESSION_DASHBOARD="$work/dashboard.tsv"

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'FAIL %s\n' "$1"; failures=$((failures + 1)); }

run_hook() { # sid, ai-title
  local transcript="$work/$1.jsonl"
  jq -nc --arg t "$2" '{aiTitle: $t}' >"$transcript"
  jq -nc --arg sid "$1" --arg cwd "$work" --arg tr "$transcript" \
    '{session_id: $sid, cwd: $cwd, transcript_path: $tr}' | bash "$hook"
}

row() { printf '2026-01-0%s 10:00\t/p\tmain\t0\t%s\t%s\t\n' "$1" "$2" "$3"; }

test_invalid_utf8_row_does_not_drop_later_rows() {
  {
    row 1 sid-a "$(printf 'ภาษา' | head -c 4)" # cut mid-character
    row 2 sid-b topic-b
    row 3 sid-c topic-c
  } >"$CLAUDE_SESSION_DASHBOARD"
  run_hook sid-new "new topic"
  local name="invalid UTF-8 row keeps every other row"
  for sid in sid-a sid-b sid-c sid-new; do
    if ! LC_ALL=C grep -q "	$sid	" "$CLAUDE_SESSION_DASHBOARD"; then fail "$name ($sid missing)"; return; fi
  done
  pass "$name"
}

test_upsert_replaces_existing_row() {
  row 1 sid-a old >"$CLAUDE_SESSION_DASHBOARD"
  run_hook sid-a "fresh"
  local name="same session id is replaced, not duplicated"
  [ "$(wc -l <"$CLAUDE_SESSION_DASHBOARD")" -eq 1 ] && grep -q "fresh" "$CLAUDE_SESSION_DASHBOARD" \
    && pass "$name" || fail "$name"
}

test_truncation_never_splits_characters_in_c_locale() {
  : >"$CLAUDE_SESSION_DASHBOARD"
  LC_ALL=C run_hook sid-thai "$(printf 'ภาษาไทย%.0s' {1..20})"
  local name="long Thai title truncates to valid UTF-8 under LC_ALL=C"
  iconv -f UTF-8 -t UTF-8 "$CLAUDE_SESSION_DASHBOARD" >/dev/null 2>&1 && pass "$name" || fail "$name"
}

test_write_is_an_atomic_rename() {
  row 1 sid-a a >"$CLAUDE_SESSION_DASHBOARD"
  local before after
  before="$(stat -c %i "$CLAUDE_SESSION_DASHBOARD")"
  run_hook sid-b "b"
  after="$(stat -c %i "$CLAUDE_SESSION_DASHBOARD")"
  local name="dashboard is replaced by rename, never rewritten in place"
  [ "$before" != "$after" ] && pass "$name" || fail "$name"
}

test_invalid_utf8_row_does_not_drop_later_rows
test_upsert_replaces_existing_row
test_truncation_never_splits_characters_in_c_locale
test_write_is_an_atomic_rename

exit $((failures > 0))
