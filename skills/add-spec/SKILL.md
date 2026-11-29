---
name: add-spec
description: Author or revise a durable spec for a GitHub issue — the WHAT (numbered, verifiable requirements), never the HOW. Use when a ticket needs a real spec before implementation, when refining an issue body, or when spec drift is detected mid-work.
---

# ADD Spec — spec authoring for GitHub issues

The spec lives **on the GitHub issue** — body for the WHAT, comments for amendments. Never spec-only-in-chat. This skill is the GitHub-native counterpart of spec-driven workflows: it can drive the installed Pocock `to-spec` skill as a bridge, or run its own lightweight interview when that skill isn't installed.

## When to spec

Match effort to risk (same lanes as `add-dev`):

- **Low**: skip this skill — a clear issue body with acceptance criteria is the spec.
- **Medium**: spec section inside the issue body (`## Spec`).
- **High** or ambiguous: dedicated spec — still on the issue (pinned comment or `docs/specs/<slug>.md` if the repo has that convention; check `docs/agents/`).

## Preflight (fail closed)

1. Identify the target issue (`gh issue view <n>`). If none exists, create one first (`gh issue create`, label `needs-triage`) — specs attach to issues, never to chat.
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

- New spec: `gh issue edit <n> --body "<full body with spec section>"` — preserve existing body content, append/rewrite the spec section only. Show the diff intent before writing if the body already has content.
- Revision: same mechanism; keep REQ/AC IDs stable — never renumber silently.
- Verify after writing: `gh issue view <n>` and confirm the spec section rendered.

## Spec drift loop

Trigger: mid-work discovery, review feedback, or grilling that may change scope/behavior/acceptance criteria.

1. STOP dependent work.
2. Classify the finding: `requirement change` / `design` / `test-only` / `naming` / `unclear`.
3. Propose a minimal **ADDED / MODIFIED / REMOVED** delta with impacted REQ/AC IDs.
4. Get **explicit user approval** before editing material requirements. Understanding, hypotheses, review comments and test results are never approval.
5. After approval: update the issue, comment the decision, tell `add-dev` to re-validate affected work. Cosmetic feedback does not touch the spec.

## Gate

End every run at a decision gate: spec written → offer `grilling` (if installed) to stress-test, `add-tickets` to decompose, mark `ready-for-agent`, or stop. Never advance automatically.
