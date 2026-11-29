# Third-party skills referenced by ADD Kit

ADD Kit is self-contained, but these installed skills complement the loop. **Check they exist before invoking** — never assume.

## Matt Pocock suite (`~/.config/devin/skills/` or equivalent)

| Skill | Role in ADD |
|---|---|
| `wayfinder` | Map issue + child tickets for large explorations (`wayfinder:map` label) |
| `to-tickets` | Break a spec into tracer-bullet tickets with blocking edges |
| `to-spec` | Author a durable spec for an issue body |
| `implement-spec` | Spec-anchored implementation discipline |
| `triage` | Promote `needs-triage` → `ready-for-agent` |
| `grilling` | Stress-test assumptions before marking ready |
| `code-review` | Local pre-push review pass |
| `ask-matt` | Routing helper for the suite |

## Agent-provided

| Capability | Used for |
|---|---|
| `gh` CLI | All issue/PR/project operations — required |
| Browser tools | Only when a task genuinely needs a web UI (e.g. logging into a portal) |

## Repo-specific

Each product repo documents its own verification commands in `AGENTS.md`/`CLAUDE.md` (test runner, lint, typecheck, build). ADD Kit never hardcodes them — the repo's docs are authoritative.
