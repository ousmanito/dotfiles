# {{PROJECT_NAME}} — Project Development Context

This file extends the global development harness. Document only what is specific to this project; do not restate global principles or standards.

## Project Overview

<!-- dev-harness: describe the project's purpose, business domain, and primary responsibilities. -->

## Architecture

<!-- dev-harness: list the main components and where they live, for example `- Backend: backend/`. -->

## Development Environment

<!-- dev-harness: state how the project runs: local toolchain and versions, or the container services that are the source of truth. -->

## Project Commands

<!-- dev-harness: document the authoritative commands. Remove rows that do not apply. -->

| Task | Command |
|---|---|
| Install dependencies | |
| Run the application | |
| Run tests | |
| Lint and type-check | |
| Build | |

## Context Routing

{{CONTEXT_ROUTING}}

## Project-Specific Constraints

<!-- dev-harness: document only constraints that differ from or extend the global harness. Remove this section if there are none. -->

## Company Harness Context

<!-- dev-harness: optionnal section. -->

The company shared context is located at ~/.config/euris/docs.

All harness-relative paths must be resolved from this directory, not from the current working directory.

Load additional context only when relevant to the current task.

Consult the following resources when relevant:

- context/domain.md
- context/glossary.md
- context/shared-components.md
- standards/
- workflows/

Project-specific instructions remain in this repository.

## Verification

Use the project commands above to verify changes. Report any checks that could not be completed.
