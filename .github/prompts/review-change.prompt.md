---
name: review-change
description: Perform a read-only correctness, design, and scope review of a Lumen Trail change.
argument-hint: Provide a diff, branch, pull request, or files to review.
agent: mobile-qa-reviewer
---

Review `${input:change:the current change}` without editing files.

Use the `review-game-code` skill and compare the change to [gameplay](../specs/GAMEPLAY.md), [MVP scope](../specs/MVP_SCOPE.md), [architecture](../architecture/OVERVIEW.md), [coding standards](../rules/CODING_STANDARDS.md), and [Definition of Done](../rules/DEFINITION_OF_DONE.md).

Prioritize concrete defects affecting correctness, deterministic replay, fairness, save safety, touch UX, accessibility, localization, privacy, performance, or maintainability. Include file and line references, player impact, reproduction, and smallest correction. Do not report stylistic preference as a defect.

