#!/usr/bin/env bash
# add-init.sh — bootstrap a repo with ADD Kit conventions.
# Idempotent: never overwrites existing files, never duplicates labels/fields.
# Usage: ./add-init.sh <owner/repo> [--dry-run]
set -euo pipefail

REPO="${1:-}"
DRY_RUN=0
[[ "${2:-}" == "--dry-run" || "${1:-}" == "--dry-run" ]] && DRY_RUN=1
[[ -z "$REPO" || "$REPO" == "--dry-run" ]] && { echo "Usage: $0 <owner/repo> [--dry-run]" >&2; exit 2; }

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
TEMPLATES="$SCRIPT_DIR/../templates"
OWNER="${REPO%%/*}"
NAME="${REPO##*/}"
# Target clone = the repo in the CURRENT working directory (where the user ran this),
# not the add-kit checkout the script lives in.
CWD_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || true)"

run() { if (( DRY_RUN )); then echo "[dry-run] $*"; else "$@"; fi; }
note() { echo "  $*"; }

command -v gh >/dev/null || { echo "ERROR: gh CLI required" >&2; exit 1; }
gh auth status >/dev/null 2>&1 || { echo "ERROR: gh not authenticated" >&2; exit 1; }

echo "== add-init: $REPO =="

# --- 1. Labels ---
echo "Labels:"
while IFS='|' read -r label desc; do
  [[ -z "$label" ]] && continue
  if gh label list --repo "$REPO" --json name --jq ".[].name" | grep -qx "$label"; then
    note "exists: $label"
  else
    note "create: $label"
    run gh label create "$label" --repo "$REPO" --description "$desc" --color 7057ff
  fi
done < "$TEMPLATES/labels.txt"

# --- 2. Project board ---
echo "Project board:"
PROJECT_JSON="$(gh project list --owner "$OWNER" --format json 25 2>/dev/null || echo '{"projects":[]}')"
PROJECT_NUMBER="$(echo "$PROJECT_JSON" | NAME="$NAME" python3 -c "
import json,sys,os
d=json.load(sys.stdin)
want=os.environ['NAME'].lower()
for p in d.get('projects',[]):
    if p.get('title','').lower()==want and not p.get('closed'):
        print(p['number']); break
" 2>/dev/null || true)"
if [[ -z "$PROJECT_NUMBER" ]]; then
  note "create project '$NAME'"
  if (( DRY_RUN )); then PROJECT_NUMBER="?"; else
    PROJECT_NUMBER="$(gh project create --owner "$OWNER" --title "$NAME" --format json | python3 -c 'import json,sys; print(json.load(sys.stdin)["number"])')"
  fi
else
  note "exists: project #$PROJECT_NUMBER"
fi

if [[ "$PROJECT_NUMBER" != "?" ]]; then
  FIELDS="$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --format json)"
  if ! echo "$FIELDS" | python3 -c "import json,sys; d=json.load(sys.stdin); exit(0 if any(f['name']=='Status' for f in d['fields']) else 1)"; then
    note "create Status field"
    run gh project field-create "$PROJECT_NUMBER" --owner "$OWNER" --name "Status" --data-type "SINGLE_SELECT" --single-select-options "Todo,In Progress,Done"
  else
    OPTS="$(echo "$FIELDS" | python3 -c "import json,sys; d=json.load(sys.stdin); f=[x for x in d['fields'] if x['name']=='Status'][0]; print(','.join(o['name'] for o in f.get('options',[])))")"
    note "Status options: $OPTS"
  fi
  if ! echo "$FIELDS" | python3 -c "import json,sys; d=json.load(sys.stdin); exit(0 if any(f['name']=='Priority' for f in d['fields']) else 1)"; then
    note "create Priority field"
    run gh project field-create "$PROJECT_NUMBER" --owner "$OWNER" --name "Priority" --data-type "SINGLE_SELECT" --single-select-options "High,Medium,Low"
  else
    note "Priority exists"
  fi
  note "project: https://github.com/users/$OWNER/projects/$PROJECT_NUMBER"
fi

# --- 3. Convention docs ---
echo "Convention docs (in a local clone of $REPO):"
TARGET_DIR=""
if [[ -n "$CWD_ROOT" ]]; then
  REMOTE="$(git -C "$CWD_ROOT" remote get-url origin 2>/dev/null | sed -E 's#(git@github.com:|https://github.com/)##; s#\.git$##')"
  if [[ "$REMOTE" == "$REPO" ]]; then TARGET_DIR="$CWD_ROOT"; fi
fi
if [[ -z "$TARGET_DIR" ]]; then
  note "SKIP file writes — run from inside a clone of $REPO, or copy templates/agents/ manually"
else
  run mkdir -p "$TARGET_DIR/docs/agents"
  for f in issue-tracker.md triage-labels.md code-review.md; do
    if [[ -f "$TARGET_DIR/docs/agents/$f" ]]; then note "exists: docs/agents/$f";
    else run cp "$TEMPLATES/agents/$f" "$TARGET_DIR/docs/agents/$f" && note "wrote: docs/agents/$f"; fi
  done
  # Fix template placeholder with real repo slug (idempotent; -i.bak works on GNU and BSD sed)
  run sed -i.bak "s|<owner>/<repo>|$REPO|g" "$TARGET_DIR/docs/agents/"*.md && run rm -f "$TARGET_DIR/docs/agents/"*.bak
  for f in AGENTS.md CLAUDE.md; do
    if [[ -f "$TARGET_DIR/$f" ]]; then
      if grep -q "docs/agents/issue-tracker.md" "$TARGET_DIR/$f"; then
        note "$f already references conventions"
      else
        note "append conventions section to $f"
        run sh -c "printf '\n## Agent conventions\n\n- Issues, specs and tickets live as GitHub issues; see \`docs/agents/issue-tracker.md\`. Labels: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix.\n- Tickets ship as PRs, never direct pushes to main; PRs and reviews in English. See \`docs/agents/code-review.md\`.\n- The test suite is the merge gate.\n' >> '$TARGET_DIR/$f'"
      fi
    fi
  done
  if [[ ! -f "$TARGET_DIR/AGENTS.md" && ! -f "$TARGET_DIR/CLAUDE.md" ]]; then
    note "create AGENTS.md"
    run cp "$TEMPLATES/AGENTS.md.snippet" "$TARGET_DIR/AGENTS.md"
  fi
fi

echo "== done =="
echo "Next: create the first epic issue, then child tickets with 'Part of #<epic>' or sub-issues."
