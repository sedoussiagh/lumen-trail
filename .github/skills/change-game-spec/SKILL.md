---
name: change-game-spec
description: Change or resolve Lumen Trail product, gameplay, MVP scope, architecture, persistence, platform, analytics, privacy, online, or monetization requirements before implementation. Use whenever a request conflicts with or is missing from normative specifications.
---

# Change the game specification

1. Describe the player or engineering problem and the evidence that it exists.
2. Trace affected product pillars, gameplay rules, MVP scope, UX, content, data, analytics, privacy, performance, testing, persistence, and operations.
3. Compare the smallest viable alternative and the option of making no change.
4. Update every affected normative document so no contradiction remains.
5. Create an ADR from `architecture/adr/ADR_TEMPLATE.md` for durable architectural, service, persistence, platform, or monetization decisions.
6. Add unresolved choices to `specs/DECISIONS_REQUIRED.md`; never hide them in implementation notes.
7. Define testable acceptance criteria, migration and rollback behavior, version impacts, and newly authorized implementation work.

Do not edit historical accepted ADRs to rewrite the past. Add a superseding ADR. Do not generate production gameplay code as part of the spec decision.

