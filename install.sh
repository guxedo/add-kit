#!/usr/bin/env bash
# install.sh — install ADD Kit skills (and optional external skill packs)
# as directory symlinks into the agent's skills directory.
#
#   ./install.sh              add-kit skills only
#   ./install.sh --externals  all packs listed in externals.txt
#   ./install.sh --all        same as --externals (explicit)
#   ./install.sh --choose     interactive picker for external packs
#   ./install.sh --uninstall  remove symlinks pointing into this repo or the externals dir
#
# External packs are cloned into ${ADD_KIT_HOME:-~/.local/share/add-kit}/externals/
# (pinned to a commit when externals.txt gives one) and every directory containing
# a SKILL.md is symlinked into the skills dir. Name collisions are never silent.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
DEST="${HOME}/.agents/skills"
EXTERNALS_HOME="${ADD_KIT_HOME:-${XDG_DATA_HOME:-${HOME}/.local/share}/add-kit}/externals"
FORCE=0
DRY_RUN=0
ACTION=install
WITH_EXTERNALS=0
CHOOSE=0
SKILLS=(add-dev add-init add-architecture add-spec add-tickets add-review add-pr add-issue)

usage() {
  cat <<'USAGE'
Usage: ./install.sh [--dest PATH] [--externals|--all|--choose] [--force] [--dry-run] [--uninstall]

  --dest PATH       Override skills directory (default ~/.agents/skills — the
                    cross-agent convention; use a harness-specific dir if needed)
  --externals       Install all external packs from externals.txt
  --all             Same as --externals
  --choose          Interactive picker: choose which external packs to install
  --force           Replace conflicting entries (real dirs are backed up first)
  --dry-run         Print actions without changing files
  --uninstall       Remove symlinks pointing into this repo or the externals dir
  -h, --help        Show this help

externals.txt format (one per line, '#' comments allowed):
  <pack-name>|<git-url>[|<commit-sha>]
  Pin a commit to install a reviewed snapshot; unpinned packs track the
  remote default branch and are pulled on every run (a warning is printed).
USAGE
}

while (($#)); do
  case "$1" in
    --dest) [[ $# -ge 2 ]] || { echo 'Missing path after --dest' >&2; exit 2; }; DEST="$2"; shift 2 ;;
    --externals|--all) WITH_EXTERNALS=1; shift ;;
    --choose) CHOOSE=1; WITH_EXTERNALS=1; shift ;;
    --force) FORCE=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --uninstall) ACTION=uninstall; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
  esac
done

run() { if (( DRY_RUN )); then echo "[dry-run] $*"; else "$@"; fi; }
LINKED_THIS_RUN=" "
link_skill() { # $1 = dir containing SKILL.md
  local src="$1" name dst
  name="$(basename "$src")"
  dst="$DEST/$name"
  # Two sources with the same skill name in one run: first wins, never silently.
  if [[ "$LINKED_THIS_RUN" == *" $name "* ]]; then
    echo "collision: '$name' already linked this run — skipping $src" >&2; return 0
  fi
  if [[ -L "$dst" ]]; then
    local current
    current="$(readlink "$dst")"
    if [[ "$current" != "$src" ]] && (( ! FORCE )); then
      echo "conflict (use --force): $dst -> $current (wanted $src)" >&2; return 0
    fi
  elif [[ -e "$dst" ]]; then
    if (( FORCE )); then
      run mv "$dst" "$dst.bak.$(date +%s)" && echo "backed up: $dst"
    else
      echo "conflict (use --force): $dst" >&2; return 0
    fi
  fi
  run ln -sfn "$src" "$dst" && echo "linked: $dst -> $src"
  LINKED_THIS_RUN+="$name "
}

install_pack() { # $1 = pack-name, $2 = git-url, $3 = optional commit sha
  local pack="$1" url="$2" ref="${3:-}" dest_dir="$EXTERNALS_HOME/$1"
  if [[ ! -d "$dest_dir/.git" ]]; then
    run mkdir -p "$EXTERNALS_HOME"
    if [[ -n "$ref" ]]; then
      run git clone --no-checkout "$url" "$dest_dir" || { echo "clone failed: $pack" >&2; return 0; }
    else
      run git clone --depth 1 "$url" "$dest_dir" || { echo "clone failed: $pack" >&2; return 0; }
    fi
  elif [[ -z "$ref" ]]; then
    run git -C "$dest_dir" pull --ff-only || true
  fi
  if [[ -n "$ref" ]]; then
    run git -C "$dest_dir" fetch --quiet origin "$ref" || true
    run git -C "$dest_dir" -c advice.detachedHead=false checkout --quiet "$ref" \
      || { echo "pin $ref not found in $pack — skipping its skills" >&2; return 0; }
    echo "pinned: $pack @ $ref"
  else
    echo "warning: $pack is unpinned — tracking the remote default branch; add |<sha> in externals.txt" >&2
  fi
  local skill_md
  while IFS= read -r -d '' skill_md; do
    link_skill "$(dirname "$skill_md")"
  done < <(find "$dest_dir" -maxdepth 4 -name SKILL.md -not -path "*/node_modules/*" -print0 2>/dev/null)
}

mkdir -p "$DEST"

if [[ "$ACTION" == "uninstall" ]]; then
  # Remove every symlink in DEST that points into this repo or the externals dir;
  # anything else (real dirs, links to other places) is left alone.
  for dst in "$DEST"/*; do
    [[ -L "$dst" ]] || continue
    target="$(readlink "$dst")"
    if [[ "$target" == "$SCRIPT_DIR/skills/"* || "$target" == "$EXTERNALS_HOME/"* ]]; then
      run rm "$dst" && echo "removed: $dst"
    fi
  done
  echo "Cloned packs stay in $EXTERNALS_HOME (delete it to free space)."
  exit 0
fi

# --- add-kit skills ---
for skill in "${SKILLS[@]}"; do
  [[ -f "$SCRIPT_DIR/skills/$skill/SKILL.md" ]] || { echo "missing skill: $skill" >&2; continue; }
  link_skill "$SCRIPT_DIR/skills/$skill"
done

# --- external packs ---
if (( WITH_EXTERNALS )); then
  MANIFEST="$SCRIPT_DIR/externals.txt"
  [[ -f "$MANIFEST" ]] || { echo "no externals.txt — nothing to install"; exit 0; }

  # load manifest into arrays
  PACKS=(); URLS=(); REFS=()
  while IFS='|' read -r pack url ref; do
    pack="${pack%%#*}"; url="${url%%#*}"; ref="${ref%%#*}"
    [[ "$pack" =~ ^[[:space:]]*# || -z "${pack// /}" ]] && continue
    pack="$(echo "$pack" | xargs)"; url="$(echo "$url" | xargs)"; ref="$(echo "$ref" | xargs)"
    [[ -n "$pack" && -n "$url" ]] && { PACKS+=("$pack"); URLS+=("$url"); REFS+=("$ref"); }
  done < "$MANIFEST"

  SELECTED=()
  if (( CHOOSE )); then
    if [[ ! -t 0 ]]; then
      echo "--choose needs an interactive terminal; use --externals for all packs" >&2; exit 2
    fi
    echo "External skill packs:"
    for i in "${!PACKS[@]}"; do printf '  %d) %s  (%s)\n' "$((i+1))" "${PACKS[$i]}" "${URLS[$i]}"; done
    printf 'Select packs — numbers comma-separated, "a" for all, empty for none: '
    read -r answer || answer=""
    answer="$(echo "$answer" | tr 'A' 'a' | xargs)"
    if [[ "$answer" == "a" || "$answer" == "all" ]]; then
      SELECTED=("${!PACKS[@]}")
    elif [[ -n "$answer" ]]; then
      IFS=',' read -ra picks <<< "$answer"
      for p in "${picks[@]}"; do
        p="$(echo "$p" | xargs)"
        if [[ "$p" =~ ^[0-9]+$ ]] && (( p >= 1 && p <= ${#PACKS[@]} )); then
          SELECTED+=("$((p-1))")
        else
          echo "invalid selection: $p" >&2
        fi
      done
    fi
  else
    SELECTED=("${!PACKS[@]}")
  fi

  for i in "${SELECTED[@]}"; do
    echo "== pack: ${PACKS[$i]} =="
    install_pack "${PACKS[$i]}" "${URLS[$i]}" "${REFS[$i]}"
  done
fi

if (( WITH_EXTERNALS )); then
  echo "Done. add-kit skills: ${SKILLS[*]} + external packs"
else
  echo "Done. add-kit skills: ${SKILLS[*]} (use --externals/--all for packs, --choose to pick)"
fi
