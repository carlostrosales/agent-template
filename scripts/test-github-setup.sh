#!/usr/bin/env bash
# Tests for scripts/github-setup.sh with a stubbed `gh` (never touches GitHub).
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
fail() { echo "test-github-setup: FAIL: $*" >&2; exit 1; }

# run <case-name> [VAR=value ...]: runs the setup script with a fake gh on PATH.
# Sets globals: tmp (log, body), status.
run() {
  tmp=$(mktemp -d)
  mkdir -p "$tmp/bin"
  cat > "$tmp/bin/gh" <<'STUB'
#!/usr/bin/env bash
echo "$*" >> "$GH_LOG"
case "$*" in
  "repo view --json nameWithOwner -q .nameWithOwner") echo "o/r" ;;
  "repo edit o/r "*) [ -z "${GH_FAIL_EDIT:-}" ] || { echo "edit failed" >&2; exit 1; } ;;
  "api repos/o/r/rulesets -q "*) [ -z "${GH_EXISTING_ID:-}" ] || echo "$GH_EXISTING_ID" ;;
  "api -X POST repos/o/r/rulesets --input - -q .id") cat > "$GH_BODY"; echo 101 ;;
  "api -X PUT repos/o/r/rulesets/"*" --input - -q .id") cat > "$GH_BODY"; echo "${GH_EXISTING_ID}" ;;
  "api repos/o/r/rulesets/"*" -q .enforcement") echo "${GH_ENFORCEMENT:-active}" ;;
  *) echo "unexpected gh call: $*" >&2; exit 2 ;;
esac
STUB
  chmod +x "$tmp/bin/gh"
  status=0
  env ${1+"$@"} PATH="$tmp/bin:$PATH" GH_LOG="$tmp/log" GH_BODY="$tmp/body" \
    "$here/github-setup.sh" >"$tmp/out" 2>&1 || status=$?
}

# 1. Fresh repo: merge settings applied, ruleset created with the right rules.
run
[ "$status" -eq 0 ] || fail "fresh repo exited $status: $(cat "$tmp/out")"
grep -q -- "--enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false --delete-branch-on-merge" "$tmp/log" \
  || fail "merge settings not applied"
grep -q "api -X POST repos/o/r/rulesets" "$tmp/log" || fail "ruleset not created"
for want in '"name": "protect-main"' '"enforcement": "active"' '"context": "check"' \
            '"required_review_thread_resolution": true' '"type": "non_fast_forward"'; do
  grep -qF "$want" "$tmp/body" || fail "payload missing $want"
done

# 2. Re-run with an existing (possibly disabled) ruleset: updated in place, not duplicated.
run GH_EXISTING_ID=42
[ "$status" -eq 0 ] || fail "re-run exited $status: $(cat "$tmp/out")"
grep -q "api -X PUT repos/o/r/rulesets/42" "$tmp/log" || fail "existing ruleset not updated"
grep -q "api -X POST" "$tmp/log" && fail "duplicate ruleset created"
grep -qF '"enforcement": "active"' "$tmp/body" || fail "update did not set enforcement active"

# 3. Ruleset not active after apply (e.g. plan doesn't allow it): must fail loudly.
run GH_ENFORCEMENT=disabled
[ "$status" -ne 0 ] || fail "inactive ruleset reported success"
grep -q "not active" "$tmp/out" || fail "no actionable message for inactive ruleset"

# 4. GitHub API failure: script stops with a non-zero exit and creates nothing.
run GH_FAIL_EDIT=1
[ "$status" -ne 0 ] || fail "API failure reported success"
grep -q "rulesets" "$tmp/log" && fail "continued after API failure"

echo "test-github-setup: ok"
