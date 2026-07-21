---
name: tune-balance
description: Propose and validate a reversible data-driven balance adjustment.
argument-hint: State the player problem, metric, or parameter to tune.
agent: game-design-guardian
---

Use the `tune-game-balance` skill for `${input:hypothesis:the balance hypothesis}`.

Read [gameplay](../specs/GAMEPLAY.md), [analytics](../specs/ANALYTICS.md), and the current data under `data/`. Separate observed evidence from intuition. Propose the smallest value-only change, test seeds and success metric. Protect safe-start, five-minute pacing, shared signal rules, and fairness.

Do not edit code or add progression systems to solve a tuning problem.

