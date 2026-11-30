<p align="center">
  <strong>ADD Kit</strong><br>
  <sub>The issue is the workflow.</sub>
</p>

<p align="center">
  <a href="#install">Install</a> &ensp;·&ensp;
  <a href="#quickstart">Quickstart</a> &ensp;·&ensp;
  <a href="#choose-a-skill">Skills</a> &ensp;·&ensp;
  <a href="#how-it-works">How it works</a> &ensp;·&ensp;
  <a href="CHANGELOG.md">Changelog</a>
</p>

<p align="center">
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="MIT license" /></a>
  <img src="https://img.shields.io/github/v/tag/guxedo/add-kit?label=version" alt="version" />
  <img src="https://img.shields.io/badge/agents-Devin%20%C2%B7%20Claude%20Code%20%C2%B7%20Codex%20%C2%B7%20any-lightgrey" alt="agent-agnostic" />
</p>

An open-source toolkit for **Agents Do Development (ADD)** — an
agent-agnostic, GitHub-native, spec-anchored workflow with proportional
gates: issues are specs, the project board is the queue, the test suite is
the gate, and pull requests are the only way to `main`.

Agent-agnostic by design — Devin, Claude Code, Codex, OpenCode, or any harness
that can read Markdown and run `git`/`gh`. State lives on GitHub, so work
resumes on any machine, in any session, with zero carried context.

## How it works

| Surface | Role |
| --- | --- |
| **GitHub issues** | Specs, tickets, decisions, session state |
| **Project board** | The queue: Status (Todo → In Progress → Done) + Priority |
| **Repo test suite** | The merge gate — green or no PR |
| **Pull requests** | The only path to `main`, always in English |
| **Skills** | The process the agent follows, installed once per machine |

The agent never invents work: it resumes from the frontier query
(`ready-for-agent` + unassigned + unblocked), claims a ticket, implements on a
branch, verifies with the repo's own tests, and ships a PR. Humans hold the
gates: spec approval, merges, and anything destructive.

## Choose a skill

Use each skill when you need it — they compose, none is mandatory alone.

| Skill | Use it to… |
| --- | --- |
| [`add-init`](skills/add-init/SKILL.md) | Bootstrap a repo with ADD conventions: triage labels, project board, `docs/agents/`, AGENTS.md section |
| [`add-dev`](skills/add-dev/SKILL.md) | Run the loop: resume → claim → implement → verify → converge → PR. Risk lanes, decision gates, protected-action guardrails |
| [`add-pr`](skills/add-pr/SKILL.md) | Post-PR lifecycle: watch CI, triage review comments, fix loop, re-verify ACs, then hand off or enable auto-merge with approval |
| [`add-issue`](skills/add-issue/SKILL.md) | Publish an approved spec as a GitHub issue — tracker entry linking the spec, labels, session state. No spec work here |
| [`add-spec`](skills/add-spec/SKILL.md) | Author or revise a spec — committed `docs/specs/<slug>.md` or issue spec section (REQ/AC contract, drift loop). Bridges Pocock `to-spec` when installed |
| [`add-tickets`](skills/add-tickets/SKILL.md) | Decompose an approved spec into sub-issues with native blocking edges. Bridges Pocock `to-tickets` |
| [`add-review`](skills/add-review/SKILL.md) | Fresh-eyes review of specs, plans and diffs via a context-isolated subagent. Fails honestly without subagent support |
| [`add-architecture`](skills/add-architecture/SKILL.md) | Review the stack, then generate a repo-local architecture skill + living `architecture.md` (writes to `.agents/skills/`, cross-agent) |

Optional third-party helpers (Pocock suite and friends) are listed in
[`references/THIRD-PARTY-SKILLS.md`](references/THIRD-PARTY-SKILLS.md) and
installable via `./install.sh --externals`.

## Install

Requires `git` and `gh`, authenticated with the `project` scope for the board
(`gh auth refresh -s project` — `gh auth status` passes without it).

```bash
git clone https://github.com/guxedo/add-kit && cd add-kit
./install.sh             # symlink all add-* skills into ~/.agents/skills
./install.sh --choose    # interactive picker for external skill packs
./install.sh --externals # install ALL packs in externals.txt
./install.sh --dry-run   # preview
./install.sh --uninstall # remove only add-kit symlinks
```

`--externals`/`--all`/`--choose` clone each pack into
`~/.local/share/add-kit/externals/` and symlink every `SKILL.md` found.
Packs are optional — ADD Kit works without them. Add your own with a
`<name>|<git-url>|<commit-sha>` line in `externals.txt`: skills are
instructions your agent runs, so pin a commit you reviewed (unpinned packs
auto-pull on every run and print a warning). Skill-name collisions are
reported, never overwritten silently. Use `--dest PATH` to target a
different skills directory.

## Quickstart

```bash
# 1. Install the skills (once per machine)
git clone https://github.com/guxedo/add-kit && cd add-kit && ./install.sh

# 2. Initialize a repo (once per repo) — run from INSIDE the target repo
cd /path/to/your-repo
# then ask your agent: "run add-init"        ← the skill (recommended)
# or run the script directly:
<path-to-add-kit-clone>/scripts/add-init.sh owner/repo

# 3. Work the frontier — in any agent, on any machine
gh issue list --label ready-for-agent
```

`<path-to-add-kit-clone>` is wherever you cloned add-kit on that machine.

`add-init.sh` is idempotent: it creates the five triage labels, a user-level
project board (Status + Priority fields), `docs/agents/` convention docs, and
an agent-conventions section in `AGENTS.md`/`CLAUDE.md`.

Then tell your agent: *"continue work on this repo"* — `add-dev` reads the
conventions, finds the frontier, and runs the loop.

## Repository layout

```
add-kit/
  skills/           # the six add-* skills (source of truth)
  templates/        # AGENTS.md snippet, agents/ docs, labels.txt
  scripts/          # add-init.sh — idempotent repo bootstrap; check.sh — repo self-checks (CI)
  references/       # WORKFLOW.md rationale, THIRD-PARTY-SKILLS.md
  externals.txt     # optional third-party skill packs
  install.sh        # symlinks skills; --externals/--all/--choose for packs
```

## What ADD changes in your repo

Everything the skills write, where it lands, and what stays untouched. Nothing happens until you invoke a skill or ask your agent to.

| Surface | What ADD does | Which skill | Control |
| --- | --- | --- | --- |
| GitHub labels | Creates the 5 triage labels if missing; never touches existing ones | `add-init` | Idempotent, skip-if-exists |
| GitHub Projects | Creates a board with Status + Priority + Size fields, or reuses an existing one | `add-init` | Never duplicates a board; fails closed on API errors |
| `docs/agents/` | Convention docs (issue-tracker, triage-labels, code-review) — never overwrites | `add-init` | Copy-only-if-absent |
| `AGENTS.md` / `CLAUDE.md` | Appends an agent-conventions section to one of them (AGENTS.md first); creates `AGENTS.md` if neither exists | `add-init` | Appends, never rewrites |
| `.github/pull_request_template.md` | Existing template: proposes ADD sections (Closes #N, AC status, verification) as a previewed diff. None: adds the ADD template only with `--pr-template` / your OK | `add-init` | Additive only; repo template wins |
| `docs/specs/<slug>.md` | Spec files for Medium/High work — committed, versioned, diff-able | `add-spec` | Protected-action commit policy |
| Issue bodies/comments | `## Spec`, `## Original report`, `## Session state`, `## Plan`, claim/release comments | `add-spec`, `add-issue`, `add-dev` | gh mutations = protected actions |
| Git branches/PRs | Ticket branch per issue, English PRs, `Closes #N` | `add-dev`, `add-pr` | Never main, never force-push |
| Merges | Auto-merge (`gh pr merge --auto`) only with explicit approval and when the repo already allows it; direct merge always human | `add-pr` | Branch protection still gates |
| Local/remote branches | After a confirmed merge: deletes the local ticket branch; remote delete only with approval | `add-pr` | Never before GitHub reports `MERGED` |
| `.agents/skills/architecture/` + `architecture.md` | Repo-local architecture skill + living doc | `add-architecture` | Generated once, human-reviewed |
| Repo settings | **Never changed** — permissions, branch protection, Actions stay yours | all | N/A |

## Design principles

- **GitHub is the memory.** Sessions end and machines change; anything not on
  GitHub is lost. Specs, queue, decisions and resume points live in issues.
- **Proportionality.** Low-risk work takes a fast lane; spec and tickets are
  created only when they earn their keep.
- **Human gates.** Agents propose, humans approve: specs, plans, merges,
  destructive actions. Protected `git`/`gh` mutations require preview +
  explicit approval.
- **Evidence over claims.** The repo's test suite is the gate; agents report
  only what actually ran.
- **Detect, don't prescribe.** `add-architecture` documents the stack the code
  proves, not the stack someone wishes for.

## Learn more

- [`references/WORKFLOW.md`](references/WORKFLOW.md) — loop rationale, ticket states, resume protocol
- [`references/SKILL-STYLE.md`](references/SKILL-STYLE.md) — conventions for authoring SKILL.md files
- [`references/HOOKS.md`](references/HOOKS.md) — optional lifecycle hook patterns (session start, pre-compact)
- [`references/THIRD-PARTY-SKILLS.md`](references/THIRD-PARTY-SKILLS.md) — optional external skill packs
- [`CHANGELOG.md`](CHANGELOG.md) — release history

## License

[MIT](LICENSE)
