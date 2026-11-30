---
name: add-spec
description: Use when a GitHub ticket needs a real spec before implementation, a spec needs revising, or drift is found mid-work — writes a docs/specs/ file or an issue spec section with numbered, verifiable REQ/AC.
---

# ADD Spec — spec authoring for GitHub issues

The spec lives in the **repo** (`docs/specs/<slug>.md`, versioned with the code) for Medium/High work, or as a `## Spec` section on the GitHub issue for lighter cases — the issue always links to it and carries status. Never spec-only-in-chat. This skill is the GitHub-native counterpart of spec-driven workflows: it can drive the installed Pocock `to-spec` skill as a bridge, or run its own lightweight interview when that skill isn't installed.

## When to spec — and where it lives

Match effort to risk (same lanes as `add-dev`):

- **Low**: skip this skill — a clear issue body with acceptance criteria is the spec.
- **Medium**: `## Spec` section inside the issue body, **or** `docs/specs/<slug>.md` if the repo already uses that convention (check `docs/agents/` and existing `docs/specs/`).
- **High** or ambiguous: **`docs/specs/<slug>.md` committed to the repo** — versioned with the code, diff-able in PRs, reviewable by `add-review`. The issue body links to it and keeps status/session state. Prefer landing the spec file in the implementation PR, or a small docs PR first if it needs approval before coding.

The spec file is canonical once it exists; the issue is the tracker entry that points at it. Never keep two divergent copies — if both exist, the file wins and the issue section becomes a summary + link.

## Preflight (fail closed)

1. Identify the target issue (`gh issue view <n>`). If none exists, create one first via `add-issue`'s raw-intake path (`needs-triage`, original report verbatim; `gh issue create` is protected — preview + approval) — specs attach to issues, never to chat. **The issue exists before the spec, never after**; once the spec is approved, `add-issue` publishes it onto that same issue.
2. Check whether Pocock `to-spec` is installed: look for `to-spec/SKILL.md` under the agent's skills dirs (`~/.agents/skills`, `~/.claude/skills`, `~/.config/devin/skills`, repo `.agents/skills/` — wherever the harness scans). If found, read it fully and **bridge**: follow its methodology, override only the output contract below, and report provenance (upstream path + sha256). If missing, run the built-in interview — do not reconstruct Pocock's skill from memory.
3. Read repo conventions (`AGENTS.md`/`CLAUDE.md`, `docs/agents/`) — they win.

## Spec contract

Whatever the source, the spec on the issue must contain:

- **Problem**: what and why, in one paragraph.
- **Requirements**: numbered, stable IDs `REQ-001`, `REQ-002`… each binary-verifiable. For event-driven or conditional requirements, prefer EARS-style phrasing — `WHEN <trigger>, THE system SHALL <response>` / `IF <condition>, THEN …` / `WHILE <state>, …` — it removes temporal ambiguity; it's a recommended convention, not mandatory.
- **Acceptance criteria**: `AC-001`… mapped to REQs, Given/When/Then where useful.
- **Non-goals**: explicit out-of-scope.
- **Open questions**: unresolved items — these block `ready-for-agent`, not implementation of the resolved parts.

The spec is the **WHAT**, not the HOW. Implementation detail lives in the PR.

## Writing it

**Spec file** (`docs/specs/<slug>.md`):

- Create the file in the repo working tree. Committing follows the repo's rules and the protected-action policy — preview the exact `git add`/`commit`/`push` (or PR) and get approval first.
- File header: title, status (`draft` → `approved`), `Issue: #<n>` (the tracking issue — always known, see Preflight 1), date.
- While the file isn't merged to base, the issue's `Spec:` line says where it is (`— in PR #<pr>` / `— on branch <b>`); remove the suffix once it lands.
- Slug: short kebab-case derived from the issue title.

**Issue section** (`## Spec` in body):

- `gh issue edit <n> --body "<full body with spec section>"` — preserve existing body content, append/rewrite the spec section only. When a spec file exists, the section holds a one-line pointer (`Spec: docs/specs/<slug>.md`) plus any issue-local acceptance notes.
- **Preserve the reporter's voice**: when normalizing an existing issue, never silently overwrite the original report — keep it verbatim under a `## Original report` heading (or blockquote) so intent, tone and context survive restructuring. The spec section is additive; the report is evidence.
- Show the diff intent before writing if the body already has content.

**Both**: keep REQ/AC IDs stable across revisions — never renumber silently. After writing, verify (`gh issue view` / read the file back) and update the issue's `## Session state` comment if one exists.

## Spec drift loop

Trigger: mid-work discovery, review feedback, or grilling that may change scope/behavior/acceptance criteria.

1. STOP dependent work.
2. Classify the finding: `requirement change` / `design` / `test-only` / `naming` / `unclear`.
3. Propose a minimal **ADDED / MODIFIED / REMOVED** delta with impacted REQ/AC IDs.
4. Get **explicit user approval** before editing material requirements. Understanding, hypotheses, review comments and test results are never approval.
5. After approval: update the spec file (the diff IS the reviewable record) and/or issue section, comment the decision on the issue, tell `add-dev` to re-validate affected work. Cosmetic feedback does not touch the spec.

## Gate

End every run at a decision gate: spec written → offer `grilling` (if installed) to stress-test, `add-tickets` to decompose, mark `ready-for-agent`, or stop. Never advance automatically.
