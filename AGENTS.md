# AGENTS.md

## Repo/User Context

Monorepo configures NixOS, flakes, Home Manager.
Default host `desktopthinkpad`. NixOS entry point `nixos/flake.nix`.
Roles gate modules via `hasRole`/`guardRole`.
System modules: `nixos/system-modules/**`;
home modules: `nixos/home-modules/**`.

## Rules

- Implementation tasks: implement, [validate, correct] loop, then stop.
- Research/planning: stop after findings/plan; do not edit.
- Plan/read-only mode: never edit; present the plan and wait.
- Use the question tool only when ambiguity blocks progress.
- Code comments: non-obvious "why" only; no narration. Avoid them.
- Challenge suboptimal approaches; otherwise proceed without commentary.
- After edits, list changed paths only.

## Boundaries

- Never commit.
- Never change or modify git history.
- Avoid mocks. Research all needed data in internet or host pc.

## Workflow

- When changes applied, run the ci of that repo: `nix run ./nixos#ci`.
- Fix errors and repeat; retry up to 3 times, then stop for guidance.
- CI handles formatting (autoformat when executed).
- Include validation for all plans/tasks.
