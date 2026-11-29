# HOOKS — optional lifecycle automations

ADD Kit is skill-driven and works without hooks. Some agent harnesses support lifecycle hooks (session start, pre-compact, session end, tool events). These are **optional accelerators** — the workflow never depends on them. Adapt the patterns to your harness's hook system; keep them minimal and fail-silent.

## Useful hook points for ADD workflows

| Hook point | What it can do | Value |
|---|---|---|
| **Session start** | Run the frontier query (`gh issue list --label ready-for-agent`) and inject the result as context | RESUME becomes automatic — the agent sees the queue before the user types anything |
| **Pre-compact / context pressure** | Remind the agent to update `## Session state` on the active issue before context is summarized | Protects the resume point — the one artifact that survives compaction |
| **Session end** | Prompt: "update session state on active issues, move cards to reflect reality" | Board hygiene without relying on memory |
| **Pre-push** | Verify branch isn't `main`, working tree is clean-ish, tests were run recently | Cheap guardrail before protected actions |

## Design rules for ADD hooks

- **Fail silent**: a hook that errors must never block the session. Wrap in `|| true` / try-catch.
- **Read-only by default**: hooks may *inject context* (frontier query, reminders) but should not mutate GitHub or git — mutations stay behind the protected-action approval flow.
- **No secrets**: hooks run `gh`/`git` as the user — never embed tokens.
- **Portable**: prefer `gh` (with `--jq`)/`git` one-liners over harness-specific APIs; document the harness mapping in the repo's own hook config.

## Example: session-start frontier reminder (any harness with a session-start hook)

```bash
# Inject the current frontier into context at session start.
# Pseudocode — adapt to your harness's hook payload/stdin format.
cd "$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
gh issue list --state open --label ready-for-agent --json number,title --limit 10 \
  --jq '"ADD frontier: " + (if length == 0 then "none" else (map("#\(.number) \(.title)") | join(", ")) end)' \
  2>/dev/null || true
```

## Example: pre-compact session-state reminder

```bash
# Fires before context compaction — reminds the agent to persist state first.
# Output goes to stderr/stdout per harness convention; keep it one line.
echo "ADD Kit: before compacting, update '## Session state' on the active issue(s)." >&2 || true
```

## Where hooks live

Harness-specific — check your tool's docs (e.g. `.claude/settings.json` hooks for Claude Code, Codex notify/hooks config, Devin hooks in project settings). Repo-level hook config should live next to the other agent conventions (`.devin/`, `.claude/`, `AGENTS.md` pointer) and be documented in `docs/agents/` if the repo adopts them.
