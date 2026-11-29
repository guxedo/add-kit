# Changelog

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
