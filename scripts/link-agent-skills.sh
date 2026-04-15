#!/usr/bin/env zsh
# Symlink each skills/<name>/ into the agent runtime skills directory so edits
# in this repo apply immediately (canonical copy lives in the repo).
#
# Usage:
#   ./scripts/link-agent-skills.sh
#   AGENT_SKILLS_DEST="$HOME/.claude/skills" ./scripts/link-agent-skills.sh
#   DRY_RUN=1 ./scripts/link-agent-skills.sh
set -euo pipefail
setopt null_glob

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILLS_SRC="$REPO_ROOT/skills"
DEST="${AGENT_SKILLS_DEST:-$HOME/.cursor/skills}"
DRY_RUN="${DRY_RUN:-0}"

if [[ ! -d "$SKILLS_SRC" ]]; then
  echo "error: missing skills directory: $SKILLS_SRC" >&2
  exit 1
fi

if [[ "$DRY_RUN" == "1" ]]; then
  echo "DRY_RUN=1 — no changes will be made"
fi

mkdir -p "$DEST"

for d in "$SKILLS_SRC"/*; do
  [[ -d "$d" ]] || continue
  name="${d:t}"
  target="$DEST/$name"
  abs_src="$(cd "$d" && pwd)"

  if [[ -L "$target" ]]; then
    cur="$(readlink "$target")"
    if [[ "$cur" == "$abs_src" ]]; then
      echo "ok (already linked): $name -> $abs_src"
      continue
    fi
    echo "replace symlink: $name ($cur -> $abs_src)"
  elif [[ -d "$target" ]]; then
    backup="${target}.bak.$(date +%Y%m%d%H%M%S)"
    if [[ "$DRY_RUN" == "1" ]]; then
      echo "would move aside directory: $target -> $backup"
    else
      echo "move aside directory: $target -> $backup"
      mv "$target" "$backup"
    fi
  elif [[ -e "$target" ]]; then
    echo "skip $name: $target exists and is not a directory or symlink" >&2
    continue
  fi

  if [[ "$DRY_RUN" == "1" ]]; then
    echo "would link: $target -> $abs_src"
  else
    ln -sfn "$abs_src" "$target"
    echo "linked: $name -> $abs_src"
  fi
done

echo "done. Agent skills dir: $DEST"
