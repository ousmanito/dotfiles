# Implementation Planning

Use this workflow to decide how to implement a `ready` task. Skip it when the change is small and the approach is obvious.

1. Confirm that the task is `ready`. If not, refine it first.
2. Inspect the code involved, the project's architecture, conventions, and tests. Look for existing implementations to reuse.
3. Choose the simplest approach that meets the acceptance criteria. Mention an alternative only when the trade-off is real, and ask the user to decide when it is significant.
4. Write the plan from `templates/plan.md`:
   - Name the actual files and components involved.
   - Order the steps so that the project keeps working after each one.
   - Link each acceptance criterion to a verification.
5. If planning shows that the task is too large or its scope is wrong, return to task refinement.
6. Present the plan. After approval, save it as `.agents/planning/plans/<task-id>.md` and set the task's `Plan` field.

Do not start the implementation unless the user asks. If the approach changes during execution, update the plan.
