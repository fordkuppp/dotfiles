// claude-resume is an interactive picker over the sessions logged by the
// session-dashboard Stop hook (~/.claude/session-dashboard.tsv). Type to
// fuzzy-filter, arrow to navigate, Enter to resume: it chdirs into the
// session's directory and execs `claude --resume <id>`, handing the terminal
// to the resumed session. With --list it prints every session as plain text
// instead, for piping or grepping.
package main

import (
	"bufio"
	"flag"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"sort"
	"strings"
	"syscall"
	"time"

	"github.com/charmbracelet/bubbles/list"
	tea "github.com/charmbracelet/bubbletea"
	"github.com/charmbracelet/lipgloss"
)

type session struct {
	ts     time.Time
	cwd    string
	branch string
	dirty  string
	sid    string
	topic  string
	last   string
}

func (s session) project() string {
	return filepath.Base(s.cwd)
}

// list.Item / list.DefaultItem
func (s session) FilterValue() string {
	return strings.Join([]string{s.project(), s.topic, s.last, s.branch}, " ")
}

func (s session) Title() string {
	t := s.topic
	if t == "" {
		t = "(no topic)"
	}
	return fmt.Sprintf("%s  —  %s", s.project(), t)
}

func (s session) Description() string {
	git := "no git"
	if s.branch != "-" {
		mark := "✓"
		if s.dirty != "0" && s.dirty != "" {
			mark = "✎ " + s.dirty
		}
		git = s.branch + "  " + mark
	}
	parts := []string{git, humanAgo(s.ts)}
	if s.last != "" {
		parts = append(parts, truncate(s.last, 70))
	}
	return strings.Join(parts, "  ·  ")
}

type model struct {
	list   list.Model
	chosen *session
}

func (m model) Init() tea.Cmd { return nil }

func (m model) Update(msg tea.Msg) (tea.Model, tea.Cmd) {
	switch msg := msg.(type) {
	case tea.WindowSizeMsg:
		h, v := docStyle.GetFrameSize()
		m.list.SetSize(msg.Width-h, msg.Height-v)
	case tea.KeyMsg:
		// While the filter input is open, let the list consume every key
		// (including enter, which confirms the filter).
		if m.list.FilterState() == list.Filtering {
			break
		}
		switch msg.String() {
		case "q", "ctrl+c":
			return m, tea.Quit
		case "enter":
			if it, ok := m.list.SelectedItem().(session); ok {
				chosen := it
				m.chosen = &chosen
				return m, tea.Quit
			}
		}
	}
	var cmd tea.Cmd
	m.list, cmd = m.list.Update(msg)
	return m, cmd
}

func (m model) View() string { return docStyle.Render(m.list.View()) }

var docStyle = lipgloss.NewStyle().Margin(1, 2)

func main() {
	listOnly := flag.Bool("list", false, "print every session as plain text instead of opening the picker")
	flag.Parse()

	sessions, err := load(dashboardPath())
	if err != nil {
		fmt.Fprintln(os.Stderr, "claude-resume:", err)
		os.Exit(1)
	}
	if len(sessions) == 0 {
		fmt.Println("No sessions recorded yet.")
		return
	}

	if *listOnly {
		writeList(os.Stdout, sessions)
		return
	}
	pick(sessions)
}

func writeList(w io.Writer, sessions []session) {
	for _, s := range sessions {
		header := []string{s.project()}
		switch {
		case s.branch == "-":
			header = append(header, "not a git repo")
		case s.dirty == "0" || s.dirty == "":
			header = append(header, s.branch, "✓ clean")
		default:
			header = append(header, s.branch, "✎ "+s.dirty+" uncommitted")
		}
		header = append(header, s.ts.Format(tsLayout))

		fmt.Fprintln(w, strings.Join(header, "  ·  "))
		if s.topic != "" {
			fmt.Fprintf(w, "   topic   %s\n", s.topic)
		}
		if s.last != "" {
			fmt.Fprintf(w, "   last    %s\n", s.last)
		}
		fmt.Fprintf(w, "   resume  cd %s && claude --resume %s\n\n", s.cwd, s.sid)
	}
}

func pick(sessions []session) {
	items := make([]list.Item, len(sessions))
	for i, s := range sessions {
		items[i] = s
	}

	delegate := list.NewDefaultDelegate()
	accent := lipgloss.Color("205")
	delegate.Styles.SelectedTitle = delegate.Styles.SelectedTitle.Foreground(accent).BorderForeground(accent)
	delegate.Styles.SelectedDesc = delegate.Styles.SelectedDesc.Foreground(lipgloss.Color("204")).BorderForeground(accent)

	l := list.New(items, delegate, 0, 0)
	l.Title = "Claude Code sessions"
	l.Styles.Title = l.Styles.Title.Background(lipgloss.Color("62"))
	l.SetStatusBarItemName("session", "sessions")

	res, err := tea.NewProgram(model{list: l}, tea.WithAltScreen()).Run()
	if err != nil {
		fmt.Fprintln(os.Stderr, "claude-resume:", err)
		os.Exit(1)
	}
	if fm, ok := res.(model); ok && fm.chosen != nil {
		resume(*fm.chosen)
	}
}

// resume replaces this process with an interactive claude session in the
// selected directory. Chdir first because `claude --resume <id>` resolves the
// session relative to its project directory.
func resume(s session) {
	bin, err := exec.LookPath("claude")
	if err != nil {
		fmt.Fprintln(os.Stderr, "claude-resume: 'claude' not found in PATH")
		os.Exit(1)
	}
	if err := os.Chdir(s.cwd); err != nil {
		fmt.Fprintf(os.Stderr, "claude-resume: cannot enter %s: %v\n", s.cwd, err)
		os.Exit(1)
	}
	if err := syscall.Exec(bin, []string{"claude", "--resume", s.sid}, os.Environ()); err != nil {
		fmt.Fprintln(os.Stderr, "claude-resume:", err)
		os.Exit(1)
	}
}

func dashboardPath() string {
	if p := os.Getenv("CLAUDE_SESSION_DASHBOARD"); p != "" {
		return p
	}
	home, _ := os.UserHomeDir()
	return filepath.Join(home, ".claude", "session-dashboard.tsv")
}

// tsLayout matches the hook's `date '+%Y-%m-%d %H:%M'`.
const tsLayout = "2006-01-02 15:04"

func load(path string) ([]session, error) {
	f, err := os.Open(path)
	if os.IsNotExist(err) {
		return nil, nil
	}
	if err != nil {
		return nil, err
	}
	defer f.Close()

	var out []session
	sc := bufio.NewScanner(f)
	sc.Buffer(make([]byte, 1<<20), 1<<20)
	for sc.Scan() {
		p := strings.Split(sc.Text(), "\t")
		if len(p) < 6 {
			continue
		}
		s := session{cwd: p[1], branch: p[2], dirty: p[3], sid: p[4], topic: p[5]}
		if len(p) >= 7 {
			s.last = p[6]
		}
		if t, err := time.ParseInLocation(tsLayout, p[0], time.Local); err == nil {
			s.ts = t
		}
		out = append(out, s)
	}
	sort.SliceStable(out, func(i, j int) bool { return out[i].ts.After(out[j].ts) })
	return out, sc.Err()
}

func humanAgo(t time.Time) string {
	if t.IsZero() {
		return "?"
	}
	d := time.Since(t)
	switch {
	case d < time.Minute:
		return "just now"
	case d < time.Hour:
		return fmt.Sprintf("%dm ago", int(d.Minutes()))
	case d < 24*time.Hour:
		return fmt.Sprintf("%dh ago", int(d.Hours()))
	default:
		return fmt.Sprintf("%dd ago", int(d.Hours()/24))
	}
}

func truncate(s string, n int) string {
	r := []rune(s)
	if len(r) <= n {
		return s
	}
	return string(r[:n-1]) + "…"
}
