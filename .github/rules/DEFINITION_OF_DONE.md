# Definition of Done

A change is complete only when all applicable items pass:

- Acceptance criteria are linked and satisfied.
- Behavior remains within MVP scope or has an approved spec/ADR change.
- Domain and integration tests cover the happy path, boundary cases, and failure path.
- Deterministic behavior has fixed-seed tests and reports the seed on failure.
- Loading, empty, error, offline, pause, interruption, background, and resume states are handled where relevant.
- Touch targets, safe areas, color-independent cues, reduced motion, haptics toggle, and text expansion are checked.
- User-facing text is localized; proper names remain consistent.
- Tunable values come from versioned data, not duplicated script constants.
- Telemetry is documented or explicitly marked unnecessary; no personal data is added.
- Headless import and tests pass.
- Performance impact is measured in proportion to risk.
- Documentation and decision records reflect player-visible or architectural changes.
- The pull request states which physical-device checks remain outstanding.

