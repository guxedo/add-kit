---
name: add-init
description: Bootstrap an existing repository with ADD Kit conventions — triage labels, GitHub project board, docs/agents/ convention files and an AGENTS.md/CLAUDE.md section. Invoke when a repo has no issue-tracker conventions or the user asks to make a repo agent-ready.
---

# ADD Init — make a repo agent-ready

Idempotent setup for the ADD Kit conventions on any GitHub repo. Safe to re-run: never overwrites existing files, never duplicates labels/projects.

Prefer the script: `scripts/add-init.sh <owner/repo>` does everything below non-interactively. This skill documents what it does and handles the judgment calls.

## What gets created

### 1. Triage labels

```
needs-triage   Maintainer needs to evaluate this issue
needs-info     Waiting on reporter for more information
ready-for-agent  Fully specified, ready for an AFK agent
ready-for-human  Requires human implementation
wontfix        Will not be actioned
```

`gh label create <name> --repo <owner/repo>` — skip if it exists.

### 2. GitHub project board

User-level project titled after the repo, fields:

- **Status** (single select): `Todo`, `In Progress`, `Done`
- **Priority** (single select): `High`, `Medium`, `Low`

New projects already include Status — verify its options; add Priority if missing. Repo issues are NOT auto-added; add them as work is planned (`gh project item-add`).

### 3. Convention docs (`docs/agents/`)

Copy from `templates/agents/` — never overwrite if present:

- `issue-tracker.md` — how issues/specs/tickets live on GitHub, `gh` command reference, sub-issues, blocking edges.
- `triage-labels.md` — canonical label mapping.
- `code-review.md` — PR/review conventions (English, tests as gate).

### 4. Agent entrypoint

- If `AGENTS.md` exists: append an "Agent skills / conventions" section pointing to `docs/agents/` if not already there.
- If only `CLAUDE.md` exists: same, in that file.
- If neither: create `AGENTS.md` from `templates/AGENTS.md.snippet`.

### 5. Report

Print: repo URL, project URL, labels created/skipped, files written/skipped. Then suggest the first epic issue.

## Judgment calls

- **Repo has existing labels/issues**: don't touch them; only add missing convention labels.
- **Repo already has a project**: reuse it; only add missing fields.
- **Monorepo**: conventions go at the root; per-package AGENTS.md files are out of scope.
- **Private vs public**: works for both; `gh` uses the caller's auth.

## After init

The repo is ready for `add-dev`. First step: create the epic issue for the current effort and add it + children to the board.
