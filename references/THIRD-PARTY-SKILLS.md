# Third-party skills referenced by ADD Kit

ADD Kit is self-contained, but these installed skills complement the loop. **Check they exist before invoking** — never assume.

## Matt Pocock suite (`mattpocock/skills`)

Install via `./install.sh --choose` or `--externals` (declared in `externals.txt`). The installer links every `SKILL.md` it finds into the configured skills directory — each agent harness scans its own (`~/.claude/skills`, `~/.config/devin/skills`, `~/.agents/skills`, repo-local `.agents/skills/`, etc.; override with `--dest PATH`).

**Discovery rule:** before invoking any skill below, check it is actually installed for the current harness — look under the harness's skills dirs and the repo's `.agents/skills/`. Never assume a name resolves.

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

## Agent capabilities (not skills)

| Capability | Used for |
|---|---|
| `gh` CLI | All issue/PR/project operations — required, any authenticated GitHub account |
| `git` | Branch/commit/push — required |
| `python3` | `scripts/add-init.sh` only |
| Browser tools | Only when a task genuinely needs a web UI (e.g. logging into a portal) — harness-specific, optional |

## Repo-specific

Each product repo documents its own verification commands in `AGENTS.md`/`CLAUDE.md` (test runner, lint, typecheck, build). ADD Kit never hardcodes them — the repo's docs are authoritative.
