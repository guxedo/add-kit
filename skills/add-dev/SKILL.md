---
name: add-dev
description: Agent-Driven Development workflow for GitHub-centric repos. Resume work from GitHub issues and project boards, claim tickets, implement on branches, verify with the repo's test suite, and ship English PRs. Invoke when starting, continuing or reviewing work on a repo that follows the ADD Kit conventions (issues as specs, triage labels, project board).
---

# ADD Dev — GitHub-centric agent workflow

GitHub is the single source of truth: **issues are specs, the project board is the queue, tests are the gate, PRs are the only way to `main`.** Works with any agent (Devin, Claude Code, Codex, OpenCode) on any machine — state lives on GitHub, not in the session.

## Conventions (read first, every session)

Before doing anything, read the repo's own conventions — they win over this skill:

1. `AGENTS.md` / `CLAUDE.md` at repo root (may point to `docs/agents/*`).
2. `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md` if present.
3. If the repo has no such docs, it isn't ADD-initialized: offer `add-init` before starting ticket work.

Canonical triage labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.

## The loop

### 1. RESUME — find the frontier

```bash
gh issue list --state open --label ready-for-agent --json number,title,labels,assignees
```

A ticket is workable when ALL hold:

- Label `ready-for-agent` (fully specified) — `ready-for-human` and `needs-info` are NOT for agents.
- No assignee.
- No open blocker (native issue dependency or `Blocked by: #N` line in the body — check each is closed).
- Parent epic (if any) still open.

Pick the highest-priority unblocked ticket (project board Priority field, then issue order). If nothing qualifies, report the board state and STOP — do not invent work.

### 2. CLAIM — first write of the session

```bash
gh issue edit <n> --add-assignee @me
gh project item-edit ... --field-id <Status> --single-select-option-id <In Progress>
```

Move the project card to **In Progress**. If the board/field IDs aren't known, read them once via `gh project field-list` and cache in the session.

### 3. SPEC — the issue body is the contract

- The issue body + comments ARE the spec. If it's ambiguous or missing acceptance criteria, do NOT guess: comment the question, swap label to `needs-info`, unassign, and pick the next ticket.
- Implementation must satisfy every stated requirement. Anything not in the issue is out of scope.

### 4. IMPLEMENT — branch, never main

```bash
git checkout -b issue-<n>-<slug>
```

- Follow repo conventions (language of code/comments/docs per AGENTS.md — many ADD repos require English engineering + i18n user text).
- Small, reviewable diff. Prefer the repo's existing patterns over new abstractions.
- **Tests are the gate**: run the repo's own verification before opening the PR — its documented test command (e.g. `pnpm vitest run`, `pytest`, `go test ./...`), plus lint/typecheck if configured. All green or the PR doesn't open.
- Never commit secrets, never read `.env*` files (repo rules typically forbid it).

### 5. REVIEW — PR in English, references the issue

```bash
gh pr create --title "..." --body "..."
```

- PR title/body in **English** always, even if repo docs are bilingual.
- Body: `Closes #<n>` + summary + test evidence (commands run, results).
- Never push directly to `main`. Never merge your own PR unless repo rules say agents may.

### 6. CLOSE — board reflects reality

- On merge, ensure the card moves to **Done** (auto-close via `Closes #N` handles the issue; verify the board).
- Leave a short comment on the issue only if something non-obvious happened (decision, deviation, follow-up).

## New work (no ticket exists)

Specs never live only in chat. Before implementing anything new:

1. `gh issue create` with the spec (problem, requirements, acceptance criteria, test plan).
2. Label `needs-triage`; a human (or triage pass) promotes to `ready-for-agent`.
3. For multi-ticket efforts, create an epic issue and link children as sub-issues (`gh issue edit <parent> --add-sub-issue <child>`).

## Guardrails

- **Fail closed**: if `gh` auth, repo conventions or board state can't be verified, STOP and report — don't improvise process.
- **No silent scope**: discovering required extra work → new issue, not drive-by edits in the current PR.
- **Evidence over claims**: report only commands/tests that actually ran, with results.
- **Session independence**: assume zero context from previous sessions — GitHub issues, board and merged PRs are the memory. Optionally mirror durable decisions into `docs/` or ADRs per repo convention.
- **Human gates**: merging, releasing, force-pushing, deleting branches/issues, and anything destructive require explicit user approval.

## Optional third-party helpers

If installed, these Pocock-suite skills complement the loop — check availability before naming them:

- `wayfinder` — map issue + child tickets for large efforts.
- `to-tickets` — break a spec into tracer-bullet tickets with blocking edges.
- `to-spec` / `implement-spec` — spec authoring and spec-anchored implementation.
- `triage` — needs-triage → ready-for-agent promotion pass.
- `grilling` — stress-test a spec before marking it ready.

They are helpers, not requirements: the loop above works without them.
