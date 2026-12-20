# 0001. Record architecture decisions

- Status: accepted
- Date: 2026-12-20

## Context

Decisions made in agent sessions disappear with the session. Future humans and
agents need to know why the code is the way it is.

## Decision

Record each architecturally significant decision as a short ADR in `docs/adr/`,
numbered in order, using `0000-template.md`. Superseded ADRs stay, marked as such.

## Consequences

Agents can read the reasoning instead of re-deriving or undoing it. Writing an
ADR is part of the definition of done for architectural changes.
