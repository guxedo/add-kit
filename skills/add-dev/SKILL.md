---
name: add-dev
description: Use when starting or continuing work on an ADD Kit repo (Agents Do Development) — resume the frontier, claim a ticket, implement on a branch, verify with the repo's tests, open a PR.
---

# ADD Dev — GitHub-centric agent workflow

GitHub is the single source of truth: **issues are specs, the project board is the queue, tests are the gate, PRs are the only way to `main`.** Works with any agent (Devin, Claude Code, Codex, OpenCode) on any machine — state lives on GitHub, not in the session.

## Conventions (read first, every session)

Before doing anything, read the repo's own conventions — they win over this skill:

1. `AGENTS.md` / `CLAUDE.md` at repo root (may point to `docs/agents/*`).
2. `docs/agents/issue-tracker.md` and `docs/agents/triage-labels.md` if present.
3. If the repo has no such docs, it isn't ADD-initialized: offer `add-init` before starting ticket work.

Canonical triage labels: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`.

## Risk lanes — classify at claim, state it in a comment

| Lane | When | Path |
|---|---|---|
| **Low** (fast lane) | Typo, config, trivial fix, small scoped change | Single short gate: summarize + plan + "approve / adjust / stop". Spec optional; analyze/converge run inline. |
| **Medium** | Feature with clear scope, touches multiple files | Spec file `docs/specs/<slug>.md` or `## Spec` issue section (`add-spec` decides); test mapping in plan; REQ/AC IDs. |
| **High** | Ambiguous requirements, architecture/data/security impact, multi-service | Committed spec file `docs/specs/<slug>.md` + `add-tickets` decomposition; explicit test strategy; traceability. |

Re-classify upward when new evidence raises risk. Never create every optional artifact — proportionality is the point.

## Decision gates

The loop has explicit gates; only an explicit user choice advances:

1. **Claim gate**: ticket understood well enough to implement? If not → `needs-info`, move on.
2. **Plan gate** (required for Medium/High, single short gate for Low): present plan + risk lane + the **work-loop actions** it authorizes (see Guardrails), STOP. On approval for Medium/High, record it durably — comment the approved plan summary on the issue (`## Plan` comment: lane, scope, authorized actions). Approval in chat evaporates; the issue comment is the audit trail.
3. **Implementation**: approval of the plan covers the work-loop actions for this ticket — routine iterations inside approved scope need no re-approval. Material scope/architecture change → STOP, present findings, request renewed approval.
4. **Converge gate**: before opening the PR, report per-requirement status (below) and STOP if anything is PARTIAL/MISSING without an explicit decision.
5. **Merge**: always human unless repo rules delegate it.

Present choices as actions and outcomes ("implement", "revise plan", "stop"), not internal skill names.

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
# Move the card to In Progress — item-edit needs the item, project node, field and option IDs:
gh project item-list <project-number> --owner <owner> --format json --jq '.items[] | select(.content.number == <n>) | .id'
gh project view <project-number> --owner <owner> --format json --jq .id
gh project field-list <project-number> --owner <owner> --format json --jq '.fields[] | select(.name == "Status")'
gh project item-edit --id <item-id> --project-id <project-node-id> --field-id <status-field-id> --single-select-option-id <in-progress-option-id>
```

Read the IDs once per session. Claiming is a work-loop action: a request to work the frontier ("continue work on this repo") authorizes claiming one ticket at a time.

The claim is visible, not just the assignee — leave a claim comment so other agents/humans see who holds it:

```bash
gh issue comment <n> --body "Claimed by <agent/harness> (<session-id or date>) — working the frontier."
```

Release it when the PR opens (the assignee can stay or move to the reviewer — repo convention wins):

```bash
gh issue comment <n> --body "PR opened: #<pr>. Releasing claim."
```

### 3. SPEC — the spec is the contract

- The spec is the linked spec file (`docs/specs/<slug>.md`, canonical when it exists) or the issue body + comments. If it's ambiguous or missing acceptance criteria, do NOT guess: comment the question **and release the claim in the same comment** (`Releasing claim — needs info: <question>`), swap label to `needs-info`, unassign, and pick the next ticket (work-loop actions — no extra approval). A claim is only ever released by a comment: `PR opened` or `needs-info`.
- Implementation must satisfy every stated requirement. Anything not in the spec is out of scope.

### 4. IMPLEMENT — branch, never main

```bash
git checkout -b <type>/<n>-<slug>     # e.g. feat/42-dark-mode
```

Branch name: the repo's own convention wins (AGENTS.md / `docs/agents/code-review.md`); without one, use the default grammar `<type>/<issue-number>-<slug>` from `code-review.md`. Whatever the name, it is **the ticket branch** — the one you created for this ticket — and that's what the work-loop actions below cover.

- Follow repo conventions (language of code/comments/docs per AGENTS.md — many ADD repos require English engineering + i18n user text).
- Small, reviewable diff. Prefer the repo's existing patterns over new abstractions.
- **Tests are the gate**: run the repo's own verification before opening the PR — its documented test command (e.g. `pnpm vitest run`, `pytest`, `go test ./...`), plus lint/typecheck if configured. All green or the PR doesn't open.
- Never commit secrets, never read `.env*` files (repo rules typically forbid it).

### 4b. CONVERGE — verify against the spec before the PR

Compare the actual diff + observed test results to the issue's requirements/ACs. Report per requirement:

- `VERIFIED` — evidence exists (test name, command output).
- `PARTIAL` — some criteria met, gap identified.
- `MISSING` — required behavior absent.
- `NOT_VERIFIED` — couldn't check (never imply coverage you didn't run).

Passing tests do not prove spec compliance; static inspection does not prove behavior. **Behavioral acceptance criteria require execution evidence** — a test that ran, a command whose output was observed, a flow exercised end-to-end. Static analysis alone rates `NOT_VERIFIED`, never `VERIFIED`. If the repo lacks a way to exercise a behavior, say so and flag it — do not upgrade the rating anyway.

Classify each gap: implementation defect / missing test / plan gap / candidate new requirement (→ `add-spec` drift loop) / ambiguity. Never rewrite the spec to excuse a defect, never auto-expand scope.

Structure the CONVERGE report as a verification summary when the repo defines multiple gates — build, typecheck, lint, tests, security checks, diff review — each with PASS/FAIL/SKIP and evidence. SKIP is honest; FAIL blocks the PR.

### 5. REVIEW — PR in English, references the issue

```bash
gh pr create --title "..." --body "..."
```

- PR title/body in **English** always, even if repo docs are bilingual.
- Body: `Closes #<n>` + summary + test evidence (commands run, results).
- Never push directly to `main`. Never merge your own PR unless repo rules say agents may.

### 6. CLOSE — board reflects reality

- On merge, `Closes #N` closes the issue and the project's built-in "Item closed → Done" workflow (on by default in new projects) moves the card. At the start of the next session, check that recently closed tickets show **Done**; fix stragglers with `gh project item-edit`.
- Leave a short comment on the issue only if something non-obvious happened (decision, deviation, follow-up).

## New work (no ticket exists)

Specs never live only in chat. Before implementing anything new:

1. `gh issue create` with the spec (problem, requirements, acceptance criteria, test plan).
2. Label `needs-triage`; a human (or triage pass) promotes to `ready-for-agent`.
3. For multi-ticket efforts, create an epic issue and link children as sub-issues (`gh issue edit <parent> --add-sub-issue <child>`).

## Guardrails

Mutations fall in two tiers. Both apply to subagents and scripts too.

**Work-loop actions** — authorized for the current ticket by the approved plan (or the Low-lane gate); the claim itself is authorized by the request to work the frontier. List them in the plan so the approval is explicit; no per-command approval after that:

- Claim: assign yourself, move the card to In Progress.
- Create the ticket branch (repo naming convention, default `<type>/<n>-<slug>`); `git add`, `git commit` on it.
- `git push -u origin <ticket-branch>` (the ticket branch only, never `--force`).
- `gh pr create` for that branch; comments on this ticket and its PR.
- `needs-info` hand-back: comment (question + claim release), relabel, unassign.

**Protected actions** — **preview the exact command + targets, get explicit approval, then STOP**. Approval for one action never grants another:

- Anything touching `main` or another branch you didn't create for this ticket: push, merge, reset.
- Force-push, rebases of pushed commits, history rewrites, deletes (branches, files outside the diff, issues, labels).
- `gh pr merge/close`, `gh issue close/reopen`, issues other than the current ticket (create/edit), label definitions, sub-issue/dependency changes, project fields.
- Anything outside the approved plan's scope.

When in doubt, treat it as protected. A repo's own rules (AGENTS.md) can move actions between tiers — they win.

Other guardrails:

- **Fail closed**: if `gh` auth, repo conventions or board state can't be verified, STOP and report `GUARDRAIL_BLOCKED` — don't improvise process.
- **No silent scope**: discovering required extra work → new issue, not drive-by edits in the current PR.
- **Evidence over claims**: report only commands/tests that actually ran, with results. Never claim tests, commits or artifacts that did not happen.
- **Session independence**: assume zero context from previous sessions — GitHub issues, board and merged PRs are the memory. For long efforts, leave a `## Session state` comment on the issue (frontier, decisions, resume point) so any agent on any machine continues cold. **Update it before compacting context, pausing, or ending the session** — a stale resume point is worse than none.
- **Human gates**: merging, releasing, and anything destructive require explicit user approval.

## Optional third-party helpers

If installed, these skills complement the loop — check availability before naming them:

- `add-spec` — author/revise the issue spec (REQ/AC, drift loop). Bridges Pocock `to-spec` when present.
- `add-tickets` — decompose an approved spec into sub-issues with blocking edges. Bridges Pocock `to-tickets`.
- `add-architecture` — stack review and repo-local architecture skill generation.
- `wayfinder` — map issue + child tickets for large efforts.
- `triage` — needs-triage → ready-for-agent promotion pass.
- `grilling` / `grill-with-docs` — stress-test a spec or plan before approval.

They are helpers, not requirements: the loop above works without them.
