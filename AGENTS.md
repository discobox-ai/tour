# Repository Guidelines

## Project Structure

- The tour is one Bash script, `.discobox/scripts/pre-harness`: discobox runs
  it in a box's primary terminal before the harness. `README.md` is what its
  users read.
- The whole checkout is in every `discobox run discobox-ai/tour` box, and a
  user's agent starts in it and reads this file. Nothing that runs on its own
  goes in `.discobox/`: no hooks, no services (see the waivers in
  `.repocheck.yaml`). Agent config (this file, skills under
  `.agents/skills/`) is read by a user's agent too: keep it to working on the
  tour; see `DESIGN.md`.
- Root module `github.com/discobox-ai/tour` holds only the Go tools
  (`go tool task`, `repocheck`, `repovet`, `golangci-lint`, `watchnbuild`) and
  the smoke tests. There is no binary.
- `test`: Go smoke tests that run the script's paths that need no terminal.
- `docs`: ADRs (`docs/adr`).
- `DESIGN.md` / `REVIEW.md`: design and review notes.

## Shared Libraries

<!-- repostd:shared-libraries -->
Look in [`github.com/discobox-ai/x`](https://github.com/discobox-ai/x)
before writing a generic helper: file locks, durable writes, front matter,
git, server configuration, server-sent events, IDs and more are there
already. Its README lists every package in a line; `go doc
github.com/discobox-ai/x/<pkg>` shows one. Take it with `go get
github.com/discobox-ai/x@main`.

Code moves into `x` only once it is shared in fact: a second repository
needs it now, not someday. Until then it stays in this repository's
`internal/`. When it moves, it moves whole, with its tests, and every
repository that had a copy switches to it.
<!-- /repostd:shared-libraries -->

## Commands

Use Taskfile targets through the Go tool-managed `task` binary:

```bash
go tool task --list
go tool task build      # parse every shell script (bash -n)
go tool task test       # smoke-test the script (-race)
go tool task check      # golangci-lint, repovet, repocheck, shellcheck, actionlint
go tool task generate   # regenerate generated files
go tool task verify     # fmt, go.mod, generated and managed files are current
go tool task ci         # everything CI runs: verify, check, test
```

At the end of a code-changing task, run `go tool task ci`. It cannot drive
the full-screen tour, which needs a terminal: try a change to it by hand with
`.discobox/scripts/pre-harness --replay`. Add Taskfile
targets instead of documenting ad hoc commands here.

## Implementation Quality

Prefer proper structural changes over compatibility shims or narrow patches.

- Do not introduce optional interfaces for behavior the system requires. Add
  required methods to the core interface and update all implementations.
- Do not add wrapper types, adapter layers, or helper wrappers just to avoid
  touching callers. Change the call sites.
- Treat existing databases and persisted state as durable. Design schema
  changes with a safe upgrade path.
- When the correct fix crosses package boundaries, update the model,
  interfaces, implementations, tests, and call sites together.
- Keep abstractions justified by durable ownership or meaningful complexity
  reduction.

## Package Design Docs

`DESIGN.md` explains the design of a package and its subdirectories.
`REVIEW.md` holds its review notes: what to check and the pitfalls already
hit. Read both from the root down to every package you are changing or
reviewing; closer files override parents. When reviewing, a change that
breaks a `REVIEW.md` note is a finding.

Add a bullet to the closest `REVIEW.md` when you find something non-obvious a
future review should check, when the same mistake is made a second time, or
when you fix a regression. The bullet states the rule, then why. The author
writes it, in the change that fixes what prompted it; a reviewer that thinks
one is due says so in its comment. Keep both files short and directive,
describe current state only, and update them in the same change as the code.
See the `repostd` skill for the rules.

## Architecture Decision Records

`docs/adr` records decisions and the alternatives rejected. Write an ADR only
when a plausible alternative was rejected for a non-obvious reason, or
something was deferred with a condition for revisiting it. Land it as
`Proposed`; `Accepted` is the go-ahead. ADRs are immutable once shipped
against: supersede, never edit. See `docs/adr/README.md`.
