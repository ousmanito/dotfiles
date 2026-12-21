# Diagram conventions

## Core rules

- Title each diagram with a clear subject and scope.
- Keep component labels short but unambiguous.
- Consistently distinguish external actors, internal components, data stores and trust boundaries; explain the distinction in a legend if non-obvious.
- Arrows must have a meaningful direction. Label with action, data or protocol when it prevents ambiguity.
- Use consistent alignment, margins, spacing and shape dimensions.
- Keep unrelated edges from cutting through nodes, labels or boundaries.
- Use color only to communicate meaning and ensure the diagram remains readable without color.
- Avoid excessive decorations, gradients and long text blocks.

## Diagram-specific guidance

### Architecture/context

- Show system boundary and external actors.
- Label dependencies and meaningful protocols.
- Separate logical architecture from deployment topology.

### Data flow

- Mark sources, destinations, transformations and stores.
- Display trust boundaries if relevant.
- Distinguish asynchronous vs synchronous flows where necessary.

### Sequence

- Arrange participants consistently and order interactions in time.
- Explicitly depict relevant alternatives, errors and timeouts where supported.
- Avoid confusing a sequence diagram with a dependency graph.

### Deployment

- Include environments and runtime units if verified.
- Label network connections and ports only if verified from configs or reliable docs.
- Never expose secrets or internal production identifiers unnecessarily.

## Visual review

Inspect for: overlap, overflow, ambiguous arrow direction, disconnected edges, invisible labels, irrelevant clutter and missing relationships. Always check semantic accuracy against inspected source files.
