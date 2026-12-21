#!/usr/bin/env bash
# Stop hook: when Claude finishes a turn with uncommitted changes, run `just check`.
# On failure, exit 2 so Claude sees the output and keeps working to fix it.
set -uo pipefail
input=$(cat)
# Already continuing because of this hook: don't loop forever.
[ "$(jq -r '.stop_hook_active // false' <<<"$input")" = "true" ] && exit 0
# Run where Claude is working: in a worktree, .cwd is the worktree, while
# CLAUDE_PROJECT_DIR stays at the checkout the session started in.
dir=$(jq -r '.cwd // empty' <<<"$input")
cd "${dir:-${CLAUDE_PROJECT_DIR:-.}}" || exit 0
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 0
# Nothing changed (questions, reviews, planning): skip.
[ -z "$(git status --porcelain 2>/dev/null)" ] && exit 0
# Use the project's toolchain even if the shell that started Claude never
# loaded it (direnv not allowed yet, a fresh worktree, a GUI launch).
run=()
if [ -z "${IN_NIX_SHELL:-}" ] && [ -f flake.nix ] && command -v nix >/dev/null 2>&1; then
  run=(nix develop --quiet --command)
elif ! command -v just >/dev/null 2>&1; then
  exit 0
fi
if ! out=$(${run[@]+"${run[@]}"} just check 2>&1); then
  {
    echo "just check failed. Fix the cause (don't weaken the check), then finish."
    echo "$out" | tail -40
  } >&2
  exit 2
fi
exit 0
