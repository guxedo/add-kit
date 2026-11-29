# Changelog

## Unreleased

- `add-architecture`: generated skill now writes to `.agents/skills/architecture/` (cross-agent convention) instead of `.devin/skills/`; registration pointers required in AGENTS.md/CLAUDE.md and any other agent entrypoints.

## 0.2.0 — 2026-11-29

- New skill `add-architecture`: generates a repo-local architecture skill + living design doc, detecting the real stack and proposing the right boundaries style.
- `install.sh --choose`/`--all` for external packs (0.1.1).

## 0.1.1 — 2026-11-29

- `install.sh`: added `--all` (all external packs) and `--choose` (interactive pack picker). Refactored pack install into a function; manifest parsing shared.

## 0.1.0 — 2026-11-29

- Initial release: `add-dev` workflow skill, `add-init` bootstrap skill, `scripts/add-init.sh`, templates, references.
