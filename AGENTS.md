# AI development instructions — Lumen Trail

## Read first

- Read `README.md`, then the specifications and architecture documents relevant to the task.
- Treat `.github/specs/`, `.github/architecture/`, and `.github/rules/` as normative.
- Never silently change game design to make implementation easier. Record an unresolved choice in `.github/specs/DECISIONS_REQUIRED.md` or add an ADR.

## Non-negotiable product rules

- Keep the complete MVP playable offline without an account.
- Keep runs near the five-minute target and controls usable with one hand in portrait orientation.
- Signals affect allies and threats according to the same documented rule set.
- Procedural maps must be deterministic from a seed, validated for solvability, and reproducible in tests.
- Randomness must create variety, never an unavoidable loss.
- Do not add ads, purchases, currencies, energy, paid power, paid loot boxes, or streak punishment to the MVP.
- Proper content names remain in English in every locale. All interface text is localized; never hardcode user-facing text in scenes or scripts.
- Do not collect or log personal data, tokens, advertising identifiers, full device identifiers, or free-form user content.

## Engineering rules

- Use Godot 4.7.1 and typed GDScript.
- Keep deterministic rules outside scene nodes when practical. Prefer `RefCounted` domain objects and small orchestration nodes.
- Use signals for events across scene boundaries; avoid deep node-path coupling and global mutable state.
- Store tunable values in `data/`, not duplicated constants in scripts or UI.
- Use stable `snake_case` content identifiers and explicit schema versions.
- Separate simulation state from presentation. Animations, particles, sound, and haptics must not decide gameplay outcomes.
- Add or update tests with every behavior change. Seed-dependent failures must report the seed.
- Profile before optimizing, but respect the mobile budgets in `.github/specs/NON_FUNCTIONAL.md`.

## Required workflow

1. Identify the governing acceptance criteria.
2. Confirm the task is inside MVP scope.
3. Implement the smallest complete vertical slice.
4. Cover success, failure, pause/background, and save/resume behavior where applicable.
5. Run relevant headless tests and import validation.
6. Update specifications, telemetry documentation, and decisions when behavior changes.
7. Report what was verified and what remains unverified on physical Android and iOS devices.
