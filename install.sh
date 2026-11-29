#!/usr/bin/env bash
# install.sh — install ADD Kit skills (and optional external skill packs)
# as directory symlinks into the agent's skills directory.
#
#   ./install.sh                 add-kit skills only
#   ./install.sh --externals     also install packs listed in externals.txt
#   ./install.sh --uninstall     remove only symlinks pointing into this repo
#
# External packs are cloned (depth 1) into ${ADD_KIT_HOME:-~/.local/share/add-kit}/externals/
# and every directory containing a SKILL.md is symlinked into the skills dir.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DEST="${HOME}/.config/devin/skills"
EXTERNALS_HOME="${ADD_KIT_HOME:-${XDG_DATA_HOME:-${HOME}/.local/share}/add-kit}/externals"
FORCE=0
DRY_RUN=0
ACTION=install
WITH_EXTERNALS=0
SKILLS=(add-dev add-init)

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--dest PATH] [--externals] [--force] [--dry-run] [--uninstall]

  --dest PATH       Override skills directory (default ~/.config/devin/skills)
  --externals       Also install external skill packs from externals.txt
  --force           Back up existing conflicting entries before linking
  --dry-run         Print actions without changing files
  --uninstall       Remove only symlinks pointing into this repository
  -h, --help        Show this help

externals.txt format (one per line, '#' comments allowed):
  <pack-name>|<git-url>
USAGE
}

while (($#)); do
  case "$1" in
    --dest) [[ $# -ge 2 ]] || { echo 'Missing path after --dest' >&2; exit 2; }; DEST="$2"; shift 2 ;;
    --externals) WITH_EXTERNALS=1; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --uninstall) ACTION=uninstall; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

run() { if (( DRY_RUN )); then echo "[dry-run] $*"; else "$@"; fi; }
link_skill() { # $1 = dir containing SKILL.md
  local src="$1"
  local dst="$DEST/$(basename "$src")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    if (( FORCE )); then
      run mv "$dst" "$dst.bak.$(date +%s)" && echo "backed up: $dst"
    else
      echo "conflict (use --force): $dst" >&2; return 0
    fi
  fi
  run ln -sfn "$src" "$dst" && echo "linked: $dst -> $src"
}

mkdir -p "$DEST"

if [[ "$ACTION" == "uninstall" ]]; then
  for skill in "${SKILLS[@]}"; do
    dst="$DEST/$skill"
    if [[ -L "$dst" && "$(readlink "$dst")" == "$SCRIPT_DIR/skills/$skill" ]]; then
      run rm "$dst" && echo "removed: $dst"
    else
      echo "skip (not ours): $dst"
    fi
  done
  exit 0
fi

# --- add-kit skills ---
for skill in "${SKILLS[@]}"; do
  [[ -f "$SCRIPT_DIR/skills/$skill/SKILL.md" ]] || { echo "missing skill: $skill" >&2; continue; }
  link_skill "$SCRIPT_DIR/skills/$skill" ""
done

# --- external packs ---
if (( WITH_EXTERNALS )); then
  MANIFEST="$SCRIPT_DIR/externals.txt"
  [[ -f "$MANIFEST" ]] || { echo "no externals.txt — nothing to install"; exit 0; }
  while IFS='|' read -r pack url; do
    pack="${pack%%#*}"; url="${url%%#*}"
    [[ -z "${pack// /}" || "$pack" =~ ^[[:space:]]*# ]] && continue
    pack="$(echo "$pack" | xargs)"; url="$(echo "$url" | xargs)"
    [[ -z "$pack" || -z "$url" ]] && continue
    dest_dir="$EXTERNALS_HOME/$pack"
    if [[ ! -d "$dest_dir/.git" ]]; then
      run mkdir -p "$EXTERNALS_HOME"
      run git clone --depth 1 "$url" "$dest_dir" || { echo "clone failed: $pack" >&2; continue; }
    else
      run git -C "$dest_dir" pull --ff-only || true
    fi
    # link every dir (depth <=3) that contains a SKILL.md
    while IFS= read -r -d '' skill_md; do
      link_skill "$(dirname "$skill_md")" "$pack"
    done < <(find "$dest_dir" -maxdepth 4 -name SKILL.md -not -path "*/node_modules/*" -print0 2>/dev/null)
  done < "$MANIFEST"
fi

if (( WITH_EXTERNALS )); then
  echo "Done. add-kit skills: ${SKILLS[*]} + external packs"
else
  echo "Done. add-kit skills: ${SKILLS[*]} (use --externals for optional packs)"
fi
