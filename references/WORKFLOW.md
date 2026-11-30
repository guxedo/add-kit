# WORKFLOW — ADD Dev loop detail

The executable loop lives in `skills/add-dev/SKILL.md`. This document is the rationale and the edge cases.

## Why GitHub is the source of truth

Sessions end, machines change, agents change. Anything not on GitHub is lost. Therefore:

- **Specs** = committed `docs/specs/<slug>.md` files for Medium/High work (linked from the issue), issue `## Spec` sections for lighter work. Never spec-only-in-chat.
- **Queue** = project board (Status + Priority). The frontier query is mechanical: open + `ready-for-agent` + unassigned + unblocked.
- **Memory** = merged PRs, closed issues, `docs/` decisions. Agents resume by reading, not by being told.
- **Gate** = the repo's own test suite. No separate "workflow tests" — the product's tests ARE the verification.

## Ticket states

```
needs-triage ──▶ needs-info ──▶ ready-for-agent ──▶ (claimed) ──▶ PR ──▶ Done
                     ▲                                              │
                     └────────── blocked / questions ───────────────┘
```

- `needs-triage`: raw intake, maintainer evaluates.
- `needs-info`: waiting on a human answer — agents skip these.
- `ready-for-agent`: fully specified, acceptance criteria present, tests implied — agents may claim.
- `ready-for-human`: specified but requires human implementation (access, judgment, hardware).
- `wontfix`: closed as not planned.

## Blocking edges

Two mechanisms, prefer native:

1. **Native issue dependencies** (GitHub sub-issues + blocked-by): `gh api repos/<o>/<r>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>`.
2. **Fallback**: `Blocked by: #N, #M` line at the top of the child body. A ticket is unblocked when every blocker is closed.

## Epics

Large efforts get one epic issue (label `enhancement` or a dedicated `epic` label if the repo has one) with children as sub-issues (`gh issue edit <parent> --add-sub-issue <child>`). The board shows sub-issue progress natively.

## Session resume protocol

Any agent, any machine, cold start:

```bash
gh auth status                    # must be authed
cd <repo> && git pull             # latest main
gh issue list --label ready-for-agent --state open
# pick frontier → claim → implement → test → PR
```

Total context needed: repo conventions file + the issue body + the spec file it links (if any). Nothing else.

## Adoption maturity

ADD is composable — a repo adopts the parts that earn their keep. Three levels, each optional:

- **L1 — Tracker**: `add-init` only. Triage labels, project board, `docs/agents/` conventions, entrypoint section. The loop works with plain issue bodies as specs.
- **L2 — Specs**: + `add-spec` / `add-tickets`. Numbered REQ/AC contracts in `docs/specs/` or issue sections, ticket breakdowns with blocking edges.
- **L3 — Governance**: + `add-architecture` (repo-local architecture skill + living doc) and `add-review` (fresh-eyes review gates).

A repo at L1 is fully functional; levels describe capability, not compliance. Repos can sit at any level indefinitely — proportionality applies to the workflow itself.

## Spec and decomposition

Issues are the spec surface, but not every issue arrives fully specified:

- **`add-spec`**: authors/revises the spec — a committed `docs/specs/<slug>.md` for Medium/High work (versioned with the code, diff-able in PRs) or a `## Spec` section on the issue for lighter cases (REQ/AC IDs, non-goals, open questions; EARS-style phrasing recommended for event-driven requirements). Runs the drift loop (ADDED/MODIFIED/REMOVED deltas need explicit approval). The issue links to the spec file and carries status/session state — never two divergent copies. Bridges Pocock `to-spec` when installed.
- **`add-tickets`**: decomposes an *approved* spec into a **ticket breakdown** — child issues ("tickets") with native blocked-by edges, each referencing the spec path and the REQ/AC it satisfies. Bridges Pocock `to-tickets`. Proportional — trivial work stays as plan steps.

Both treat GitHub mutations as protected actions (preview + approval). See `skills/add-spec/SKILL.md` and `skills/add-tickets/SKILL.md`.

### Artifact naming (canonical vocabulary)

| Concept | add-kit name | Where it lives |
|---|---|---|
| Spec (Medium/High) | **spec file** `docs/specs/<slug>.md` | Repo, versioned with code |
| Spec (Low/Medium-light) | **`## Spec` section** | Issue body |
| Tracker entry | **issue** (epic or ticket) — links to the spec | GitHub |
| Decomposition output | **ticket** (child issue); the set is a **ticket breakdown** | GitHub sub-issues |
| Blocking relation | **blocked by** | Native issue dependency (+ `Blocked by:` fallback line) |
| Session memory | **session state** comment | Issue comment (`## Session state`) |
| Scope/reasoning estimate | **size** (`XS`–`XL`) + **effort** (`low`/`medium`/`high`) | Body lines on tracking issues and tickets; size mirrored to the board's Size field |
| Ticket branch | `<type>/<issue>-<slug>` unless the repo has its own convention | Git branch (`docs/agents/code-review.md`) |

There is no `tasks.md`: a ticket IS the task — a live tracker object with its own body, labels, assignee, board card, comments and edges, not a checkbox in a file. Status comes from GitHub (open/closed, board column), never from `[x]` marks.

## What this workflow is NOT

- Not a replacement for the repo's engineering conventions — those live in AGENTS.md/CLAUDE.md and always win.
- Not autonomous merging by default. Humans approve merges — or explicitly approve enabling GitHub auto-merge (`gh pr merge --auto`), which still respects branch protection (required checks + approvals gate the actual merge).
