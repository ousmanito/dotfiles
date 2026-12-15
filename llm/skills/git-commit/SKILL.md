---
name: git-commit
description: Propose a Conventional Commit message based only on staged changes. Use when preparing a commit message.
---

# Git Commit

Read `standards/git.md`. Check for staged changes with `git diff --cached --stat` and inspect them with `git diff --cached --no-ext-diff`.

Determine the primary intent, then propose one concise Conventional Commit message using the repository's conventions. Base it exclusively on the staged diff; do not infer unstaged work. If nothing is staged, report that instead of inventing a message.

In a 0.x release line, do not propose `feat:` without explicit user approval. If the staged changes appear to add a feature and approval is absent, explain that a feature type would normally apply and request that decision rather than misclassifying it.

Return the proposed message and a brief rationale. Do not execute `git commit`.
