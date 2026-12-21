# Contributing

## Setup

The toolchain comes from `flake.nix`. Run `direnv allow` once (or `nix develop`
by hand); every command below assumes you are in that shell.

## Recipes

Every task goes through `just`, so local runs, agent hooks and CI agree.

| Recipe | What it does |
| --- | --- |
| `just` | List recipes |
| `just setup` | Install or refresh dependencies |
| `just fmt` | Format the whole project |
| `just fmt-file <path>` | Format one file (used by the edit hook) |
| `just fmt-check` | Fail if anything is unformatted |
| `just lint` | Static checks (shellcheck on every `*.sh`) |
| `just test` | Run `scripts/test-*.sh` |
| `just doctor` | Check required tools are on `PATH` |
| `just adr <title>` | Create the next ADR in `docs/adr/` |
| `just check` | `fmt-check`, `lint` and `test`: what CI runs |

`just check` must pass before a change is done.

## The /pipeline workflow

Non-trivial work runs through `/pipeline` in Claude Code, one run per branch:

1. **Spec**: what and why (`.pipeline/spec.md`).
2. **Plan**: the steps (`plan.md`).
3. **Build**: implement with tests (`build-log.md`).
4. **Verify**: run `just check` (`verify-report.md`).
5. **Review**: read the diff (`review.md`).
6. **Ship**: commit and open a PR (`ship-report.md`).

Commit the `.pipeline/` files with the code. Use small, conventional commits
(`feat:`, `fix:`, `docs:`), and record architectural decisions as ADRs.
