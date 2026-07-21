---
name: implement-feature
description: Implement an approved Lumen Trail feature with tests and documentation.
argument-hint: Provide the feature, issue, or acceptance criterion.
agent: godot-implementer
---

Implement `${input:feature:the approved feature}` as the smallest complete vertical slice.

Use the `implement-godot-feature` skill. Read the governing files in [specs](../specs/), [architecture](../architecture/), and [rules](../rules/). Confirm it is inside [MVP scope](../specs/MVP_SCOPE.md) and not blocked by [open decisions](../specs/DECISIONS_REQUIRED.md).

Requirements:

- Keep gameplay deterministic and presentation separate.
- Use data-driven balance and localization keys.
- Add focused domain/integration tests and seed diagnostics.
- Handle applicable failure, pause, background, resume, offline, and accessibility states.
- Run relevant validation before finishing.

If implementation requires changing player behavior or architecture, stop and invoke the spec-change workflow instead of guessing.

