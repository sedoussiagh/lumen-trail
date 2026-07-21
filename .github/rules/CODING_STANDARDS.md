# Coding standards

## GDScript

- Use typed GDScript for variables, parameters, return values, signals, arrays, and dictionaries when representable.
- Follow the official Godot ordering and formatting conventions.
- Prefer explicit domain types over dictionaries crossing feature boundaries.
- Keep methods focused; split coordination from calculation.
- Use documentation comments for public classes, exported configuration, non-obvious invariants, and algorithms.
- Avoid `get_node()` chains across feature boundaries. Inject references, use owned child nodes, or emit signals.
- Avoid frame polling when an event or timer can express the behavior.
- Never use wall-clock time or global randomness inside deterministic simulation rules.

## Scene design

- A scene owns its children and may expose a narrow API.
- Composition is preferred over deep inheritance.
- UI scenes do not mutate domain state directly; they issue commands to a controller.
- Presentation effects listen to confirmed simulation events.
- Do not place balance values or user-facing strings in `.tscn` files when they belong in data or localization.

## Error handling

- Treat missing required content as a developer error with a clear message and safe boot failure.
- Treat corrupt optional save data as recoverable; retain the prior file when possible.
- Never swallow errors silently.
- Include seed and content versions in local generation diagnostics.

