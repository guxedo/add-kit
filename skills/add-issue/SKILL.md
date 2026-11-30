---
name: add-issue
description: Use when an approved spec needs a GitHub issue — publishes the spec as a tracker entry (link, labels, session state). The spec is the input; the issue is its vehicle. No spec work happens here.
---

# ADD Issue — publish a spec to the tracker

Takes an **approved spec** and creates the GitHub issue that tracks it. This skill does no spec authoring — `add-spec` is the spec-creator; `add-issue` is the publisher. The issue is the spec's vehicle: it links the spec, carries status and session state, and feeds the board.

## Input

One of:

- A committed spec file (`docs/specs/<slug>.md`, status `approved`)
- A spec section on a draft/discussion issue
- An approved spec discussed in chat that needs a home

If no approved spec exists, STOP and route to `add-spec` first — issues born without specs are `needs-triage` raw intake, which is a different path (see below).

## Flow

### 1. Resolve the spec

- Spec file: read it, confirm `status: approved` (draft specs get sent back to `add-spec`).
- Verify it has the contract: Problem, REQ-###, AC-###, Non-goals, Open questions resolved or explicitly deferred.

### 2. Dedup check

`gh issue list --search "<spec title keywords>" --state open` — if a tracking issue already exists, update/link it instead of creating a twin.

### 3. Create the issue

```bash
gh issue create --title "<spec title, imperative>" --body "<tracker body>" --label <labels>
```

Tracker body shape — the issue points at the spec, it does NOT duplicate it:

```markdown
Spec: docs/specs/<slug>.md        (or: spec below)

Size: S                           (XS / S / M / L / XL — scope estimate)
Effort: medium                    (low / medium / high — reasoning hint; harness maps it if supported)

## Summary
<2-3 lines: problem + what the spec commits to>

## Session state
Status: specced — awaiting triage/ready-for-agent.
```

`Size` is scope (how much work), `Effort` is reasoning depth (how hard the thinking) — a one-line CSS fix is `XS`/`low`, a cross-module refactor is `XL`/`high`. Effort is a hint for harnesses that route models by capability; agent-agnostic by design — never name a specific model.

If the spec only exists in chat, this skill may write it to `docs/specs/<slug>.md` first (committing follows protected-action policy) so the issue always links a durable artifact — never an issue body that IS the spec for Medium/High work.

### 4. Labels — honest placement

- `needs-triage` — default; human decides entry.
- `ready-for-agent` — only if spec is approved AND user confirms it's implementation-ready.
- Never `needs-info` here — that label belongs to intake, not publishing.

### 5. Report

Issue URL + lane + next step (`add-tickets` to decompose, or leave in triage).

## Raw intake (no spec yet)

If the user describes work with no spec at all, this skill does NOT interview — it creates a minimal `needs-triage` issue preserving the original report verbatim and routes to `add-spec` when triaged. Spec authoring is `add-spec`'s job, always.

## Rules

- `gh issue create` is a protected action: preview exact title/body/labels, get approval.
- Never duplicate spec content into the issue body — link or summarize. Two divergent copies is the failure mode `add-spec` already guards against.
- Epic-scale specs: this skill creates the parent issue; `add-tickets` creates the children.
