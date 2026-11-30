---
name: add-tickets
description: Use after add-spec when a spec is approved and the work splits into independently verifiable slices — creates vertical-slice child issues with native blocking edges.
---

# ADD Tickets — spec → GitHub sub-issues

Turns an approved spec into an epic + child issues on GitHub. GitHub-native: children are **sub-issues**, blockers are **native dependencies** — the board tracks progress automatically. Can bridge the installed Pocock `to-tickets` skill, or decompose directly.

## When to ticket

Only when decomposition adds value: independently testable vertical slices, meaningful dependencies, or coordination needs. A one-step or trivially verifiable change stays as plan steps in the issue — never create placeholder tickets to satisfy a template. Low-risk fast-lane work skips this entirely.

## Preflight (fail closed)

1. The parent spec must be **approved** — either a `## Spec` section on the issue or an approved `docs/specs/<slug>.md` the issue links to, signed off by the user. Unapproved spec → run `add-spec` first or stop. Never decompose assumptions.
2. Check Pocock `to-tickets`: `to-tickets/SKILL.md` under the agent's skills dirs. If found, read fully and **bridge** (follow its methodology, override only the output contract, report path + sha256). If missing, decompose directly with the contract below.
3. `gh auth status` must pass. Repo must be ADD-initialized (labels exist — run `add-init`'s script if not).

## Decomposition contract

Each child issue body:

- `Part of #<parent>` line at top.
- `Spec: docs/specs/<slug>.md` (or `Spec: #<parent> §Spec` when spec lives on the issue).
- Slice objective: one independently verifiable outcome.
- `Satisfies: REQ-###, AC-###` — traceability to the parent spec.
- Acceptance criteria specific to the slice.
- `Size: XS|S|M|L|XL` and `Effort: low|medium|high` lines (same vocabulary as `add-issue`) — per slice, not copied from the parent. Tickets are what agents pick up, so this is where the estimate matters most.
- `Blocked by: #N` line as fallback AND native dependency when possible.

Slices are **vertical** (end-to-end thin cuts), ordered, each mergeable on its own. Two-digit ordering prefix in titles (`01 — …`, `02 — …`) when sequence matters.

## Writing tickets (protected actions — preview, then approval)

`gh issue create` and sub-issue/dependency mutations are protected: show the exact commands and ticket list, get explicit approval, then run:

```bash
gh issue create --title "01 — <slice>" --label needs-triage --body "..."
gh issue edit <parent> --add-sub-issue <child>          # gh 2.94+
# older gh: gh api --method POST repos/<owner>/<repo>/issues/<parent>/sub_issues -F sub_issue_id=<child-db-id>
gh api --method POST repos/<owner>/<repo>/issues/<child>/dependencies/blocked_by -F issue_id=<blocker-db-id>
```

`<child-db-id>` / `<blocker-db-id>` are numeric **database ids** (`gh api repos/<owner>/<repo>/issues/<n> --jq .id`), not the `#number` or `node_id` — see `docs/agents/issue-tracker.md`.

- Label children `needs-triage` by default — a human triage pass promotes to `ready-for-agent`. If the user explicitly approves the decomposition as implementation-ready, `ready-for-agent` is acceptable — say which you used.
- Add children to the project board if one exists (`gh project item-add`) and set its **Size** field to the ticket's `Size:` (`gh project item-edit … --single-select-option-id <size-option>`; same ID lookup as `add-dev` CLAIM). Boards without a Size field: skip — the body line is still the source.
- Verify: `gh issue view <parent>` shows sub-issues; each child's `Blocked by` resolves.

## Drift

When the parent spec changes materially (add-spec drift loop), re-evaluate only impacted tickets and their dependency edges. Never rewrite approved tickets silently — propose the delta, get approval, edit.

## Gate

End at a decision gate: tickets created → offer to start the first unblocked slice via `add-dev`, adjust decomposition, or stop.
