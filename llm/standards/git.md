# Git Standards

## Commits

- Use Conventional Commits and follow the repository's existing scope and wording conventions.
- For a 0.x version line, use `feat:` only when the user has explicitly approved the feature. Otherwise choose the accurate non-feature type; do not mislabel a feature merely to avoid asking for approval.
- A commit-message proposal must be based on staged changes only. Do not commit unless explicitly requested.

## Versioning and tags

- Keep the major version at zero unless the user explicitly requests a major-version change.
- Create one release tag per completed batch of changes. In 0.x, bump the minor version once for a batch containing an approved `feat:` commit; otherwise bump only the patch. Reset the patch to zero after a minor bump.
- Preserve the repository's existing tag prefix and formatting. If no tag exists, use `v0.0.0` as the baseline.
- Base the proposed release tag on committed changes since the latest tag. Do not tag uncommitted work.
- Present tag commands for the user to run; do not create tags unless explicitly requested.
