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

- Merge only with green checks and, where required, human approval.
- After merge, verify the project card moved to **Done**.
