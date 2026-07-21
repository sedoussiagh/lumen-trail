# ADR-0005: Standardize on Godot 4.7.1

- Status: Accepted
- Date: 2026-07-21
- Owners: Project team

## Context

The project configuration was opened with Godot 4.7 while the repository specifications, AI guidance, and CI workflow still pinned Godot 4.6.3. This mismatch risks local and CI import differences, incompatible generated GDScript guidance, and unrepeatable validation.

Godot 4.7.1 is the current stable maintenance release in the selected 4.7 series. The project team selected Godot 4.7 for the MVP.

## Decision

- Standardize the project on the Godot 4.7.1 standard build and typed GDScript.
- Pin CI downloads to 4.7.1.
- Keep `project.godot` feature metadata at the engine-managed `4.7` series value.
- Require Godot 4.7.1 for local development, scene import validation, and headless tests until a superseding ADR approves another engine upgrade.

## Alternatives considered

- **Remain on Godot 4.6.3:** avoids an engine upgrade but contradicts the existing project configuration and the chosen local toolchain.
- **Use an unpinned 4.7 series version:** permits silent variation across local development and CI, making failures less reproducible.
- **Move to Godot 4.8 development builds:** rejected because development snapshots are outside the stable MVP baseline.

## Consequences

- Documentation, AI instructions, and CI use the same engine pin.
- Existing content must be imported and smoke-tested using 4.7.1 before MVP scene production begins.
- This specification-only migration does not alter gameplay rules, save schema, content schema, generator version, privacy behavior, or monetization.
- Reverting requires a superseding ADR and a compatible project import/CI verification.

## Acceptance and rollout

- `README.md`, `AGENTS.md`, Copilot guidance, resolved decisions, and CI all reference Godot 4.7.1.
- A Godot 4.7.1 headless CI import and smoke test pass.
- Godot Forge diagnostics report no Godot 3 API usage in generated MVP scripts.
- Physical Android and iOS validation remains required once the first playable scene exists.
