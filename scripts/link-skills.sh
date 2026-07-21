#!/usr/bin/env bash
# Symlinks this repo's .claude/skills/ into sibling repos that need them, so
# Claude Code picks up the tracer-bullet-workflow skills regardless of which
# repo is the current working directory.
#
# Assumes theos-playbook, theos-registry, and residoro are checked out as
# siblings under one parent folder (as in Theos.code-workspace). Run this
# once after cloning all three repos -- required for any new developer's
# machine, not just this one.
#
# Usage: bash theos-playbook/scripts/link-skills.sh

set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
parent="$(dirname "$here")"
playbook_name="$(basename "$here")"

for repo in theos-registry; do
  target_dir="$parent/$repo/.claude"
  target="$target_dir/skills"
  if [ ! -d "$parent/$repo" ]; then
    echo "SKIP: $parent/$repo not found (expected a sibling checkout)" >&2
    continue
  fi
  mkdir -p "$target_dir"
  if [ -e "$target" ] || [ -L "$target" ]; then
    echo "Already exists: $target (skipping -- remove it first if you want to relink)"
    continue
  fi
  # Relative symlink (not absolute) so it's portable across machines and can
  # be committed to git as long as the sibling-checkout layout holds.
  ln -s "../../$playbook_name/.claude/skills" "$target"
  echo "Linked $target -> ../../$playbook_name/.claude/skills"
done
