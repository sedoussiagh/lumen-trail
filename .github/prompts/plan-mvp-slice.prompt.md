---
name: plan-mvp-slice
description: Plan the smallest complete Lumen Trail vertical slice from an approved MVP requirement.
argument-hint: Describe the player-visible slice or cite an acceptance criterion.
agent: plan
---

Plan `${input:feature:the requested vertical slice}` for Lumen Trail.

Read [MVP scope](../specs/MVP_SCOPE.md), [gameplay](../specs/GAMEPLAY.md), [architecture](../architecture/OVERVIEW.md), [test strategy](../architecture/TEST_STRATEGY.md), and [Definition of Done](../rules/DEFINITION_OF_DONE.md).

Return:

1. Governing acceptance criteria and any blocking open decision.
2. The smallest player-visible vertical slice.
3. Files and feature owners likely affected.
4. Deterministic domain behavior before presentation work.
5. Tests, data, localization, lifecycle, accessibility, and performance checks.
6. Explicitly excluded follow-up ideas.

Do not edit files and do not expand MVP scope.

