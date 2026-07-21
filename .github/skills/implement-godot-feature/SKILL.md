---
name: implement-godot-feature
description: Deliver a complete tested Godot vertical slice for Lumen Trail. Use when implementing or changing gameplay, UI, lifecycle, save, audio, or platform behavior from an approved acceptance criterion.
---

# Implement a Godot feature

1. Read `README.md`, `AGENTS.md`, the governing files in [specs](../../specs/), [architecture](../../architecture/), and [rules](../../rules/).
2. Link the task to explicit acceptance criteria and confirm it is inside `MVP_SCOPE.md`.
3. Check `DECISIONS_REQUIRED.md`. Stop if an unresolved choice materially changes player behavior or architecture.
4. Search for existing feature, data, localization, and test patterns.
5. Implement the smallest vertical slice in this order:
   - pure deterministic rule or typed command;
   - orchestration/controller behavior;
   - scene and presentation response;
   - data and localization;
   - focused tests.
6. Handle applicable invalid input, pause, background, resume, save failure, offline, reduced-motion, and accessibility states.
7. Run narrow tests, smoke test, and headless import.
8. Compare the result with [Definition of Done](../../rules/DEFINITION_OF_DONE.md).

Do not add speculative abstractions, generic managers, duplicate balance constants, hardcoded UI text, global randomness, or out-of-scope systems.

Report acceptance criteria, files changed, commands run, evidence, known risks, and physical-device checks still required.

