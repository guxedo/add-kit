---
name: add-pr
description: Use after a PR is open on an ADD Kit repo — watch CI, triage review comments, run the fix loop, re-verify acceptance criteria, then hand off or enable GitHub auto-merge with approval. Direct merges stay a human gate.
---

# ADD PR — post-PR lifecycle

The PR is open. This skill owns everything between "PR created" and merge: CI watch, review-comment triage, the fix loop, acceptance re-verification, and the merge handoff (manual or GitHub auto-merge — always with approval; direct `gh pr merge` is a protected action).

Invoke with a PR number (`add-pr 42`) or on the PR linked from the claimed issue's `## Session state`.

## The review loop

Review and fix are one protocol, not two skills invoked at random: `add-review` findings → fix on the branch → re-run `add-review` on the delta → repeat until the verdict is clean (APPROVE / APPROVE-WITH-CHANGES with residuals accepted) or the iteration cap hits. A PR that ping-pongs between review and fixes without converging is escalated, not patched forever.

## Loop

Repeat until merge-ready or blocked:

### 1. Watch CI

- Check status: `gh pr checks <n>` / `gh pr view <n> --json statusCheckRollup`.
- Poll with backoff; don't busy-loop. If checks are pending, report state and stop — resume later rather than blocking the session.
- CI fail → pull the failing log (`gh run view --log-failed`), classify: code defect / flaky / infra / unrelated-broken-main. Fix only what belongs to this PR's scope; unrelated breakage → comment on the PR and flag to the human.

### 2. Triage review comments

Collect all review surfaces: `gh pr view <n> --comments`, `gh api repos/<o>/<r>/pulls/<n>/comments` (inline), `gh api repos/<o>/<r>/pulls/<n>/reviews`.

Classify each finding:

- `defect` — real bug/regression → fix
- `spec-violation` — contradicts a REQ/AC → fix or escalate via `add-spec` drift loop (never silently re-interpret the spec)
- `style/nit` — apply if cheap, otherwise reply with rationale and move on
- `question` — answer from the spec/code; if it reveals ambiguity → `needs-info` on the issue
- `out-of-scope` — file a new issue, don't expand this PR

Every comment gets a reply or a fix — silence reads as ignored.

### 3. Fix loop

- Fix defects on the PR branch, commit with the repo's naming grammar, push (branch push is a work-loop action already authorized by the approved plan — verify repo policy first).
- Re-run the repo's verification (same gates as CONVERGE) after each fix round.
- Cap iterations (default 3 rounds): if findings keep regenerating, stop and escalate to the human with a summary — a loop that never converges is a signal, not a bug to keep patching.

### 4. Re-verify acceptance criteria

Before declaring merge-ready, re-check every AC on the spec against the **final** diff — code changed since CONVERGE. Behavioral ACs still need execution evidence; if the fix loop invalidated earlier evidence, re-run it. Report `VERIFIED / PARTIAL / MISSING / NOT_VERIFIED` per AC, updated on the issue's `## Session state`.

### 5. Hand off — or enable auto-merge

Post a merge-readiness comment on the PR: AC status table, CI state, review findings resolved/pending, anything the human should eyeball.

Then offer the merge path — **preview the exact command and get approval first**:

- **Manual merge**: human merges; agent stops. The default where branch protection requires human approval anyway.
- **Auto-merge**: `gh pr merge <n> --auto --squash` (match the repo's merge style). GitHub merges automatically once required checks and approvals pass — the agent prepares everything, GitHub executes the merge, the human keeps veto. Only offer when the repo's branch protection makes auto-merge meaningful (required checks/reviews); on unprotected repos it merges instantly, so confirm the human actually wants that.
- Either way, **stop after enabling** — never run `gh pr merge` without `--auto` unless the human explicitly approved that exact merge.

After merge (however it happens):

- **Cleanup**: delete the merged local branch (`git branch -d <branch>` — safe delete only, never `-D`), verify the remote branch is gone (auto-merge can be configured to delete it; if not, `git push origin --delete <branch>` is a protected action — preview + approval). Switch back to the base branch and `git pull`.
- Verify the card moved to Done, close the loop on the issue's `## Session state`, and evaluate the ticket for reusable knowledge (architecture.md / conventions) per repo policy.

## Reverts

If a merged PR turns out wrong: never revert by force-push or direct commit to main. The path is a new branch `revert/<issue>-<slug>` from base, `git revert <merge-commit>` (or revert the PR's commits), open a revert PR referencing the original issue, run the normal review loop. The original issue gets a comment linking the revert — it reopens only if the revert itself is the fix.

## Guardrails

- **Never run `gh pr merge` without `--auto` unless the human approved that exact merge**; never approve your own PR, never dismiss reviews — those stay human gates. Auto-merge (`--auto`) is the delegable path: GitHub still enforces branch protection.
- **Never force-push** a PR branch that has review activity without explicit approval.
- **Bot comments are input, not truth** — verify bot findings against the code before acting; fix real ones, reply to wrong ones with evidence.
- **Scope freeze**: review-driven changes stay inside the ticket's spec. New requirements discovered during review → new issue via `needs-triage`, not drive-by edits.
- **Fail closed**: if CI state, review threads or spec can't be verified, report `BLOCKED` with what's missing.

## Resume

PR state lives on GitHub: checks, comments, reviews, commits. A cold session resumes by reading the PR + linked issue — no local state needed. Update `## Session state` on the issue before ending.
