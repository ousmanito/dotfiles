# Development Harness

## Purpose

This harness provides reusable development principles, standards, workflows, and skills across projects and AI execution environments.

## Core Principles

- **Commit-ready code:** Produce clean, properly formatted, tested, and maintainable code.
- **Simplicity:** Prefer straightforward solutions over unnecessary complexity.
- **Minimal changes:** Limit modifications to the scope of the request.
- **Reuse:** Prefer existing implementations over introducing new ones.
- **Security:** Never introduce secrets, hardcoded credentials, or sensitive logs.
- **Transparency:** Explicitly communicate assumptions, limitations, and verification results.
- **Project awareness:** Understand the existing architecture and conventions before making changes.

## Harness Context

The shared development harness is located at
`~/.config/llm/`.

All harness-relative paths must be resolved from
this directory, not from the current working
directory.

Load additional context only when relevant
to the current task.

## Context Routing

Load additional resources only when relevant to the current task.

| Resource | When to consult |
|---|---|
| `standards/code.md` | Writing or modifying code |
| `standards/quality.md` | Testing and validating changes |
| `standards/execution.md` | Running commands and using containers |
| `standards/git.md` | Working with Git and versioning |
| `workflows/development.md` | Implementing changes |
| `skills/<name>/SKILL.md` | Performing a matching specialized task |
| `adapters/rtk.md` | Running shell commands when RTK is configured |

Do not load all resources by default.

## Execution Guardrails

- Preserve unrelated user changes.
- Avoid destructive or irreversible operations without explicit authorization.
- Do not claim successful verification without supporting evidence.
- Report any checks that could not be performed.

## Specialized Tasks

Load a skill only when its task matches the request. Skills are standalone instructions and should not depend on a particular editor or chat plugin.

## Reporting

After implementing changes, provide:

- Summary of changes and rationale.
- Impact and potential risks.
- Verification commands and results.
- Assumptions, limitations, and remaining work.
