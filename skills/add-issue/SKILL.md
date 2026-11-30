---
name: add-issue
description: Use when an approved spec needs publishing to its GitHub tracking issue — creates or updates the issue (spec link, size/effort, labels, session state), or files raw intake. No spec authoring here.
---

# ADD Issue — publish a spec to the tracker

Takes an **approved spec** and publishes it to its GitHub tracking issue — creating the issue if none exists yet, updating it if one does. This skill does no spec authoring — `add-spec` is the spec-creator; `add-issue` is the publisher. The issue is the spec's vehicle: it links the spec, carries status and session state, and feeds the board.

## Ordering rule (shared with `add-spec`)

**The tracking issue exists before or together with the spec — never after.** Normal path: raw intake issue (`needs-triage`) → `add-spec` writes the spec against it → `add-issue` publishes the approved spec onto that same issue. The create path below only exists for specs that were approved before any issue existed (e.g. agreed in chat); it creates the issue and immediately writes the issue number back into the spec header, so the spec ↔ issue link is always two-way.

## Input

One of:

- An approved spec file (`docs/specs/<slug>.md`, `status: approved`) — committed on base, or on a branch / open PR
- A spec section on a draft/discussion issue
- An approved spec discussed in chat that needs a home

If no approved spec exists, STOP and route to `add-spec` first — issues born without specs are `needs-triage` raw intake, which is a different path (see below).

## Flow

### 1. Resolve the spec

- Spec file: read it, confirm `status: approved` (draft specs get sent back to `add-spec`).
- Verify it has the contract: Problem, REQ-###, AC-###, Non-goals, Open questions resolved or explicitly deferred.

### 2. Dedup check

First the spec header: if it names a tracking issue (`Issue: #N`), that's the issue — go to step 3 in **update** mode. Otherwise `gh issue list --search "<spec title keywords>" --state open` — if a tracking issue already exists, update/link it instead of creating a twin.

### 3. Create or update the issue

```bash
gh issue create --title "<spec title, imperative>" --body "<tracker body>" --label <labels>   # create mode
gh issue edit <n> --body "<tracker body>" --add-label <labels>                                 # update mode — keep ## Original report
```

Tracker body shape — the issue points at the spec, it does NOT duplicate it:

```markdown
Spec: docs/specs/<slug>.md        (or: spec below; while unmerged: "— in PR #<pr>" / "— on branch <b>")

Size: S                           (XS / S / M / L / XL — scope estimate)
Effort: medium                    (low / medium / high — reasoning hint; harness maps it if supported)

## Summary
<2-3 lines: problem + what the spec commits to>

## Session state
Status: specced — awaiting triage/ready-for-agent.
```

`Size` is scope (how much work), `Effort` is reasoning depth (how hard the thinking) — a one-line CSS fix is `XS`/`low`, a cross-module refactor is `XL`/`high`. Effort is a hint for harnesses that route models by capability; agent-agnostic by design — never name a specific model.

If the spec only exists in chat, this skill may write it to `docs/specs/<slug>.md` first (committing follows protected-action policy) so the issue always links a durable artifact — never an issue body that IS the spec for Medium/High work.

**Spec location while unmerged.** `add-spec` usually lands the spec file in the implementation PR (or a small docs PR). Until that merges, the file isn't on base, so the `Spec:` line names where it lives (`— in PR #<pr>` / `— on branch <b>`); drop the suffix after merge. A link must always resolve.

**Write back.** In create mode, add `Issue: #<n>` to the spec file header right after creating the issue (a working-tree edit; it ships with the spec's commit). The spec and the issue always point at each other.

`Size` and `Effort` also go on every ticket `add-tickets` creates — tickets are what agents actually pick up. `Size` is mirrored to the board's **Size** field (created by `add-init`) so it can be filtered and sorted; `Effort` stays a body line (a hint, not a board field).

### 4. Labels — honest placement

- `needs-triage` — default; human decides entry.
- `ready-for-agent` — only if spec is approved AND user confirms it's implementation-ready.
- Never `needs-info` here — that label belongs to intake, not publishing.

### 5. Report

Issue URL + lane + next step (`add-tickets` to decompose, or leave in triage).

## Raw intake (no spec yet)

If the user describes work with no spec at all, this skill does NOT interview — it creates a minimal `needs-triage` issue preserving the original report verbatim and routes to `add-spec` when triaged. Spec authoring is `add-spec`'s job, always.

## Rules

- `gh issue create` / `gh issue edit` are protected actions: preview exact title/body/labels, get approval.
- Never duplicate spec content into the issue body — link or summarize. Two divergent copies is the failure mode `add-spec` already guards against.
- Epic-scale specs: this skill creates the parent issue; `add-tickets` creates the children.
