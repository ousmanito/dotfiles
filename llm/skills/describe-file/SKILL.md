---
name: describe-file
description: Explain the purpose and role of a selected file in its project. Use when asked to describe a file.
---

# Describe File

Inspect the file supplied by the user and, when needed, nearby references or project documentation. Explain:

- The file's main responsibility.
- Its important inputs, outputs, or public interface.
- Its dependencies and how it fits into the surrounding architecture.

Keep the description grounded in the source. Distinguish observed behavior from inference, and note uncertainty where context is missing. Do not assume an editor buffer or plugin-provided context; ask for a path if no file can be identified.
