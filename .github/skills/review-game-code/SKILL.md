---
name: review-game-code
description: Review Lumen Trail code or diffs for player-facing correctness, deterministic replay, procedural fairness, Godot architecture, test quality, privacy, accessibility, mobile lifecycle, and MVP scope. Use for pull requests and pre-merge reviews.
---

# Review game code

Perform a read-only review against [gameplay](../../specs/GAMEPLAY.md), [MVP scope](../../specs/MVP_SCOPE.md), [architecture](../../architecture/OVERVIEW.md), [coding standards](../../rules/CODING_STANDARDS.md), and [Definition of Done](../../rules/DEFINITION_OF_DONE.md).

Prioritize:

1. Incorrect or inconsistent signal, movement, score, lantern, or run-outcome behavior.
2. Non-determinism, impossible seeds, hidden information, unbounded generation, or missing fallback.
3. Save corruption, lifecycle loss, offline dependency, privacy leak, or secret exposure.
4. Touch, safe-area, localization, reduced-motion, or color-only accessibility failures.
5. Frame-critical allocation, expensive polling, or rendering work with plausible mobile impact.
6. Untested behavior and architecture coupling that makes future changes unsafe.
7. Scope additions forbidden by the MVP.

For each finding, give severity, exact location, violated criterion, player or operational impact, reproduction, and smallest correction. Do not report preferences without a concrete failure mode.

