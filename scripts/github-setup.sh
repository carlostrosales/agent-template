#!/usr/bin/env bash
# Apply the GitHub settings a repo from this template needs. GitHub doesn't copy
# these from a template, so run once per new repo: `just github-setup`.
#   - squash-only merges, delete branches after merge
#   - ruleset "protect-main": PR required, CI `check` must pass on an up-to-date
#     branch, review threads resolved, no force-push or deletion of main
# Safe to re-run: an existing repo-level "protect-main" is overwritten with this
# definition (so a disabled or drifted copy is repaired), then verified active.
# Branch protection on a private repo needs a paid GitHub plan; public repos are free.
# Codex review is a ChatGPT setting: chatgpt.com/settings/code-review (manual).
set -euo pipefail
repo=$(gh repo view --json nameWithOwner -q .nameWithOwner)
echo "Configuring $repo"

gh repo edit "$repo" \
  --enable-squash-merge --enable-merge-commit=false --enable-rebase-merge=false \
  --delete-branch-on-merge

payload=$(cat <<'JSON'
{
  "name": "protect-main",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": true } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": true,
        "required_status_checks": [ { "context": "check" } ] } }
  ]
}
JSON
)

# Only rulesets defined on this repo; org-level ones are managed elsewhere.
existing=$(gh api "repos/$repo/rulesets" \
  -q '.[] | select(.name == "protect-main" and .source_type == "Repository") | .id' | head -n 1)

if [ -n "$existing" ]; then
  id=$(gh api -X PUT "repos/$repo/rulesets/$existing" --input - -q .id <<<"$payload")
  echo "ruleset protect-main updated (id $id)"
else
  id=$(gh api -X POST "repos/$repo/rulesets" --input - -q .id <<<"$payload")
  echo "ruleset protect-main created (id $id)"
fi

enforcement=$(gh api "repos/$repo/rulesets/$id" -q .enforcement)
if [ "$enforcement" != "active" ]; then
  echo "error: ruleset protect-main is '$enforcement', not active. Check the repo's plan and settings." >&2
  exit 1
fi
echo "ruleset protect-main is active"
echo "Next: enable Codex review for $repo at https://chatgpt.com/settings/code-review"
