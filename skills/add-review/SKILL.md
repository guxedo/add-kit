---
name: add-review
description: Use before marking a spec ready-for-agent, before approving a plan, or as a pre-merge pass — fresh-eyes review of a spec, plan or diff by a context-isolated subagent; stops if the harness has no subagents.
---

# ADD Review — fresh-eyes review

A review in the same context is not a fresh-eyes review. The author of a spec or plan cannot see its unstated assumptions — a reviewer that never saw the conversation can. This skill formalizes that: spawn a subagent whose context contains **only the artifact + the source material it references**, never the drafting conversation.

## When to use

- Spec review: before promoting an issue to `ready-for-agent` (pair with `add-spec`).
- Plan review: before approving a Medium/High implementation plan.
- PR review: optional pre-merge pass on the diff.
- Any artifact where blind spots are expensive.

Skip for Low-risk fast-lane work — proportionality applies.

## Preflight (fail closed)

1. Identify the artifact: GitHub issue number, PR number, or file path. Fetch it (`gh issue view`, `gh pr diff`) — the reviewer gets the artifact text, not your summary of it.
2. **Check subagent capability.** If the harness can spawn an isolated subagent/context (Devin `run_subagent`, Claude Code `Agent`, Codex `spawn_agent`, etc.), proceed. If it cannot, **STOP and say so**: "this harness cannot run a context-isolated review — do a manual fresh-eyes pass or review in a new session." Never simulate fresh eyes in the same context and never pretend the review happened.
3. Assemble the review packet — only what the artifact references:
   - The artifact itself (spec section, plan, diff).
   - Source files the artifact cites (paths, not your interpretation).
   - Repo conventions (`AGENTS.md`/`CLAUDE.md`, `docs/agents/`) — rules the artifact must satisfy.
   - Exclude: conversation history, your reasoning, prior drafts, encouragement.

## The review prompt (send verbatim + packet)

```
You are a fresh-eyes reviewer. You did not participate in creating this
artifact and have no prior context. Review it adversarially.

Artifact: <issue #N spec / plan / PR diff — pasted below>
Referenced sources: <files/sections the artifact cites>
Repo conventions it must satisfy: <AGENTS.md rules, triage labels, test gate>

Report findings as a list, each with:
- severity: blocker | high | medium | low
- location: section/line/requirement ID
- finding: the unstated assumption, missing requirement, contradiction,
  risk, or spec-vs-code drift — with evidence
- suggested fix (one line)

Rules:
- Do not agree by default. Your job is to find what is missing, ambiguous
  or wrong — not to praise.
- Distinguish FACT (verifiable in sources) from SUSPICION (needs human check).
- If the artifact is genuinely solid, say so briefly — do not invent findings.
- End with a verdict: APPROVE | APPROVE-WITH-CHANGES | BLOCK.
```

## Synthesize

- Present findings to the user classified by severity, deduplicated, with your own assessment of which are real (the reviewer can hallucinate — verify blockers against the actual sources before acting).
- Post findings as an issue comment when reviewing a spec/plan (`gh issue comment` is a protected action — preview + approval first).
- The verdict is advisory: humans decide. `APPROVE` does not promote labels or authorize implementation by itself.

## Iteration

After fixes, re-review only the changed sections — pass the delta plus the original findings, not the whole history. Stop when findings are resolved or the user accepts residual risk explicitly. On PRs, this iteration is the review loop owned by `add-pr`: findings → fix → re-review until clean or escalated.

## Escalation: dual-judge mode (high stakes)

For high-stakes reviews — pre-merge on critical paths, security/data-touching changes, or when a single review still surfaces disagreements — escalate to **two blind judges**:

1. Spawn TWO independent subagents in parallel with the same review packet. Neither knows the other exists — no cross-contamination, identical rubric.
2. Synthesize a verdict table:

   | Verdict | Meaning | Action |
   |---|---|---|
   | **Confirmed** | Found by BOTH judges | High confidence — fix immediately |
   | **Suspect A / B** | Found by only one | Triage against sources before acting |
   | **Contradiction** | Judges disagree on the same point | Flag for human decision |

3. If confirmed issues exist, apply fixes, then re-launch both judges fresh (new subagents, same blind protocol). **Maximum 2 fix iterations** — if still failing, escalate to the human with the full history. Two clean verdicts = approved.

The orchestrator coordinates and synthesizes — it never does the reviewing itself.
