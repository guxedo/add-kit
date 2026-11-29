#!/usr/bin/env bash
# check.sh — repo self-checks for ADD Kit (run locally or in CI).
#   - shellcheck on every shell script
#   - SKILL.md frontmatter follows references/SKILL-STYLE.md
#   - VERSION matches the newest CHANGELOG entry
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
cd "$ROOT"
FAIL=0
fail() { echo "FAIL: $*" >&2; FAIL=1; }

# --- shellcheck ---
if command -v shellcheck >/dev/null; then
  shellcheck install.sh scripts/*.sh || fail "shellcheck"
else
  echo "SKIP: shellcheck not installed"
fi

# --- skill frontmatter ---
for skill_md in skills/*/SKILL.md; do
  dir="$(basename "$(dirname "$skill_md")")"
  # frontmatter = lines between the first two '---'
  fm="$(awk 'NR==1 && $0=="---" {in_fm=1; next} in_fm && $0=="---" {exit} in_fm {print}' "$skill_md")"
  name="$(sed -n 's/^name: *//p' <<< "$fm")"
  desc="$(sed -n 's/^description: *//p' <<< "$fm")"
  [[ "$name" == "$dir" ]] || fail "$skill_md: name '$name' != directory '$dir'"
  [[ -n "$desc" ]] || { fail "$skill_md: missing description"; continue; }
  grep -qE '^[[:space:]]+' <<< "$(sed -n '/^description:/{n;p;}' <<< "$fm")" \
    && fail "$skill_md: description must be one physical line"
  (( ${#desc} <= 250 )) || fail "$skill_md: description is ${#desc} chars (max 250)"
  [[ "$desc" =~ ^Use\ (when|before|after)\  ]] || fail "$skill_md: description must start with the trigger ('Use when/before/after …')"
  [[ "$desc" != *"<"* && "$desc" != *">"* ]] || fail "$skill_md: no angle brackets in description"
done

# --- version consistency ---
version="$(tr -d '[:space:]' < VERSION)"
latest="$(sed -n 's/^## \([0-9][0-9.]*\).*/\1/p' CHANGELOG.md | head -1)"
[[ "$version" == "$latest" ]] || fail "VERSION ($version) != newest CHANGELOG entry ($latest)"

if (( FAIL )); then exit 1; fi
echo "OK: all checks passed"
