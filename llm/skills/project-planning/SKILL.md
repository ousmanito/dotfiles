---
name: project-planning
description: Plan project work tracked in the repository under .agents/planning/. Use when building or updating a roadmap from project management documents, creating or refining backlog tasks, writing an implementation plan for a task, or picking the next task to carry out.
---

# Project Planning

## Purpose

Turn product objectives into tasks that are ready to implement, and keep their progress visible in the repository.

```
project documents -> roadmap -> backlog -> plan (optional) -> execution
```

| Resource | Holds |
|---|---|
| `.agents/planning/roadmap.md` | Objectives, milestones, sources, open questions |
| `.agents/planning/backlog.md` | Tasks in priority order, with their status |
| `.agents/planning/plans/<task-id>.md` | Implementation plan of one task |

If `.agents/planning/` is missing, propose `project-harness new --dir <project> --planning`.

## Choose the Workflow

Load only the workflow that matches the request, from this skill's directory.

| Request | Workflow |
|---|---|
| Create or update the roadmap, or derive the first tasks | `workflows/roadmap-planning.md` |
| Clarify, split, or prioritize tasks | `workflows/task-refinement.md` |
| Decide how to implement a ready task | `workflows/implementation-planning.md` |
| Carry out a task | Execution, below |

Also apply project-specific rules from the project's `.agents/workflows/` when they exist.

## Rules

- Project management documents are authoritative for objectives and milestones. The repository is authoritative for the technical breakdown and its progress.
- Record task status only in `backlog.md`, never in the roadmap or a plan.
- Never invent an objective, a date, a priority, or an acceptance criterion. Record what is missing as an open question.
- Show the proposed changes and get the user's approval before writing the roadmap, changing priorities, or removing a task.
- Preserve user-written content.

## Task Format

```markdown
### T-001 — Short title

- Status: draft
- Milestone: M1
- Depends on: none
- Plan: none

Goal: the outcome and why it matters.

Acceptance criteria:

- [ ] Observable, verifiable result
```

- Number tasks sequentially and never reuse an identifier.
- Position in the Tasks section expresses priority, highest first.
- `draft`: not yet clear enough to implement. `ready`: refined. `in-progress`: being implemented. `blocked`: cannot continue; state the reason on the status line. `done`: accepted.
- When a task is done, move it to the Done section as one line: `- T-001 — Short title (M1, YYYY-MM-DD)`.

## Execution

1. Take the task named by the user, or propose the first `ready` task whose dependencies are done. If the task is still `draft`, refine it first.
2. Set its status to `in-progress` and read its plan, if any.
3. Implement and verify it using the global development workflow and the project's commands.
4. Check each acceptance criterion against evidence. Mark the task `done` only when all are met; otherwise leave its status accurate and report what remains.
5. If the work reveals new tasks, propose them as `draft` instead of widening the current one.
