---
name: verify-recipes
description: How to run and drive the tour (.discobox/scripts/pre-harness, a full-screen TUI) to observe a change, in tmux, and screenshot it.
---

# Verify the tour

The tour is one Bash script, `.discobox/scripts/pre-harness`, a full-screen
TUI. Run it in its own tmux server, with `HOME` pointed at a scratch
directory so its state (`~/.local/state/discobox-tour`) and the completion
marker don't touch the box's own:

```sh
V=<scratch dir>; mkdir -p "$V/home"
tmux -L tourv new-session -d -x 110 -y 34 \
  "env HOME=$V/home TERM=xterm-256color COLORTERM=truecolor \
   $PWD/.discobox/scripts/pre-harness --replay; sleep 600"
tmux -L tourv send-keys Enter          # Begin the tour
tmux -L tourv send-keys Down           # move in the chapter list (9 × Down: Audit)
tmux -L tourv send-keys Enter          # open the chapter; Enter again presses its focused button
tmux -L tourv capture-pane -p          # text; -e keeps the colours
tmux -L tourv kill-server
```

- `--replay` shows the tour even after a completion marker exists.
- The audit chapter makes real requests through the box's egress and reads
  them back with `discobox-access audit`. It sends four in turn, each up to
  8 s, then waits 1 s: up to ~33 s, plus any delay a shim adds. Capture only
  once the pane no longer shows "making requests…".
- To make curl in the box fail one way or another, put a `curl` shim first
  in `PATH` in the `env` above (run `/usr/bin/curl` for the rest).
- Screenshot: `capture-pane -e -p`, convert the ANSI to HTML (a few lines
  of Python handle SGR 0/1/7, 38;5, 48;5, 38;2), then
  `chromium --headless --no-sandbox --screenshot=out.png --window-size=1010,740 file://…html`.
  The box has `chromium`, no `freeze`/`termshot`.
- Before/after: `git show main:.discobox/scripts/pre-harness` into a scratch
  copy and drive that the same way.
