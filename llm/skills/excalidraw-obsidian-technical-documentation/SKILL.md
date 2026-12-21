---
name: technical-documentation
description: Analyze software systems and create or maintain accurate technical documentation in Markdown with optional Excalidraw architecture, flow, sequence and deployment diagrams through the Obsidian Excalidraw MCP server. Use when documenting codebases, APIs, infrastructure, integrations, data flows, or architectural decisions.
---

# Technical Documentation

## Purpose

Produce maintainable, source-grounded technical documentation. Markdown communicates behavior, interfaces, assumptions and decisions; Excalidraw diagrams clarify relationships and flows. Do not generate diagrams for their own sake.

## Preconditions

- Read the relevant repository files and any existing documentation before drawing conclusions.
- If a diagram is requested, ensure Obsidian Desktop is running, both Excalidraw and Excalidraw MCP plugins are enabled, and a target Excalidraw drawing is open.
- Use the available MCP tools connected to the plugin's Streamable HTTP endpoint (`http://127.0.0.1:25920/mcp` by default). Do not require the optional stdio relay or a separate canvas server.
- MCP configuration belongs to the agent/client, **not** to this skill. If the tools are unavailable, explain this and continue with Markdown and optionally a Mermaid source diagram; do not claim to have edited Excalidraw.
- Discover actual tool input schemas at runtime. Do not assume input parameters based on another Excalidraw MCP implementation.
- The bridge listens on local loopback; a remote agent cannot connect without an explicitly configured secure connection.

## Workflow

### 1. Establish scope and evidence

1. Determine the documentation audience, intended question, target output and desired detail level from the request and repository conventions.
2. Inspect code, configs, interfaces, infrastructure definitions, tests and relevant docs. Prefer executable sources of truth over speculation.
3. Note known facts, uncertain facts and assumptions. Never invent dependencies, routes, ports, protocols, security properties or runtime behavior.
4. Check for an existing document or diagram to update before creating another.

### 2. Choose deliverables

Choose the minimum documentation that answers the request:

- System context: actors, external systems and boundaries.
- Containers/components: services, modules, dependencies and interfaces.
- Data flow: data origin, transformation, storage, trust boundaries.
- Sequence: ordered interactions, triggers, errors and responses.
- Deployment: environments, runtime units and communication paths.
- API reference: endpoints, schemas, auth, examples and failure modes.
- Decision record: context, alternatives, trade-offs and outcome.

Prefer Markdown for precise or lengthy descriptions. Use diagrams for topological or temporal relationships. Avoid duplicating entire paragraphs in shapes.

### 3. Plan the diagram

Before calling drawing tools:

1. List nodes and edges with concise, specific labels.
2. Define boundaries, flows and direction (usually left-to-right for pipelines or top-to-bottom for layers).
3. Group by function or trust boundary; keep spacing consistent and avoid crossing arrows.
4. Prefer a single clear question per diagram. Split overly dense diagrams.
5. Never include secrets, bearer tokens, API keys, private credentials or sensitive production data in diagrams or exports.

See `references/diagram-conventions.md` for conventions.

### 4. Inspect and edit through MCP

Tools exposed by the **Obsidian Excalidraw MCP plugin by quangliz** (not other Excalidraw MCP projects):

- Inspect: `get_scene_info`, `get_elements`, `search_elements`, `get_selected_elements`, `set_view`.
- Draw/edit: `create_elements`, `update_elements`, `delete_elements`, `connect_elements`, `add_mermaid`.
- Arrange: `align_elements`, `restack_elements`, `clear_scene`.
- Verify/export: `check_layout`, `export_image`.

Follow these rules:

1. Inspect the active scene and identify the intended target file before editing. Set a `filePath` only when supported by the actual tool schema.
2. For updates, locate existing elements and reuse IDs whenever possible, rather than deleting the whole drawing.
3. Build primary shapes before connecting them; use the returned IDs and the tool's verified schema.
4. Prefer batched creation if supported, then connect and align.
5. Use `add_mermaid` when it is a better starting point, but still inspect the resulting scene.
6. Never use `clear_scene` or delete unrelated elements without explicit user authorization. Do not treat `confirm: true` as sufficient user permission.
7. Never set a custom `id` on text elements: let the plugin generate it. The note stores each text as `text ^id` and only recognizes 8-character alphanumeric IDs; any other ID makes Obsidian merge the text into the next valid block when the note is reloaded.
8. `create_elements` ignores `label` on arrows. To label an arrow between two shapes, use `connect_elements` with `label`; for free arrows (e.g. sequence messages between lifelines), add the label as a separate text element.

### 5. Verify and iterate

1. Call `check_layout` after edits. Address relevant overlap, text overflow, misrouted or disconnected arrow warnings.
2. Inspect the scene and, when possible, use `export_image` to review the actual visual output.
3. Check semantic correctness independently: labels, edge direction, missing elements, grouping, ambiguous arrows and completeness against source material.
4. Repeat edits and checks as needed. A passing layout check does not guarantee architectural correctness.
5. Report limitations if the image cannot be inspected or if a warning cannot be resolved.

### 6. Write and integrate Markdown

Use a suitable subset of:

- Title, purpose and scope.
- Context and architectural overview.
- Diagram with legend where needed.
- Component responsibilities and interfaces.
- Key flows and failure scenarios.
- Constraints, security considerations and operational notes.
- Design rationale/trade-offs and known limitations.
- Evidence: relevant file paths and references.

When `export_image` supports saving to a vault-relative path, use that feature only for an authorized target location. For an Obsidian note, link to the persisted drawing or exported image using valid vault paths. For a repository, prefer a tracked editable source plus any required render, with paths relative to the Markdown file. Do not assume a PNG export updates the editable `.excalidraw.md` file or that the Obsidian vault is inside the code repository.

### 7. Final review

Before completion:

- Does the description match the code and config inspected?
- Are all essential components and flows represented?
- Are unknowns explicitly called out?
- Is the diagram readable and free of significant layout warnings?
- Do Markdown links and diagram paths resolve?
- Has existing work been preserved?
- What was created or modified, and what was not verified?

## Operating principles

- Evidence first, presentation second.
- Small, targeted changes rather than global redraws.
- Explicit source-of-truth and provenance.
- No destructive canvas operations without authorization.
- Transport-agnostic skill: depend on discovered MCP tool capabilities, not a particular agent runtime.
- Fail gracefully when the MCP server or visual inspection is unavailable.

## Example invocation

"Document the authentication flow of this repository. Analyze the routes, middleware and session handling; write `docs/authentication.md`, and create an Excalidraw sequence diagram in the open Obsidian drawing. Verify the layout and explain any uncertain behavior."
