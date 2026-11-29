# ADD Kit

**Agent-Driven Development Toolkit** — human-led, agent-driven, spec-anchored.

An agent-agnostic, spec-anchored toolkit for AI-assisted software engineering: structured workflows, reusable skills, GitHub-native project conventions, and human oversight throughout the development lifecycle.

GitHub is the source of truth: **issues are specs, the project board is the queue, the test suite is the gate, PRs are the only way to `main`.** Works with any agent (Devin, Claude Code, Codex, OpenCode) on any machine — resume by reading GitHub, not session memory.

## Layout

```
add-kit/
  skills/
    add-dev/      # the workflow: resume → claim → implement → verify → converge → PR
    add-init/     # bootstrap a repo with ADD conventions
    add-architecture/ # stack review + repo-local architecture skill generation
    add-spec/     # author/revise issue specs (REQ/AC, drift loop; bridges to-spec)
    add-tickets/  # decompose approved specs into sub-issues (bridges to-tickets)
  templates/
    AGENTS.md.snippet
    agents/       # issue-tracker.md, triage-labels.md, code-review.md
    labels.txt    # canonical triage labels
  scripts/
    add-init.sh   # idempotent repo bootstrap (labels + project + docs)
  references/
    WORKFLOW.md             # loop rationale, ticket states, resume protocol
    THIRD-PARTY-SKILLS.md   # optional helper skills
  externals.txt   # optional third-party skill packs for --externals
  install.sh      # symlinks skills; --externals installs packs
```

## Install

```bash
git clone https://github.com/guxedo/add-kit && cd add-kit
./install.sh             # symlinks all add-* skills
./install.sh --externals # installs ALL packs in externals.txt
./install.sh --all       # same as --externals
./install.sh --choose    # interactive picker: choose which packs to install
./install.sh --dry-run   # preview
./install.sh --uninstall
```

`--externals`/`--all`/`--choose` clone each selected pack (depth 1) into `~/.local/share/add-kit/externals/` and symlink every `SKILL.md` it finds. Packs are optional helpers — ADD Kit works without them. Edit `externals.txt` to add/remove packs (`<name>|<git-url>` per line).

Requirements: `git`, `gh` (authenticated) for repo operations, `python3` for `add-init.sh`.

## Architecture governance

`add-architecture` generates a repo-local `architecture` skill + living `architecture.md` tailored to the actual stack — boundaries, domain language, stop conditions. See `skills/add-architecture/SKILL.md`.

## Initialize a repo

```bash
./scripts/add-init.sh owner/repo            # labels + project + report
# run from inside the target clone to also write docs/agents/ + AGENTS.md section
```

Creates: triage labels, a user-level project board (Status: Todo/In Progress/Done, Priority: High/Medium/Low), `docs/agents/` convention docs, and an agent-conventions section in `AGENTS.md`/`CLAUDE.md` — all idempotent.

## The loop (short version)

1. **Resume**: `gh issue list --label ready-for-agent` → pick unblocked, unassigned, highest priority.
2. **Claim**: assign self + card to In Progress.
3. **Implement**: issue body is the spec; branch `issue-N-slug`; never push to `main`.
4. **Verify**: repo's own test suite green — that IS the gate.
5. **Review**: PR in English with `Closes #N` + test evidence.
6. **Close**: card to Done on merge.

Full detail: `skills/add-dev/SKILL.md`, `references/WORKFLOW.md`.

## Status

v0.1.0 — GitHub-native, agent-agnostic, test-gated. In production on personal product repos.
