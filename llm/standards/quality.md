# Quality and Definition of Done

A change is complete when its relevant quality checks have been considered and the result is ready to review or commit.

- Add or update tests when the change affects behavior and the project has an applicable test setup.
- Run configured lint, type-check, test, and build commands when relevant to the change. Do not invent a tool or claim a check passed when it was not run.
- Update documentation and migrations when the change requires it.
- Do not add unjustified TODOs, secrets, debug output, or sensitive logs. Pre-existing TODOs are not blockers by themselves.
- Report the commands run and their results, plus any checks that could not be run.
