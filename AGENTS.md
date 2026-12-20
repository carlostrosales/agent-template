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
- Architectural decisions get an ADR in `docs/adr/` (copy `0000-template.md`).
- Small, focused commits. Conventional commit messages (`feat:`, `fix:`, `docs:` ...).
- Write or update tests with the change, not after it.

## Boundaries

- Never commit secrets. Real values go in `.env` (gitignored); document keys in `.env.example`.
- Ask before changing `.github/workflows/`, `flake.nix`/`flake.lock`, or this file.
- Never push, merge or deploy without explicit approval.
- Don't edit generated files. <!-- TODO: list them, if any. -->

## Definition of done

1. `just check` passes.
2. New behaviour has tests; changed behaviour has updated tests.
3. Docs, ADRs and `.pipeline/` artifacts are updated where relevant.
4. The diff contains nothing unrelated to the task.
