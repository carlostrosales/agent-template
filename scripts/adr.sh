#!/usr/bin/env bash
# Create the next ADR from docs/adr/0000-template.md and print its path.
# Usage: scripts/adr.sh <title...>   (ADR_DIR overrides the directory, for tests)
set -euo pipefail

dir=${ADR_DIR:-"$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/docs/adr"}
title="$*"
slug=$(printf '%s' "$title" | tr '[:upper:]' '[:lower:]' | tr -cs 'a-z0-9' '-' | sed 's/^-*//; s/-*$//')

if [[ -z "$slug" ]]; then
  echo "usage: just adr <title>" >&2
  exit 1
fi

last=0
for f in "$dir"/[0-9][0-9][0-9][0-9]-*.md; do
  [[ -e "$f" ]] || continue
  n=$((10#$(basename "$f" | cut -c1-4)))
  if ((n > last)); then last=$n; fi
done
num=$(printf '%04d' $((last + 1)))
out="$dir/$num-$slug.md"

TITLE="$num. $title" DATE=$(date +%Y-%m-%d) awk '
  NR == 1 && /^# / { print "# " ENVIRON["TITLE"]; next }
  /^- Date: / { print "- Date: " ENVIRON["DATE"]; next }
  { print }
' "$dir/0000-template.md" >"$out"

echo "$out"
