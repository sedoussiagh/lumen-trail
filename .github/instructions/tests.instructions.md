---
name: Tests
description: Deterministic test requirements and naming for Godot test code.
applyTo: "tests/**/*.gd,**/test_*.gd,**/*_test.gd"
---

- Follow `.github/architecture/TEST_STRATEGY.md`.
- Use `test_<behavior>_<outcome>` names and one behavioral reason per test.
- Test public behavior and invariants, not private implementation shape.
- Inject clocks and random streams; do not depend on real time or global RNG.
- Print seed, generator version, content version, and balance version on generation failure.
- Include success, boundary, invalid-command, pause/background, and recovery cases when applicable.
- Keep quick CI seed suites bounded; reserve the 100,000-seed gate for release validation.
- Do not weaken assertions to make generated code pass.

