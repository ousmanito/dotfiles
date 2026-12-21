---
name: dev-harness
description: Initialize, upgrade, or update a project-local agent harness (AGENTS.md, CLAUDE.md link, docs/, .agents/) that complements the global development harness. Use when setting up agent context for a new or existing repository, or when refreshing or upgrading it.
---

# Dev Harness

## Purpose

Give a project the local context an agent needs, and nothing the global harness already provides. The local harness completes the global one; it never copies it. Do not add general standards on code quality, testing, design principles, or commit conventions.

- `AGENTS.md` is the single source; `CLAUDE.md` is a symlink to it.
- `docs/` holds documentation that also serves human developers, such as architecture and environment setup.
- `.agents/` holds instructions specific to how agents work on the project.

## Levels

Levels are cumulative. Upgrading adds resources and never removes any.

| Level | Adds | Choose when |
|---|---|---|
| minimal | `AGENTS.md`, `CLAUDE.md -> AGENTS.md` | One component, a few commands; the context fits in a short entry point |
| standard | `docs/architecture.md`, `docs/development.md`, `.agents/skills/`, `.claude/skills -> ../.agents/skills` | Several components or services, non-trivial setup (containers, environment variables), or recurring project procedures |
| advanced | `.agents/context/`, `.agents/standards/`, `.agents/workflows/` | Large or multi-team codebase, substantial domain knowledge, or project rules that extend the global standards |

Choose the lowest level that matches the project's actual complexity, not its anticipated complexity.

## Script

`scripts/dev-harness.sh` performs the deterministic part. It is also installed as `dev-harness`; if that command is not on `PATH`, run the script from this skill's directory.

```
dev-harness new   --dir <project> --level <level> [--dry-run] [--adopt-claude] [--name <name>]
dev-harness check --dir <project> [--level <level>]
```

- `new` creates missing resources from `templates/`. Existing files are never overwritten. Re-run it with a higher level to upgrade.
- `check` reports missing resources, conflicts, resources absent from the `AGENTS.md` routing table, and unfilled `<!-- dev-harness: ... -->` markers. It detects the level when none is given and exits 1 when issues remain.
- `--adopt-claude` moves an existing regular `CLAUDE.md` to `AGENTS.md` and replaces it with the link. Use it only with the user's approval.

## Workflow

### 1. Discover the project

Read, when present:

- Existing agent context: `AGENTS.md`, `CLAUDE.md`, `.agents/`, `.claude/`, `.cursor/rules`, `.github/copilot-instructions.md`.
- Documentation: `README*`, `docs/`, `CONTRIBUTING*`.
- Manifests and tooling: `package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `composer.json`, `pom.xml`, `build.gradle*`, lockfiles, and lint, format, and type-check configuration.
- Task runners and scripts: `Makefile`, `justfile`, `Taskfile.yml`, `scripts/`, `package.json` scripts.
- Environment: `Dockerfile*`, `compose*.yml`, `.env.example`, `.tool-versions`, `.nvmrc`.
- CI: `.github/workflows/`, `.gitlab-ci.yml`, and similar.
- The top-level directory layout.

Run `dev-harness check --dir <project>` to see the current harness state. For a new or empty project, ask the user for its purpose and intended stack instead of guessing.

### 2. Determine the needs

Keep only project-specific information that the global harness does not cover:

- Purpose and business domain.
- Components and where they live.
- Authoritative commands, and where they run (host or container service).
- Environment requirements: tool versions, services, configuration files.
- Constraints that differ from or extend the global harness.

### 3. Propose the structure

Recommend a level, citing the signals observed in step 1. Show the output of `dev-harness new --dry-run`. For an existing harness, propose an upgrade only when the project's complexity justifies it. Ask the user to confirm the level and, when relevant, whether to adopt or merge an existing `CLAUDE.md`.

### 4. Initialize the files

Run `dev-harness new` with the confirmed level. Never overwrite or delete existing content to resolve a conflict:

- A regular `CLAUDE.md` without `AGENTS.md`: propose `--adopt-claude`.
- Both are regular files: propose merging the project-specific content of `CLAUDE.md` into `AGENTS.md`, then replacing `CLAUDE.md` with the link. Act only after approval.
- Any other conflict: report it and ask how to proceed.

### 5. Complete the context

Replace every `<!-- dev-harness: ... -->` marker with content grounded in the repository:

- Copy commands exactly from manifests, task runners, or CI. When a Compose service is the source of truth, document the containerized command.
- Remove table rows and optional sections that do not apply.
- Keep `AGENTS.md` short, roughly under 100 lines. Move details into `docs/` when the level includes it.
- Keep the Context Routing table in sync with the resources that exist.
- Do not create project skills, standards, or workflows speculatively. Propose one only when a concrete, recurring procedure or rule has been observed.

When updating an existing harness, preserve user-written content and change only what is missing, stale, or contradicted by the repository. Point out each change.

### 6. Validate with the user

Run `dev-harness check --dir <project>` and report:

- **Observed facts:** information confirmed in the repository, each with its source file.
- **Assumptions:** information inferred but not confirmed.
- **Open decisions:** choices left to the user.
- **Check result:** the remaining issues, if any.

Do not run install, build, migration, or other state-changing commands to verify documented commands unless the user asks. State which commands were documented but not executed.
