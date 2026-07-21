#!/usr/bin/env bash
# Prints the YAML frontmatter (between the first two `---` lines) of every .md
# file under the given root directories, labeled by relative path. No file
# body is ever printed -- this is the whole point.
#
# Usage: extract-frontmatter.sh <root1> [root2 ...]

set -euo pipefail

for root in "$@"; do
  if [ ! -d "$root" ]; then
    echo "## SKIPPED: $root (not a directory)" >&2
    continue
  fi
  find "$root" -name "*.md" -not -path "*/.git/*" | sort | while read -r f; do
    # Only treat it as frontmatter if the file's very first line is a bare
    # `---` -- otherwise a plain Markdown doc using `---` as a horizontal
    # rule elsewhere in the body would get misread as having frontmatter.
    fm=$(awk 'NR==1{if($0!="---"){exit}} /^---$/{c++; if(c==2) exit; next} c==1{print}' "$f")
    if [ -z "$fm" ]; then
      continue
    fi
    echo "### ${f#"$root"/}"
    echo '```yaml'
    echo "$fm"
    echo '```'
    echo
  done
done
