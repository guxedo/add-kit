---
name: add-init
description: Use when a repo has no issue-tracker conventions or the user asks to make it agent-ready — adds ADD Kit triage labels, a project board, docs/agents/ files and an AGENTS.md/CLAUDE.md section.
---

# ADD Init — make a repo agent-ready

Idempotent setup for the ADD Kit conventions on any GitHub repo. Safe to re-run: never overwrites existing files, never duplicates labels/projects.

**Run the script for the mechanical part** — `scripts/add-init.sh <owner/repo> [--dry-run] [--pr-template]` does steps 1–3 and 5 below, and step 4 when there is no PR template. Show its `--dry-run` output first, then run it for real. Don't re-implement those steps by hand: the script is the single implementation, and this skill only adds the judgment calls (step 4 on an existing template, the report).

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
- **Size** (single select): `XS`, `S`, `M`, `L`, `XL` — mirrors the `Size:` line `add-issue`/`add-tickets` write

New projects already include Status — verify its options; add Priority and Size if missing. Repo issues are NOT auto-added; add them as work is planned (`gh project item-add`).

### 3. Convention docs (`docs/agents/`)

Copy from `templates/agents/` — never overwrite if present:

- `issue-tracker.md` — how issues/specs/tickets live on GitHub, `gh` command reference, sub-issues, blocking edges.
- `triage-labels.md` — canonical label mapping.
- `code-review.md` — PR/review conventions (English, tests as gate, optional naming grammar when the repo has none).

### 4. PR template (if the repo has one)

If `.github/pull_request_template.md` (or `docs/` equivalent) exists, propose — with a previewed diff, never a silent overwrite — adding the ADD sections the workflow relies on, taken from `templates/pull_request_template.md`: `Closes #<issue>` line, AC status table, verification section. If the repo has no PR template, offer `templates/pull_request_template.md` as-is (the script's `--pr-template` flag); skip if the maintainer declines. Repo templates always win — ADD sections are additive, not replacements.

### 5. Agent entrypoint

Exactly one file gets the section:

- If `AGENTS.md` exists: append an "Agent conventions" section pointing to `docs/agents/` if not already there — even when `CLAUDE.md` also exists.
- If only `CLAUDE.md` exists: same, in that file.
- If neither: create `AGENTS.md` from `templates/AGENTS.md.snippet`.

### 6. Report

Print: repo URL, project URL, labels created/skipped, files written/skipped. Then suggest the first epic issue.

## Judgment calls

- **Repo has existing labels/issues**: don't touch them; only add missing convention labels.
- **Repo already has a project**: reuse it; only add missing fields.
- **Monorepo**: conventions go at the root; per-package AGENTS.md files are out of scope.
- **Private vs public**: works for both; `gh` uses the caller's auth.

## After init

The repo is ready for `add-dev`. First step: create the epic issue for the current effort and add it + children to the board.
