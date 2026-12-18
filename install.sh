#!/usr/bin/env bash
set -euo pipefail

FORCE=0
for arg in "$@"; do
  case "$arg" in
    --force|-f) FORCE=1 ;;
    *)
      echo "Usage: $0 [--force]" >&2
      exit 1
      ;;
  esac
done

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$REPO_ROOT/skill/banana-split"
TARGET_SKILL_ROOTS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.gemini/config/skills"
)

for root in "${TARGET_SKILL_ROOTS[@]}"; do
  mkdir -p "$root"
  dst="$root/banana-split"
  if [ -L "$dst" ]; then
    rm -f "$dst"
  elif [ -e "$dst" ]; then
    if [ "$FORCE" -eq 1 ]; then
      rm -rf "$dst"
    else
      echo "WARN: Skipping existing non-symlink path (re-run with --force to replace): $dst" >&2
      continue
    fi
  fi
  ln -sfn "$SOURCE" "$dst"
  echo "Linked $dst -> $SOURCE"
done
