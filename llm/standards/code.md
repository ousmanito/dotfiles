# Code Standards

- Keep changes focused on the request. Avoid unrelated refactors, broad renames, and formatting churn.
- Reuse existing code when it fits the requirement. Improve or replace it when it is unsuitable; do not preserve a poor abstraction only for reuse.
- Prefer straightforward solutions. Add an abstraction when it removes real duplication or clearly separates responsibilities, even if it has one use.
- Follow the project's configured formatting, naming, typing, and migration conventions.
- Handle errors explicitly. Keep logs useful and consistent, and never log secrets or sensitive data.
- Preserve unrelated user changes. Do not introduce debug leftovers or unjustified TODOs.
