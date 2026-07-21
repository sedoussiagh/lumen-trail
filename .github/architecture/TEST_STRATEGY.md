# Test strategy

## Test layers

### Pure domain tests

Test route selection, signal effects, movement, lantern loss, Lastlight, score, and run outcomes without instantiating scenes.

### Generation property tests

Generate many seeds and assert connectivity, solvability, budget, safe-start, deterministic replay, and bounded attempts.

### Feature integration tests

Instantiate small feature scenes headlessly and verify controller commands, emitted events, pause/resume, and view binding.

### UI and lifecycle tests

Verify touch mapping, safe areas, focus loss, background/resume, localization expansion, reduced motion, and settings persistence. Use physical devices for behaviors the headless runner cannot represent.

### Performance tests

Profile representative runs on physical mid-range Android and supported iOS devices. Store device, build, scene, duration, average FPS, low percentiles, memory peak, and thermal observations.

## Test conventions

- Use Arrange, Act, Assert sections where helpful.
- One behavior per test; descriptive `test_<behavior>_<outcome>` names.
- Inject clocks and random streams.
- A seed failure must be independently reproducible.
- Tests may use fixed data fixtures but must not duplicate production balance logic.
- Avoid frame-count assertions when an event or simulated time assertion is possible.

## CI gates

- AI-pack metadata validation.
- JSON parse and smoke test.
- Headless project import.
- Domain and quick generation suite once implemented.
- Export validation after platform presets exist; signing remains outside CI for forks.

