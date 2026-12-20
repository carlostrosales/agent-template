#!/usr/bin/env bash
# PostToolUse hook: format the file Claude just edited via `just fmt-file`.
# Never blocks: formatting problems surface later in `just check`.
set -uo pipefail
cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
file=$(jq -r '.tool_input.file_path // empty' 2>/dev/null)
[ -n "$file" ] && [ -f "$file" ] || exit 0
command -v just >/dev/null 2>&1 || exit 0
just fmt-file "$file" >/dev/null 2>&1 || true
exit 0
