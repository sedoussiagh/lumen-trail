# Non-functional requirements

## Performance

- Target 60 FPS during gameplay on supported devices.
- Acceptance target on reference Android devices: average at least 55 FPS, slowest 10% at least 50 FPS, slowest 1% at least 30 FPS.
- Keep gameplay free of runtime shader compilation hitches where practical.
- Pre-generate or incrementally generate the next sector outside critical interaction frames.
- Use object reuse for repeated particles, threats, previews, and route markers after profiling identifies allocation pressure.
- Profile the 3D world and 2D interface separately. Dynamic resolution may reduce 3D rendering cost, but must not make the interface or touch previews unreadable.
- Validate the fixed orthographic framing on the supported portrait phone and tablet aspect ratios without exposing unbuilt world edges or hiding required route choices.

## Stability

- No known crash, freeze, save corruption, or unrecoverable background/resume defect.
- Target user-perceived crash rate below 1% and ANR rate below 2% after release telemetry is available.
- Save writes are atomic: write a temporary file, validate it, then replace the previous save.
- Unknown or newer save fields must fail safely and preserve the old save.

## Determinism

- A seed plus content and generator versions reproduces route topology, events, and initial threat placement.
- Visual randomness uses a separate random stream and cannot alter simulation outcomes.
- Camera, lighting, animation, 3D physics, and navigation state cannot alter deterministic route decisions or run outcomes.
- Failing procedural tests always print the seed and versions.

## Mobile lifecycle

- Handle focus loss, phone interruption, backgrounding, low memory, orientation lock, safe areas, and audio interruption.
- Never advance the simulation while suspended.
- Resume to a paused, comprehensible state.

## Build quality

- Treat parser warnings configured by the project as errors in CI.
- Keep export secrets outside the repository.
- Pin engine and CI versions; upgrades require a dedicated compatibility change.
