# Roadmap Planning

Use this workflow to build the roadmap from project management documents, or to update it when they change.

The documents are a temporary input. Once this workflow is complete, the repository must be understandable without them.

1. Ask the user for the documents' location if it was not given. Read them, along with the existing roadmap, backlog, and project documentation.
2. Extract the objectives, milestones, scope, exclusions, dates, and constraints relevant to development. Distinguish what the documents state from what you infer.
3. Rephrase instead of copying. Leave out information that does not belong in Git, such as budgets, contract terms, personal data, and credentials. Ask when unsure.
4. Draft `roadmap.md`:
   - Give each milestone an identifier (`M1`, `M2`), an outcome, its scope and exclusions, and a target date only if a source states one.
   - List each source by title and version or date, not by a temporary path.
   - Record contradictions and missing decisions as open questions.
5. Derive `draft` tasks for the nearest milestone. Leave later milestones without tasks until they approach.
6. When updating an existing roadmap, present the differences first: added, changed, and removed items, and the tasks they affect. Let the user decide each conflict.
7. Present the proposal, then write the files after approval.

Do not commit, move, or delete the source documents. If they are inside the repository, tell the user so they can keep them out of Git.
