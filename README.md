# agent-template

A language-agnostic starting point for projects built with coding agents.
One contract (`just check`) shared by humans, Claude Code, Codex and CI;
one toolchain (`flake.nix`) on every machine.

## Start a project from it

```bash
gh repo create my-project --template carlostrosales/agent-template --private --clone
cd my-project
direnv allow          # loads the Nix dev shell
just check            # should pass on a fresh copy
just github-setup     # branch protection + merge settings (GitHub doesn't copy them)
```

Then:

1. Add the toolchain to `flake.nix` (`packages = [ ... ]`).
2. Fill in the `justfile` recipes (`setup`, `fmt`, `fmt-file`, `fmt-check`, `lint`, `test`).
3. Replace the TODOs in `AGENTS.md`.
4. Replace this README.

## What's inside

| Path | Role |
| --- | --- |
| `AGENTS.md` | Project instructions for every agent. `CLAUDE.md` imports it. |
| `justfile` | The command contract: agents, hooks and CI call only these recipes |
| `flake.nix`, `.envrc` | Reproducible toolchain, loaded by direnv |
| `.claude/settings.json` | Allows `just`, asks before CI/flake/instruction edits, wires the hooks |
| `.claude/hooks/` | Format on edit; `just check` before Claude finishes a turn |
| `.pipeline/` | Committed state of the `/pipeline` skill |
| `docs/adr/` | Architecture decision records; `just adr <title>` starts a new one |
| `.worktreeinclude` | Gitignored files copied into new worktrees |
| `.github/workflows/ci.yml` | Runs `nix develop --command just check` |

## Troubleshooting

- **The dev shell doesn't load when you `cd` in.** direnv blocks a new or changed
  `.envrc` until you approve it: run `direnv allow`.
- **`just: command not found`.** You're outside the dev shell; `just` comes from
  `flake.nix`, not your global install. Run `direnv allow`, or `nix develop` by hand.
