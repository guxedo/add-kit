---
name: add-architecture
description: Generate a repo-local architecture skill and living design doc for any codebase. Detects the actual stack and module boundaries, proposes the right architecture style, and writes .devin/skills/architecture/SKILL.md plus a seed architecture doc. Invoke when a repo needs durable design conventions or the user asks to set up architecture governance.
---

# ADD Architecture — architecture skill generator

Produces a **repo-local** architecture skill (like a generalized `gux-architecture`) tailored to the actual codebase — never a one-size-fits-all template. The generated skill lives in the repo (`.devin/skills/architecture/`), travels with it, and is versioned with the code.

## Process

### 1. Detect the stack (evidence, not guesses)

Read, don't assume:

- `package.json` / `go.mod` / `Cargo.toml` / `pyproject.toml` — framework, language, key deps
- Top-level layout — where does code live? (`src/`, `app/`, `lib/`, `packages/`)
- Existing boundaries — folders that already separate domain from delivery/infrastructure
- Test layout — where tests live signals intended boundaries
- Existing docs — `architecture.md`, `docs/`, `GLOSSARY.md`, ADRs

### 2. Propose the architecture style

Match the style to the stack and team size — present the choice before writing:

| Codebase shape | Suggested style |
|---|---|
| NestJS / hexagonal already emerging | Formal hexagonal: `core/` (domain+ports) / `infrastructure/` / `delivery/` |
| Next.js fullstack (pages+api+lib) | Module boundaries by domain + `lib/` as domain layer; routes thin |
| Monorepo (apps/packages) | Package boundaries = architecture; document dependency rules |
| Script/tooling repo | Convention doc only — no enforced layering |
| Library/SDK | Public API surface + internal modules |

The living doc path: `architecture.md` at root (single-context repos) or `docs/architecture.md` (docs-heavy repos). One doc, updated organically — never parallel spec files.

### 3. Write the generated skill

Create `.devin/skills/architecture/SKILL.md` from the template below, filled with THIS repo's facts: real paths, real framework names, real glossary file if any, real stop conditions.

```markdown
---
name: architecture
description: Architecture rules for <repo>. Highest priority over other skills'
  output conventions. Use when designing, modeling or implementing any feature.
---

# Architecture — <repo>

## Source of truth
`architecture.md` (or detected path) is the living design document: data model,
use cases, module boundaries, durable decisions. Update it organically when
requirements change design — before writing code for a new requirement, read it
and confirm coverage; if missing, update it first and stop for approval.

## Boundaries (non-negotiable)
<detected layout + import rules, e.g.:
- `lib/` = domain layer: pure functions, no framework imports
- `app/` routes = thin delivery: parse input, call lib, return response
- Never import delivery concerns into domain code>

## Domain language
- Code identifiers in <language per repo convention>.
- Canonical terms per <GLOSSARY.md or skip>.
- <repo-specific invariants, e.g. money math never inside LLM prompts>

## Stop conditions
Stop and ask before: <repo-specific triggers — new top-level dirs,
new dependencies without justification, schema changes without doc update>.
```

### 4. Seed the living doc

If no architecture doc exists, create `architecture.md` (or `docs/architecture.md`) with sections: Purpose, Stack, Module map (real paths), Key decisions (empty table to fill), Invariants. Do NOT invent design — document what the code already does.

### 5. Register

- Add a pointer in `AGENTS.md`/`CLAUDE.md`: "Architecture rules: `.devin/skills/architecture/` + `architecture.md`."
- If the repo uses ADD Kit: mention in the repo's issue-tracker docs that design changes update `architecture.md` before code.

## Rules

- **Detect, don't prescribe**: the generated skill describes the repo's real architecture; if the code violates its own conventions, document reality and flag the drift to the user instead of silently "fixing" the doc.
- **Stack suggestions are proposals**: present the style choice (step 2) and let the user pick — don't write boundaries the user didn't approve.
- **Repo-local only**: the output lives in the target repo, never in add-kit. add-kit holds only this generator.
- **Idempotent**: re-running updates the generated skill in place; never creates duplicate docs.
