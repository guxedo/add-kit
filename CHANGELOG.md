# Changelog

Versioning: semver from 1.0.0 on. A change to what a skill is *allowed to do* (guardrails, merge or delete behavior) is called out under **Behavior changes**; breaking ones bump the major.

## 1.4.0 — 2026-11-29

Fixes from the second repo review.

**Behavior changes**

- `add-pr` cleanup runs in a safe order: confirm `MERGED` on GitHub → switch to base and pull → delete the local branch. `-d` refused every squash/rebase merge; `-D` is now allowed **only** after GitHub confirms the merge. Before deleting the remote branch, the agent checks it with `ls-remote`, and deleting it stays protected.
- `add-pr` auto-merge preflight: checks `allow_auto_merge` (otherwise `--auto` fails) and offers manual merge when it's off. It never changes repo settings.
- Ticket branches follow one naming rule everywhere: the repo's convention, or the default `<type>/<issue>-<slug>`. The work-loop push authorization covers *the ticket branch* by role, not one hard-coded name. `revert` added to the branch types.

**Fixes**

- Spec ↔ issue ordering is defined: the tracking issue exists before or together with the spec, never after. `add-spec` creates the issue via `add-issue` raw intake when it's missing. `add-issue` updates the existing tracking issue instead of always creating one, and in create mode writes `Issue: #N` back into the spec header. While the spec is unmerged, the `Spec:` line names its PR or branch.
- `Size`/`Effort` also go on every `add-tickets` ticket. `add-init` creates a **Size** board field (XS–XL), and tickets set it.
- `add-init.sh` and the skill no longer diverge:
  - Exactly one entrypoint gets the section (AGENTS.md first, else CLAUDE.md, else a new AGENTS.md).
  - New `--pr-template` flag and `templates/pull_request_template.md` (Closes #, AC table, verification).
  - An existing PR template is never edited; the script reports whether it has `Closes #`.
  - The skill now runs the script instead of re-implementing it.
- `add-dev`: a `needs-info` hand-back releases the claim in its comment, so stale "Claimed by" comments can't linger.
- `add-pr`: out-of-scope findings become a `needs-triage` issue through a previewed, approved `gh issue create`.

## 1.3.1 — 2026-11-29

- `add-issue`: tracker body gains `Size:` (XS–XL scope estimate) and `Effort:` (low/medium/high reasoning hint, harness-agnostic — never names a model). Canonical vocabulary updated in WORKFLOW.md.

## 1.3.0 — 2026-11-29

- New skill `add-issue`: publishes an **approved spec** as a GitHub issue — the issue is the spec's vehicle (link, summary, session state, honest labels), never a duplicate of the spec. No spec authoring here; that's `add-spec`. Includes raw-intake path (verbatim report → `needs-triage`) and dedup check.
- `install.sh` SKILLS list now includes `add-issue` (8 skills total).

## 1.2.0 — 2026-11-29

Lifecycle hardening — durable evidence and cleanup for every transition:

- `add-dev` **claim protocol**: claiming now leaves a visible comment (`Claimed by <agent/harness>`) in addition to the assignee, and releases it with a `PR opened` comment — other agents can see who holds a ticket.
- `add-dev` **plan approval artifact**: Medium/High plan approvals are recorded as a `## Plan` comment on the issue (lane, scope, authorized actions) — chat approval evaporates, the comment is the audit trail.
- `add-pr` **post-merge cleanup**: safe-delete the merged local branch (`-d` only), verify remote branch removal, return to base + pull.
- `add-pr` **revert protocol**: bad merges go through a `revert/<issue>-<slug>` branch + revert PR + normal review loop — never force-push or direct commits to main.
- `add-init` **PR template step**: detects `.github/pull_request_template.md` and proposes (previewed, additive-only) the ADD sections — `Closes #N`, evidence, AC status; offers a minimal template when absent.

## 1.1.0 — 2026-11-29

- `add-pr` gained the explicit **review loop** protocol (`add-review` findings → fix → re-review on the delta → until clean or escalated) and the **auto-merge path**: after merge-readiness, the agent may propose `gh pr merge --auto` (preview + approval) so GitHub merges once branch protection passes — the delegable merge path; direct merges stay a protected human action.
- `WORKFLOW.md`, `code-review.md` template and `add-review` updated to match: merge = human approval or approved auto-merge, never silent agent merge.

## 1.0.0 — 2026-11-29

- New skill `add-pr`: the post-PR lifecycle — CI watch with backoff, review-comment triage (defect / spec-violation / style / question / out-of-scope), bounded fix loop (3 rounds then escalate), AC re-verification against the final diff, and a merge-readiness handoff. Merge stays a human protected action — supervised autonomy, never auto-merge. Completes the cycle: init → spec → tickets → dev → **pr** → merge.
- `install.sh` SKILLS list now includes `add-pr` (7 skills total).

## 0.9.1 — 2026-11-29

- `add-spec`: preserve the reporter's original wording (`## Original report`) when normalizing an issue body — restructuring never erases intent.
- `references/WORKFLOW.md`: new "Adoption maturity" section — L1 Tracker / L2 Specs / L3 Governance; composable levels, capability not compliance.
- `add-init` / `templates/agents/code-review.md`: optional naming grammar (branch/commit/PR tied to issue numbers) for repos with no convention of their own.

## 0.9.0 — 2026-11-29

- Rebrand: the methodology is now **Agents Do Development (ADD)** — agent-native, GitHub-native, spec-anchored, proportional gates. No repo or skill renames.
- README tagline: "The issue is the workflow." Description rewritten around ADD + agent-agnostic/GitHub-native positioning.
- `add-dev` skill description updated to the ADD naming.

## 0.8.0 — 2026-11-29

- `add-init.sh` fixes:
  - Idempotent on busy repos: labels are fetched once with a high limit (the gh default of 30 made existing labels look missing and aborted the run).
  - The project list no longer turns errors into "no projects", so it can't create a duplicate board; it fails closed with a hint about the `project` scope.
  - The project URL comes from the API, so it is right for org owners too.
  - The `<owner>/<repo>` placeholder is filled only in files the script creates; existing `docs/agents/*.md` and `.bak` files are no longer touched.
  - Flags work in any order; the AGENTS.md/CLAUDE.md section is appended without `sh -c` quoting.
  - `python3` is no longer required: JSON is parsed with `gh --jq`.
- `install.sh` fixes:
  - Skill-name collisions are reported, never overwritten silently: same name twice in one run, or an existing symlink to another source.
  - `externals.txt` accepts `|<commit-sha>` to pin a reviewed snapshot (`mattpocock-skills` is now pinned); unpinned packs warn.
  - `--uninstall` also removes the external-pack symlinks.
- `add-dev`: mutations are split into **work-loop actions** (claim, ticket branch, commits, pushing the ticket branch, opening the PR, `needs-info` hand-back), authorized by the approved plan, and **protected actions** (main, force, merge, close, deletes, out-of-scope), which still need preview + approval. Before this, every commit needed approval, which contradicted `ready-for-agent` being for AFK agents.
- `add-dev`: the SPEC step and the risk lanes now point to `docs/specs/<slug>.md` (the 0.5.0 spec model); concrete `gh project item-edit` ID lookup; Done relies on the project's built-in "Item closed" workflow.
- Spec model synced across `WORKFLOW.md`, `templates/AGENTS.md.snippet` and the `add-init.sh` conventions section.
- Skill descriptions now follow `SKILL-STYLE.md`: one line, under 250 chars, starting with the trigger ("Use when/before/after …"). Applies to the template `add-architecture` generates too.
- `add-architecture`: dropped an internal reference, added an end-of-run gate, and made `gh issue create` a previewed protected action.
- `add-tickets`: `--add-sub-issue` notes gh 2.94+ with an API fallback; ids are clarified as database ids.
- New `scripts/check.sh` + GitHub Actions workflow: shellcheck, skill-frontmatter rules, and VERSION vs CHANGELOG.

## 0.7.1 — 2026-11-29

- README: version badge now reads the latest GitHub tag (was hardcoded 0.3.0).
- README quickstart: `add-init.sh` path is now generic (`<path-to-add-kit-clone>`) instead of a machine-specific `~/workspace/...` path, plus the "run add-init" agent alternative.

## 0.7.0 — 2026-11-29

- New `references/HOOKS.md`: optional lifecycle hook patterns for ADD workflows — session-start frontier reminder, pre-compact session-state reminder, session-end hygiene, pre-push guardrail. Harness-agnostic, read-only by default, fail-silent.
- `add-dev` CONVERGE report can now be structured as a verification summary (build / typecheck / lint / tests / security / diff — PASS/FAIL/SKIP with evidence) when the repo defines multiple gates.
- `add-dev` session-state rule hardened: update `## Session state` before compacting, pausing or ending the session — a stale resume point is worse than none.

## 0.6.0 — 2026-11-29

- `add-dev` CONVERGE hardened: behavioral acceptance criteria now require execution evidence (ran test, observed command output, exercised flow). Static analysis alone rates `NOT_VERIFIED`, never `VERIFIED`.
- `add-review` gained dual-judge escalation mode for high-stakes reviews: two blind reviewers in parallel, verdict synthesis (Confirmed / Suspect / Contradiction), fix + re-judge, max 2 iterations then escalate to human.
- New `references/SKILL-STYLE.md`: authoring conventions for SKILL.md files (frontmatter, section order, hard rules, output contract, quality gate) — applies to add-kit skills and repo-local skills generated by `add-architecture`.

## 0.5.0 — 2026-11-29

- Spec model refined: Medium/High specs now live as committed `docs/specs/<slug>.md` files (versioned with the code, diff-able in PRs, reviewable by `add-review`); the GitHub issue stays the tracker entry linking to the spec and carrying status/session state. Low/Medium-light work keeps the `## Spec` issue section. Spec file wins over issue section when both exist — never two divergent copies.
- `add-tickets`: child issues now reference the spec path (`Spec: docs/specs/<slug>.md`) alongside `Satisfies: REQ-###, AC-###`.
- `add-spec`: EARS-style phrasing recommended (not mandatory) for event-driven/conditional requirements; canonical artifact vocabulary documented in WORKFLOW.md.

## 0.4.0 — 2026-11-29

- New skill `add-review`: fresh-eyes review of specs, plans and diffs via a context-isolated subagent. Assembles a review packet containing only the artifact + referenced sources — never the drafting conversation. Fails honestly on harnesses without subagent support.
- `install.sh` default skills dir changed to `~/.agents/skills` (cross-agent convention).

## 0.3.0 — 2026-11-29

- New skills `add-spec` and `add-tickets`: GitHub-native spec authoring (REQ/AC contract, drift loop) and spec→sub-issue decomposition with native blocking edges. Both bridge the installed Pocock `to-spec`/`to-tickets` skills when present, with built-in fallbacks.
- `add-dev` deepened with the generic workflow contracts: risk lanes (Low fast-lane / Medium / High), explicit decision gates, CONVERGE step (VERIFIED/PARTIAL/MISSING/NOT_VERIFIED per requirement before PR), protected-action guardrails (git + gh mutations need preview + approval), and `## Session state` issue comments for cross-machine resume.
- `add-architecture`: generated skill now writes to `.agents/skills/architecture/` (cross-agent convention) instead of `.devin/skills/`; registration pointers required in AGENTS.md/CLAUDE.md and any other agent entrypoints.

## 0.2.0 — 2026-11-29

- New skill `add-architecture`: generates a repo-local architecture skill + living design doc, detecting the real stack and proposing the right boundaries style.
- `install.sh --choose`/`--all` for external packs (0.1.1).

## 0.1.1 — 2026-11-29

- `install.sh`: added `--all` (all external packs) and `--choose` (interactive pack picker). Refactored pack install into a function; manifest parsing shared.

## 0.1.0 — 2026-11-29

- Initial release: `add-dev` workflow skill, `add-init` bootstrap skill, `scripts/add-init.sh`, templates, references.
