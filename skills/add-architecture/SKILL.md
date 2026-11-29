---
name: add-architecture
description: Use when reviewing a repo's stack, asked "what stack should I use", or setting up architecture governance — detects the stack, proposes or designs options with the user, writes a repo-local architecture skill + living doc.
---

# ADD Architecture — architecture advisor + skill generator

Produces a **repo-local** architecture skill tailored to the real codebase or the user's goals — never a one-size-fits-all template. The generated skill lives in the repo at `.agents/skills/architecture/` — the cross-agent skills convention (Claude Code, Codex, Devin, Cursor and others discover it) — so it travels with the repo, is versioned with the code, and works regardless of which agent opens the project. Do NOT write it under `.devin/skills/`, `.claude/`, `.cursor/` or any tool-specific directory: those are for tool-only adapters.

Three modes — pick with the user, don't assume:

| Mode | When | Output |
|---|---|---|
| **A. Document** | Existing repo, conventions already work | Skill + living doc describing reality (after stack review) |
| **B. Improve** | Existing repo, user wants better structure | Skill + doc + accepted improvements as issues |
| **C. Design** | Greenfield or major rewrite | Interactive stack design → skill + doc + ADRs |

## Phase 1 — Detect (always, evidence not guesses)

Read before asking anything:

- Manifests: `package.json`/`go.mod`/`Cargo.toml`/`pyproject.toml`/`pom.xml`
- Layout: where code lives (`src/`, `app/`, `lib/`, `packages/`), test placement
- Existing boundaries and docs: `architecture.md`, `docs/`, `GLOSSARY.md`, ADRs, CI config
- Git history signal: is the codebase growing organically or already structured?

## Phase 2 — Mode selection + discovery

Present modes A/B/C with what each costs. Then interview — ask ONLY what detection couldn't answer:

**For B and C, the key questions:**

- Scale target: personal tool / product with users / high-traffic?
- Team: solo + agents / small team / org?
- Constraints: existing data to migrate? compliance? offline? budget?
- Preferences: languages/frameworks the user already knows vs wants to learn?
- Non-negotiables: must-haves (e.g. "must be Next.js", "must run on a $5 VPS")

## Phase 3 — Stack proposal (modes B and C)

Suggest concrete options **per layer**, each with tradeoffs — never a single "right answer":

| Layer | Options to weigh |
|---|---|
| Language/runtime | TS/Node, Python, Go, Rust — fit to domain + team skill |
| Framework | Next.js fullstack / NestJS API + SPA / Django / Rails — monolith vs services |
| Data | Postgres (default sane choice) vs SQLite (embedded/small) vs others — justify by query patterns |
| Auth | Managed (Clerk/Auth0/Supabase) vs self-hosted (Auth.js, session cookies) |
| Jobs/async | In-process queue vs Redis/BullMQ vs Temporal — by real need |
| Realtime | SSE vs WebSockets vs polling — by actual requirement |
| Testing | Unit + integration split; e2e only for critical flows |
| Deploy | Vercel/Railway/Fly vs VPS+Docker vs serverless — by cost/ops tolerance |

For each proposal: **why it fits THIS project** (referencing detected facts and user's answers), cost, and what it forecloses. Let the user pick per layer — record the decisions.

For mode B specifically: propose incremental paths (strangler fig, package extraction) rather than big-bang rewrites; each proposal becomes a GitHub issue, not silent scope.

## Phase 4 — Stack review loop (modes A and B always; C after choices)

**Present the detected stack to the user first** — a table of layer → current choice → evidence (file/dep that proves it) → health verdict (keep / improve / replace). Never silently proceed.

Then run the review loop until the user is satisfied:

1. **Show improvements**: for each weak layer, 1-3 concrete options with tradeoffs and fit-to-this-project reasoning.
2. **Take user input in all directions**:
   - Accept a suggestion → record the decision
   - Reject with reason → record why (it becomes a documented constraint)
   - Counter-propose ("what about X?") → evaluate honestly, adopt or rebut with evidence
   - Add requirements the analysis missed → re-run detection if needed
3. **Apply accepted changes** to the artifacts: the generated skill's Stack/Boundaries sections, the living doc's decisions table, and — for code-level changes — GitHub issues (`ready-for-human`/`needs-triage`), never silent edits.

Loop ends when the user explicitly approves the stack or says "document as-is". For mode C, this loop runs per layer during selection; for A/B it runs once over the detected stack.

## Phase 5 — Write the generated skill

Create `.agents/skills/architecture/SKILL.md` (repo root) filled with THIS repo's facts — real paths, real stack, real boundaries, real stop conditions. `.agents/skills/` is the tool-agnostic location: every major agent harness scans it. If the repo already has tool-specific skill dirs (`.devin/skills/`, `.claude/skills/`), do not duplicate the skill there — agents that support `.agents/` read it natively, and for harnesses that don't, the pointer in AGENTS.md/CLAUDE.md (Phase 6) carries the rules.

```markdown
---
name: architecture
description: Use when designing, modeling or implementing any feature in <repo> — stack, boundaries and stop conditions; these rules override other skills' output conventions.
---

# Architecture — <repo>

## Source of truth
`architecture.md` (or detected path) is the living design document. Update it
organically when requirements change design — before writing code for a new
requirement, read it and confirm coverage; if missing, update first, stop for approval.

## Stack (decided)
<table: layer → choice → why>

## Boundaries (non-negotiable)
<real layout + import rules>

## Domain language
- Identifiers in <language>.
- Canonical terms per <GLOSSARY.md or skip>.
- <repo invariants>

## Stop conditions
<repo-specific triggers>
```

## Phase 6 — Living doc + registration

- `architecture.md` (root) or `docs/architecture.md`: Purpose, Stack table, Module map (real paths), Key decisions (with date + rationale), Invariants. Mode C fills decisions; modes A/B document current state.
- Register the skill + doc in every agent entrypoint the repo has — at minimum `AGENTS.md` and/or `CLAUDE.md` (one pointer line each: "Architecture rules live in `.agents/skills/architecture/SKILL.md`; living doc is `architecture.md`"). Check for `.github/copilot-instructions.md` or similar and add the same pointer if present.
- Mode B/C: file improvement proposals as GitHub issues (`ready-for-human` or `needs-triage`), never implement silently. `gh issue create` is a protected action: preview the full issue list, get explicit approval, then create.

## Gate

End every run at a decision gate: files written + proposals listed → offer to review the generated skill, file the proposal issues, or stop. Committing the generated files follows the repo's rules — preview and approval first. Never advance automatically.

## Rules

- **Detect, don't prescribe** in mode A; **propose, don't impose** in B/C — user picks per layer.
- **The skill documents decisions, not wishes**: only write boundaries/stack the user approved or the code already proves.
- **Drift is reported, not hidden**: if code violates documented conventions, flag it.
- **Idempotent**: re-running updates the generated skill in place.
