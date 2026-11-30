#!/usr/bin/env bash
# add-init.sh — bootstrap a repo with ADD Kit conventions.
# Idempotent: never overwrites existing files, never duplicates labels/fields.
# Usage: ./add-init.sh <owner/repo> [--dry-run] [--pr-template]   (flags in any order)
#   --pr-template  create .github/pull_request_template.md when the repo has none
# Requires: gh authenticated with the `project` scope (gh auth refresh -s project).
set -euo pipefail

usage() { echo "Usage: $0 <owner/repo> [--dry-run] [--pr-template]" >&2; }
REPO=""
DRY_RUN=0
PR_TEMPLATE=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY_RUN=1 ;;
    --pr-template) PR_TEMPLATE=1 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown flag: $arg" >&2; usage; exit 2 ;;
    *) [[ -z "$REPO" ]] || { echo "Unexpected argument: $arg" >&2; usage; exit 2; }; REPO="$arg" ;;
  esac
done
[[ "$REPO" == */* ]] || { usage; exit 2; }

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
# Fetch once, with a high limit: gh's default (30) misses labels on busy repos,
# and a missed label makes `gh label create` fail with "already exists".
EXISTING_LABELS="$(gh label list --repo "$REPO" --limit 1000 --json name --jq '.[].name')"
while IFS='|' read -r label desc; do
  [[ -z "$label" ]] && continue
  if grep -qxF -- "$label" <<< "$EXISTING_LABELS"; then
    note "exists: $label"
  else
    note "create: $label"
    run gh label create "$label" --repo "$REPO" --description "$desc" --color 7057ff
  fi
done < "$TEMPLATES/labels.txt"

# --- 2. Project board ---
echo "Project board:"
# Fail closed: a failed list must never be read as "no projects" — that would
# create a duplicate board on every re-run.
if ! PROJECTS="$(gh project list --owner "$OWNER" --limit 500 --format json \
      --jq '.projects[] | select(.closed | not) | [(.title | ascii_downcase), (.number | tostring), .url] | @tsv')"; then
  echo "ERROR: cannot list projects for '$OWNER'. The gh token needs the 'project' scope: gh auth refresh -s project" >&2
  exit 1
fi
PROJECT_NUMBER="" PROJECT_URL=""
WANT="$(tr '[:upper:]' '[:lower:]' <<< "$NAME")"
while IFS=$'\t' read -r title number url; do
  if [[ "$title" == "$WANT" ]]; then PROJECT_NUMBER="$number"; PROJECT_URL="$url"; break; fi
done <<< "$PROJECTS"

if [[ -z "$PROJECT_NUMBER" ]]; then
  note "create project '$NAME'"
  if (( DRY_RUN )); then PROJECT_NUMBER="?"; else
    CREATED="$(gh project create --owner "$OWNER" --title "$NAME" --format json --jq '[(.number | tostring), .url] | @tsv')"
    IFS=$'\t' read -r PROJECT_NUMBER PROJECT_URL <<< "$CREATED"
    [[ -n "$PROJECT_NUMBER" ]] || { echo "ERROR: project create returned no number" >&2; exit 1; }
  fi
else
  note "exists: project #$PROJECT_NUMBER"
fi

if [[ "$PROJECT_NUMBER" != "?" ]]; then
  FIELDS="$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --limit 100 --format json --jq '.fields[].name')"
  if ! grep -qx "Status" <<< "$FIELDS"; then
    note "create Status field"
    run gh project field-create "$PROJECT_NUMBER" --owner "$OWNER" --name "Status" --data-type "SINGLE_SELECT" --single-select-options "Todo,In Progress,Done"
  else
    OPTS="$(gh project field-list "$PROJECT_NUMBER" --owner "$OWNER" --limit 100 --format json \
      --jq '[.fields[] | select(.name == "Status") | .options[]?.name] | join(",")')"
    note "Status options: $OPTS"
  fi
  if ! grep -qx "Priority" <<< "$FIELDS"; then
    note "create Priority field"
    run gh project field-create "$PROJECT_NUMBER" --owner "$OWNER" --name "Priority" --data-type "SINGLE_SELECT" --single-select-options "High,Medium,Low"
  else
    note "Priority exists"
  fi
  if ! grep -qx "Size" <<< "$FIELDS"; then
    note "create Size field"
    run gh project field-create "$PROJECT_NUMBER" --owner "$OWNER" --name "Size" --data-type "SINGLE_SELECT" --single-select-options "XS,S,M,L,XL"
  else
    note "Size exists"
  fi
  # URL comes from the API, so it is right for user- and org-owned projects alike.
  note "project: $PROJECT_URL"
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
    dst="$TARGET_DIR/docs/agents/$f"
    if [[ -f "$dst" ]]; then note "exists: docs/agents/$f"; continue; fi
    # Copy + fill the <owner>/<repo> placeholder in one step, only for files we create:
    # existing files are never touched.
    if (( DRY_RUN )); then echo "[dry-run] write $dst"; else
      sed "s|<owner>/<repo>|$REPO|g" "$TEMPLATES/agents/$f" > "$dst"
    fi
    note "wrote: docs/agents/$f"
  done
  append_conventions() { # $1 = entrypoint file
    cat >> "$1" <<'SECTION'

## Agent conventions

- Issues, specs and tickets live on GitHub; see `docs/agents/issue-tracker.md`. Medium/High specs are committed as `docs/specs/<slug>.md` and linked from the issue. Labels: needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix.
- Tickets ship as PRs, never direct pushes to main; PRs and reviews in English. See `docs/agents/code-review.md`.
- The test suite is the merge gate.
SECTION
  }
  # One entrypoint gets the section: AGENTS.md if present, else CLAUDE.md, else create AGENTS.md.
  ENTRY=""
  for f in AGENTS.md CLAUDE.md; do
    [[ -f "$TARGET_DIR/$f" ]] && { ENTRY="$f"; break; }
  done
  if [[ -z "$ENTRY" ]]; then
    note "create AGENTS.md"
    run cp "$TEMPLATES/AGENTS.md.snippet" "$TARGET_DIR/AGENTS.md"
  elif grep -q "docs/agents/issue-tracker.md" "$TARGET_DIR/$ENTRY"; then
    note "$ENTRY already references conventions"
  else
    note "append conventions section to $ENTRY"
    run append_conventions "$TARGET_DIR/$ENTRY"
  fi

  # PR template: create only when absent AND asked (--pr-template); never edit an existing one.
  PR_TPL=""
  for f in .github/pull_request_template.md .github/PULL_REQUEST_TEMPLATE.md docs/pull_request_template.md pull_request_template.md; do
    [[ -f "$TARGET_DIR/$f" ]] && { PR_TPL="$f"; break; }
  done
  if [[ -z "$PR_TPL" ]]; then
    if (( PR_TEMPLATE )); then
      run mkdir -p "$TARGET_DIR/.github"
      run cp "$TEMPLATES/pull_request_template.md" "$TARGET_DIR/.github/pull_request_template.md"
      note "wrote: .github/pull_request_template.md"
    else
      note "no PR template — re-run with --pr-template to add the ADD one"
    fi
  elif grep -qiE 'closes #' "$TARGET_DIR/$PR_TPL"; then
    note "exists: $PR_TPL (has Closes #)"
  else
    note "exists: $PR_TPL — lacks ADD sections; the add-init skill proposes an additive diff"
  fi
fi

echo "== done =="
echo "Next: create the first epic issue, then child tickets with 'Part of #<epic>' or sub-issues."
