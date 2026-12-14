package main

import (
	"strings"
	"testing"
	"time"
)

func TestWriteListShowsEverySessionWithItsResumeCommand(t *testing.T) {
	sessions := []session{
		{ts: time.Date(2026, 12, 14, 16, 15, 0, 0, time.Local), cwd: "/home/u/proj", branch: "main", dirty: "3",
			sid: "sid-1", topic: "fix bug", last: "add --list"},
		{ts: time.Date(2026, 12, 13, 9, 0, 0, 0, time.Local), cwd: "/home/u/notes", branch: "-", dirty: "0",
			sid: "sid-2", topic: "notes"},
		{ts: time.Date(2026, 12, 12, 9, 0, 0, 0, time.Local), cwd: "/home/u/clean", branch: "dev", dirty: "0",
			sid: "sid-3", topic: "clean"},
	}

	var b strings.Builder
	writeList(&b, sessions)

	want := `proj  ·  main  ·  ✎ 3 uncommitted  ·  2026-12-14 16:15
   topic   fix bug
   last    add --list
   resume  cd /home/u/proj && claude --resume sid-1

notes  ·  not a git repo  ·  2026-12-13 09:00
   topic   notes
   resume  cd /home/u/notes && claude --resume sid-2

clean  ·  dev  ·  ✓ clean  ·  2026-12-12 09:00
   topic   clean
   resume  cd /home/u/clean && claude --resume sid-3

`
	if got := b.String(); got != want {
		t.Errorf("writeList output mismatch\n--- got ---\n%s\n--- want ---\n%s", got, want)
	}
}
