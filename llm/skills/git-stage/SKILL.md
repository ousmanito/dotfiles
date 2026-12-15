---
name: git-stage
description: Analyze working-tree changes and propose coherent Git staging groups and commands. Use when deciding what to stage.
---

# Git Stage

Inspect the repository state with `git status --short`, `git diff --no-ext-diff`, `git diff --cached --no-ext-diff`, and `git ls-files --others --exclude-standard` as needed. Follow the local execution instructions for running shell commands.

Group unstaged and untracked changes by coherent intent, not only by directory. Report already staged changes separately so they are not accidentally restaged. For each proposed group:

1. Briefly describe its purpose.
2. List the affected paths.
3. Give a shell-safe `git add -- 'path' ...` command. Quote every path.
4. If one file contains unrelated changes, recommend interactive staging with `git add -p -- 'path'` and explain the split.
5. Suggest an accurate Conventional Commit message. Follow `standards/git.md`; do not propose `feat:` without explicit approval.

Do not run staging commands. If there are no eligible changes, say so. Do not infer file contents for untracked files without inspecting them.
