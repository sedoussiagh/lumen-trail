---
name: generate-procedural-map
description: Implement, change, or diagnose Lumen Trail procedural route generation. Use for chunk assembly, seeded randomness, topology, content placement, fairness validation, solver probes, fallbacks, or failing map seeds.
---

# Generate a procedural map

Read [procedural generation architecture](../../architecture/PROCEDURAL_GENERATION.md), [gameplay fairness](../../specs/GAMEPLAY.md), and [test strategy](../../architecture/TEST_STRATEGY.md).

## Workflow

1. Define input versions and the named random stream affected.
2. Preserve stable ordering; never depend on global RNG or unordered dictionary iteration.
3. Assemble only compatible authored chunks.
4. Validate static topology, safe start, signal budget, telegraphing, and completion.
5. Run a bounded simplified solver for critical sequences.
6. Reject with a typed reason and retry up to the configured limit.
7. Return a known-valid fallback when attempts are exhausted.
8. Add a golden-seed test and a multi-seed property test.

For every failure, emit seed, generator version, content version, balance version, attempt, and rejection reason in local diagnostics. Production analytics may use only the documented seed hash.

Never repair an invalid generated map silently after the player has committed to it.

