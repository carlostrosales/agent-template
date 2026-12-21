#!/usr/bin/env bash
# PostToolUse hook: format the file Claude just edited via `just fmt-file`.
# Never blocks: formatting problems surface later in `just check`.
set -uo pipefail
input=$(cat)
file=$(jq -r '.tool_input.file_path // empty' <<<"$input" 2>/dev/null)
[ -n "$file" ] && [ -f "$file" ] || exit 0
# Format from the repo (or worktree) that contains the file, not the launch dir.
cd "$(git -C "$(dirname "$file")" rev-parse --show-toplevel 2>/dev/null || dirname "$file")" || exit 0
run=()
if [ -z "${IN_NIX_SHELL:-}" ] && [ -f flake.nix ] && command -v nix >/dev/null 2>&1; then
  run=(nix develop --quiet --command)
elif ! command -v just >/dev/null 2>&1; then
  exit 0
fi
${run[@]+"${run[@]}"} just fmt-file "$file" >/dev/null 2>&1 || true
exit 0
