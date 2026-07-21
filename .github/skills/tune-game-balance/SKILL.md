---
name: tune-game-balance
description: Propose, implement, or evaluate reversible Lumen Trail balance changes. Use for run pacing, signal timing, threat speed, resource budgets, difficulty bands, upgrade values, score rules, or seed-distribution problems.
---

# Tune game balance

1. State the observed player problem and separate evidence from intuition.
2. Identify one measurable hypothesis using [analytics](../../specs/ANALYTICS.md) or structured playtest evidence.
3. Locate the authoritative value under `data/`; do not change scripts to tune a value.
4. Propose the smallest reversible adjustment and record the previous value.
5. Select representative safe, average, risky, and known-edge seeds.
6. Verify safe start, route solvability, five-minute pacing, and signal invariants.
7. Compare results before and after without adding hidden adaptive difficulty.
8. Document outcome, confidence, sample limitations, and rollback trigger.

Do not solve difficulty with permanent power, grind, currencies, ads, purchases, or untelegraphed randomness.

