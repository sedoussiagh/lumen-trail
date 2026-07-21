---
name: Typed GDScript
description: GDScript implementation rules for deterministic mobile gameplay.
applyTo: "**/*.gd"
---

- Use static types for parameters, returns, member variables, signals, arrays, and dictionaries when supported.
- Follow `.github/rules/CODING_STANDARDS.md` and `.github/rules/NAMING.md`.
- Keep `_process` and `_physics_process` small. Prefer events, timers, and fixed simulation ticks over scattered frame polling.
- Do not use global randomness, wall-clock time, unordered dictionary traversal, or presentation state for deterministic outcomes.
- Inject or construct named `RandomNumberGenerator` streams from the run seed.
- Use typed domain commands and events across feature boundaries.
- Avoid unchecked casts, silent fallbacks, deep `$../../` paths, and broad autoload state.
- Load tunable values through `ContentRegistry`; never copy values from `data/gameplay_balance.json` into constants.
- Add documentation comments for public APIs, invariants, exported values, and non-obvious algorithms.
- Every behavior change requires a focused test or an explicit documented reason a physical-device test is the only valid check.

