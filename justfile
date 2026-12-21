# The project contract. Agents, hooks and CI call only these recipes.
# Fill in the bodies for this project's toolchain; keep the names.

set shell := ["bash", "-euo", "pipefail", "-c"]

# List recipes
default:
    @just --list

# Install or refresh dependencies
setup:
    @echo "setup: nothing to install yet"

# Format the whole project
fmt:
    @echo "fmt: no formatter configured yet"

# Format one file. Called by the agent edit hook, so keep it fast and quiet.
fmt-file path:
    @true

# Fail if anything is unformatted (CI uses this)
fmt-check:
    @echo "fmt-check: no formatter configured yet"

# Static checks (shell scripts anywhere in the repo, plus whatever the project adds)
lint:
    find . -name '*.sh' -not -path './.direnv/*' -not -path './.git/*' -print0 | xargs -0 -r shellcheck

# Check that required tools are on PATH
doctor:
    @scripts/doctor.sh

# Create the next ADR from the template, e.g. just adr Use Postgres for storage
[positional-arguments]
adr +title:
    @scripts/adr.sh "$@"

# Run the test suite
test:
    @for t in scripts/test-*.sh; do "$t"; done

# Everything CI runs. Must pass before a task is done.
check: fmt-check lint test
    @echo "check: ok"

# One-time GitHub settings for a new repo (ruleset, merge options). Not copied by templates.
github-setup:
    scripts/github-setup.sh
