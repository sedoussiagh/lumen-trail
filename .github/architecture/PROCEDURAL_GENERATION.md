# Procedural generation architecture

## Goal

Produce replayable route networks that feel surprising but remain readable, solvable, and reproducible.

## Pipeline

1. **Select skeleton:** choose a difficulty-appropriate directed graph shape.
2. **Assemble chunks:** connect authored route chunks with compatible ports.
3. **Place content:** allocate threats, environment interactions, and optional risk rewards through independent seeded streams.
4. **Static validation:** verify connectivity, port compatibility, bounds, spawn separation, and required landmarks.
5. **Budget validation:** verify at least one route works within the available signal and timing budget.
6. **Simulation probe:** execute a bounded simplified solver for critical sequences.
7. **Accept or retry:** record rejection reason; retry up to the configured maximum.
8. **Fallback:** use a known valid template with the same difficulty band.

## Determinism

- Never use the global random source.
- Name and derive random streams so adding cosmetic randomness cannot alter gameplay.
- Inputs are seed, generator version, content version, balance version, and mode.
- Chunk and event selection order is stable across platforms.
- Avoid relying on unordered dictionary iteration for gameplay decisions.

## Fairness properties

- The start is safe for the configured tutorial period.
- Threats are visible before the last reversible decision that exposes the caravan.
- At least one completion route exists at generation time.
- A fragile or blocked route is telegraphed before commitment.
- A branch may be risky but cannot require information hidden until after commitment.

## Tests

- Unit tests for chunk compatibility and graph invariants.
- Golden tests for a small set of named seeds.
- Property tests across 1,000 seeds in ordinary CI.
- Release gate across 100,000 seeds.
- Every failure prints full seed and version inputs locally.

