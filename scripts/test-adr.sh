#!/usr/bin/env bash
# Tests for scripts/adr.sh. Each case runs against a scratch ADR directory.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
adr="$here/adr.sh"
template="$here/../docs/adr/0000-template.md"
today=$(date +%Y-%m-%d)
failures=0

fail() {
  echo "FAIL $1: $2"
  failures=$((failures + 1))
}

new_dir() {
  local d
  d=$(mktemp -d "${TMPDIR:-/tmp}/adr-test.XXXXXX")
  cp "$template" "$d/0000-template.md"
  echo "$d"
}

test_first_adr_is_0001() {
  local d out
  d=$(new_dir)
  out=$(ADR_DIR="$d" "$adr" Use Postgres for storage)
  [[ "$out" == "$d/0001-use-postgres-for-storage.md" ]] || fail "${FUNCNAME[0]}" "printed '$out'"
  [[ -f "$d/0001-use-postgres-for-storage.md" ]] || fail "${FUNCNAME[0]}" "file not created"
  rm -rf "$d"
}

test_fills_title_and_date() {
  local d f
  d=$(new_dir)
  f=$(ADR_DIR="$d" "$adr" "Use Postgres for storage")
  [[ "$(head -1 "$f")" == "# 0001. Use Postgres for storage" ]] || fail "${FUNCNAME[0]}" "heading: $(head -1 "$f")"
  grep -qx -- "- Date: $today" "$f" || fail "${FUNCNAME[0]}" "date not filled"
  grep -q "YYYY-MM-DD" "$f" && fail "${FUNCNAME[0]}" "date placeholder left"
  grep -q "^## Context" "$f" || fail "${FUNCNAME[0]}" "template body missing"
  rm -rf "$d"
}

test_uses_next_free_number() {
  local d out
  d=$(new_dir)
  touch "$d/0001-a.md" "$d/0009-b.md"
  out=$(ADR_DIR="$d" "$adr" "Next one")
  [[ "$(basename "$out")" == "0010-next-one.md" ]] || fail "${FUNCNAME[0]}" "got $(basename "$out")"
  rm -rf "$d"
}

test_special_characters_in_title() {
  local d f
  d=$(new_dir)
  f=$(ADR_DIR="$d" "$adr" 'Don'"'"'t use A/B & \1 "quotes"!')
  [[ "$(basename "$f")" == "0001-don-t-use-a-b-1-quotes.md" ]] || fail "${FUNCNAME[0]}" "slug: $(basename "$f")"
  [[ "$(head -1 "$f")" == '# 0001. Don'"'"'t use A/B & \1 "quotes"!' ]] || fail "${FUNCNAME[0]}" "heading: $(head -1 "$f")"
  rm -rf "$d"
}

test_rejects_empty_title() {
  local d
  d=$(new_dir)
  if ADR_DIR="$d" "$adr" "" 2>/dev/null; then fail "${FUNCNAME[0]}" "accepted empty title"; fi
  if ADR_DIR="$d" "$adr" 2>/dev/null; then fail "${FUNCNAME[0]}" "accepted no title"; fi
  if ADR_DIR="$d" "$adr" "!!!" 2>/dev/null; then fail "${FUNCNAME[0]}" "accepted title with empty slug"; fi
  [[ $(find "$d" -name '*.md' | wc -l) -eq 1 ]] || fail "${FUNCNAME[0]}" "created a file"
  rm -rf "$d"
}

test_template_unchanged() {
  local d
  d=$(new_dir)
  ADR_DIR="$d" "$adr" "Anything" >/dev/null
  cmp -s "$template" "$d/0000-template.md" || fail "${FUNCNAME[0]}" "template modified"
  rm -rf "$d"
}

for t in $(declare -F | awk '$3 ~ /^test_/ {print $3}'); do
  "$t"
done

if ((failures > 0)); then
  echo "test-adr: $failures failure(s)"
  exit 1
fi
echo "test-adr: ok"
