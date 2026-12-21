# AGENTS.md

Project instructions for coding agents (Claude Code, Codex, and others).
Personal, cross-project rules live in `~/.claude/CLAUDE.md` / `~/.codex/AGENTS.md`.
This file is only about **this repository**. Keep it short and true; delete
anything an agent could work out by reading the code.

## Project

<!-- TODO: one paragraph. What this is, who uses it, what "working" means. -->

## Commands

Every command goes through `just`. Agents, hooks and CI call the same recipes,
so "it passes locally" means the same thing everywhere.

| Command | Use it to |
| --- | --- |
| `just` | List recipes |
| `just setup` | Install or refresh dependencies |
| `just fmt` | Format everything |
| `just lint` | Static checks |
| `just test` | Run the test suite |
| `just check` | Everything CI runs. **Must pass before you say a task is done.** |

The toolchain comes from `flake.nix` (loaded automatically by direnv). If a tool
is missing, add it to `flake.nix`; don't install it globally.

## Layout

<!-- TODO: the 3-6 directories that matter and what lives in each. -->

## Conventions

<!-- TODO: naming, error handling, logging, test style: only what isn't obvious from the code. -->

## Workflow

- Non-trivial work follows the pipeline: `/pipeline` (spec, plan, build, verify, review, ship).
  Its artifacts live in `.pipeline/` and are committed with the code.
- Architectural decisions get an ADR in `docs/adr/` (run `just adr <title>`).
- Small, focused commits. Conventional commit messages (`feat:`, `fix:`, `docs:` ...).
- Write or update tests with the change, not after it.
- Every change reaches `main` through a pull request. Work on a branch (worktrees and
  cloud sessions already do) and run `just check`. Then **ask for approval**; once given,
  push the branch and open the PR with `gh pr create --fill`. Never push to `main`
  directly. CI (`just check`) runs on every PR from `.github/workflows/ci.yml`.
  Branch protection and Codex review are GitHub settings, not files: they apply only
  after `just github-setup` has been run and Codex review is enabled for the repo.
  Check with `gh api repos/{owner}/{repo}/rulesets` before relying on them.

## Boundaries

- Never commit secrets. Real values go in `.env` (gitignored); document keys in `.env.example`.
- Ask before changing `.github/workflows/`, `flake.nix`/`flake.lock`, or this file.
- Never push anything (branches, tags or other refs), open or merge a PR, or deploy
  without explicit approval.
- Don't edit generated files. <!-- TODO: list them, if any. -->

## Code Review Rules

Reviewers (Codex on GitHub, `/codex:review`, the `code-reviewer` agent) flag:

- Behaviour changes without a matching test change.
- Anything that weakens `just check`, CI, hooks or `.claude/settings.json` rules.
- Secrets, tokens or real `.env` values in the diff.
- Shell scripts that would fail shellcheck or break on paths with spaces.
<!-- TODO: add project-specific rules (data integrity, API compatibility, ...). -->

## Definition of done

1. `just check` passes.
2. New behaviour has tests; changed behaviour has updated tests.
3. Docs, ADRs and `.pipeline/` artifacts are updated where relevant.
4. The diff contains nothing unrelated to the task.
