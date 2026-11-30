# Code review

Every change ships through a pull request — never a direct push to `main`.

## Before pushing

- Run the repo's own verification and keep it green: lint, typecheck and the full test suite (the commands live in `AGENTS.md`/`CLAUDE.md` or `package.json`/`Makefile`/CI config). A PR with failing checks doesn't get opened.
- Self-review the diff against the ticket it closes (`Closes #<n>` in the PR body): it must satisfy every acceptance criterion in the issue, nothing more.

## On the PR

- Title and body in **English**, always.
- Body contains `Closes #<issue>` so merge auto-closes the ticket and the board reflects reality.
- Evidence section: commands run and their results — never claim unrun checks.
- If the repo uses automated PR review (e.g. a review bot or `/review` command), trigger it per repo convention and address findings before merge.

## Merge

- Merge only with green checks and review findings resolved.
- Default: a human merges. Where the repo allows it and the work is verified, an agent may enable GitHub auto-merge (`gh pr merge --auto`) after explicit approval — branch protection still gates the actual merge.
- After merge, verify the project card moved to **Done**.

## Naming (only when the repo has no convention of its own)

If the repo doesn't already define branch/commit/PR naming, use this suggested grammar — it's a default, not a mandate; existing repo conventions always win:

- **Branch**: `<type>/<issue-number>-<short-slug>` — e.g. `feat/42-dark-mode`, `fix/17-login-redirect`, `revert/42-dark-mode`. Types: `feat`, `fix`, `refactor`, `docs`, `test`, `chore`, `revert`. This is the single default used by every ADD skill (`add-dev` ticket branches, `add-pr` reverts).
- **Commit**: `<type>(<scope>): <imperative description> (#<issue>)` — e.g. `feat(auth): add oauth login (#42)`.
- **PR title**: same shape as the commit; body carries `Closes #<issue>`.

The issue number in every name is what makes git history traceable back to the tracker — that's the point of the grammar.
