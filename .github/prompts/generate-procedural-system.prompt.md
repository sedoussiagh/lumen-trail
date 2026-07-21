---
name: generate-procedural-system
description: Implement or revise deterministic, validated procedural route generation.
argument-hint: Describe the generator component, chunk rule, or fairness property.
agent: godot-implementer
---

Use the `generate-procedural-map` skill for `${input:generator_change:the requested procedural-generation change}`.

Read [gameplay fairness](../specs/GAMEPLAY.md), [generation architecture](../architecture/PROCEDURAL_GENERATION.md), [non-functional requirements](../specs/NON_FUNCTIONAL.md), and [test strategy](../architecture/TEST_STRATEGY.md).

Implement deterministic named random streams, bounded attempts, explicit rejection reasons, solvability validation, and known-valid fallback behavior. Add golden-seed and property tests. Do not use hidden adaptive difficulty, global RNG, unordered collection iteration, or cosmetic randomness in simulation decisions.

Finish by reporting tested seed counts and any failing seed with all version inputs.

