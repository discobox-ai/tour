# Review notes

- When `.discobox/scripts/pre-harness` changes anything the tour tells the
  user (a key, a button label, the completion marker, the replay flag, a
  `discobox` command it shows, or what it says about signing in), check every
  section of the README and change it with it. The README repeats what the
  tour shows, and nothing else keeps the two in step.
- Everything in this repository is in every tour user's box, in front of
  their agent. Check what a new top-level file, `.discobox/` entry or agent
  config (`AGENTS.md`, `.agents/skills/`) does or tells a user's agent:
  nothing in `.discobox/` may run on its own (no hooks or services). Why:
  bringing the repository to the standard (#8) generated a dev service and
  hooks that would have run Go tooling in every user's box.
