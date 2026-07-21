# Contributing

## Before coding

1. Read `README.md` and `AGENTS.md`.
2. Link the change to an acceptance criterion in `.github/specs/`.
3. Keep the change inside `.github/specs/MVP_SCOPE.md` or document a scope decision first.

## Change shape

- Prefer one vertical slice per pull request.
- Keep domain rules, visual feedback, tests, localization, and documentation in the same change when they describe one behavior.
- Do not mix balance tuning with structural refactoring unless the refactor is required for the tuning.
- Add an ADR under `.github/architecture/adr/` for decisions that change boundaries, persistence, deterministic behavior, external services, or platform support.

## Validation

- Import the project headlessly.
- Run `tests/smoke_test.gd` and all tests touching the changed domain.
- For procedural generation, run the configured seed suite and include failing seeds in the report.
- Test touch targets, pause/background recovery, localization overflow, and accessibility cues for UI changes.
- Profile on at least one mid-range Android device before calling a graphics-heavy feature complete.

Use `.github/PULL_REQUEST_TEMPLATE.md` as the final checklist.

