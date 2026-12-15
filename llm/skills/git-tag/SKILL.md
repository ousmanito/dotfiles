---
name: git-tag
description: Propose the next version tag for a completed batch of committed changes. Use when preparing a release tag.
---

# Git Tag

Read `standards/git.md`. Find the latest tag with `git describe --tags --abbrev=0`; if the repository has no tag, use the `v0.0.0` baseline. Inspect commits since that tag with `git log <tag>..HEAD --format='%H %s'` and check for uncommitted work with `git status --short`.

Use only committed changes for the release batch. If there are no commits since the latest tag, report that there is no completed batch to tag. If relevant uncommitted changes remain, mention that they will not be included in the proposed tag.

Apply the versioning rules in `standards/git.md`. Bump the minor version once if the batch contains an approved `feat:` commit; otherwise bump the patch. Never bump the major version without explicit user direction. Preserve the existing tag prefix and formatting.

Return the current tag, the proposed next tag, a concise explanation of the bump, and one manual command of the form `git tag <new-tag> HEAD`. Do not create the tag.
