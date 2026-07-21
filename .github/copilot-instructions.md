# Lumen Trail repository instructions

Lumen Trail is a Godot 4.7.1 portrait tactical mobile game. It is a fully offline MVP for Android and iOS. A three-lantern caravan moves automatically through procedurally assembled paths while a living shadow advances. The player places Guide, Anchor, and Beacon signals; every signal follows the same documented rules for caravan and hostile entities.

## Read before changing code

- Start with `README.md` and `AGENTS.md`.
- Product and player behavior: `.github/specs/PRODUCT.md`, `.github/specs/GAMEPLAY.md`, `.github/specs/MVP_SCOPE.md`.
- Technical boundaries: `.github/architecture/OVERVIEW.md` and the domain-specific architecture file.
- Completion gate: `.github/rules/DEFINITION_OF_DONE.md`.
- Do not guess an unresolved product or architecture choice. Record or resolve it through `.github/specs/DECISIONS_REQUIRED.md` and an ADR when required.

## Non-negotiable behavior

- Keep the complete MVP playable offline without accounts, ads, purchases, servers, currencies, paid power, energy, loot boxes, or streak punishment.
- Keep portrait one-hand touch and a target run of five minutes.
- Signals affect allies and threats consistently; presentation cannot secretly change simulation results.
- Procedural generation is seeded, deterministic, bounded, validated for solvability, reproducible, and equipped with a known-valid fallback.
- Never create an unavoidable loss from hidden random placement.
- All user-facing text uses localization keys. Proper content names remain English in every locale.
- Never collect or log personal data, secrets, raw device identifiers, advertising IDs, or free-form user content.

## Code shape

- Use typed GDScript and Godot style conventions.
- Keep deterministic calculations in small pure domain objects where practical; keep visual nodes focused on presentation.
- Organize by feature under `src/features/`; do not create a generic manager layer or speculative framework.
- Limit autoloads to lifecycle-wide services documented in the architecture.
- Communicate across scene boundaries through typed commands, signals, and stable IDs, not deep node paths.
- Tunable values come from validated versioned files under `data/`. Do not duplicate them in scripts or scenes.
- Use independent seeded random streams for generation, simulation events, and cosmetics.
- Add tests with every behavior change. Any seed-dependent failure must print the seed and content/generator versions.

## Delivery workflow

1. Link the requested behavior to acceptance criteria and MVP scope.
2. Search for existing patterns and data definitions.
3. Implement the smallest complete vertical slice, including failure and lifecycle behavior.
4. Add or update tests, localization, telemetry documentation, and specs in the same change.
5. Run relevant tests and headless import validation.
6. Check touch accessibility, reduced motion, safe areas, offline behavior, background/resume, and mobile performance in proportion to risk.
7. Report verified commands, unresolved risks, and physical-device checks still required.

If code and specification disagree, stop. Use the spec-change workflow; never silently reinterpret the requirement.
