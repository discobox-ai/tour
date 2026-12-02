---
name: verify-recipes
description: How to run and drive the Discobox tour (.discobox/scripts/pre-harness), a full-screen Bash TUI, in an isolated tmux pane, and screenshot a chapter.
---

# Running the tour

The tour is one Bash script with no build. Run it in its own tmux server so it
can't touch the box's own session, with `--replay` so it shows even after the
box has completed it, and with `HOME` pointed at a scratch directory: `c`
(Continue) writes `$HOME/.local/state/discobox-tour/completed` even on a
replay, which would make the box's own launch skip the tour.

```sh
H=$(mktemp -d)
tmux -L verify new-session -d -s t -x 110 -y 40 \
  "HOME=$H COLORTERM=truecolor TERM=xterm-256color .discobox/scripts/pre-harness --replay; echo EXIT=\$?; sleep 600"
tmux -L verify capture-pane -p -t t          # read the screen
```

## Driving it

- `Enter` on the welcome screen begins the tour.
- `1`–`9` open that chapter (10–12 have no number key) and leave the focus
  on the chapter list. `Down`/`Up` move in the list.
- `Enter` on the list moves the focus into the chapter; `Enter` again presses
  its first button once it is in view, else it scrolls towards it. `Tab` moves
  to the next button.
- The first button is not always "Next". Ports ("Start a website") starts a
  web server that outlives the tour, Secrets and requests ("Create the demo
  request") files a real credential request in the owner's inbox, and Audit
  ("Make 4 requests") sends requests. The scratch `HOME` contains none of
  these: there, `Tab` to "Next" before `Enter`, and deny a stray demo request
  in the host's inbox.
- `q` exits (the pane then shows `EXIT=1`); `c` continues.
- `tmux -L verify resize-window -t t -x 60 -y 40` checks the narrow layout.
  Below 78 columns only the focused pane shows: press `Enter` on the list
  first to see the chapter text rewrapped.
- Clean up with `tmux -L verify kill-server`.

## Screenshot

`tmux -L verify capture-pane -e -p -t t > ch.ans` keeps the colours. The box
has no ANSI-to-image tool: convert the SGR codes (256-colour, truecolour, bold,
reverse) to an HTML `<pre>` with a short script kept outside the repository,
then `chromium --headless --no-sandbox --hide-scrollbars --window-size=1010,560
--screenshot=ch.png file://…/ch.html`.

## Gotchas

- Key text in prose is `{ctrl+a_h}` markup: `_` becomes a space and the key is
  drawn gold. Check a changed key renders gold, not literal braces.
- The keys the tour names can only be checked against a real console window
  (the host's), not in this pane: the tour draws text, it doesn't bind keys.
