# Architecture overview

## Shape

Lumen Trail uses a feature-first Godot structure around a small deterministic simulation core. It avoids both a single `GameManager` and a heavy enterprise abstraction layer.

```text
Presentation (scenes, animation, audio, haptics)
        ↓ commands              ↑ confirmed events
Feature controllers (run, convoy, signals, threats)
        ↓
Deterministic core (route graph, movement rules, effects, scoring)
        ↓
Adapters (content, save, platform, future analytics/online)
```

## Dependency rules

- `core` depends only on Godot value types and pure domain classes; it does not read scenes, input, filesystem, audio, or wall-clock time.
- `features` orchestrate domain rules and own feature scenes.
- `ui` reads view models and sends commands; it never edits the simulation directly.
- `platform` implements filesystem, haptics, analytics, and future network interfaces.
- `autoload` is reserved for lifecycle-wide services. A feature-specific controller is not an autoload.
- Data points inward through validated models. Presentation events flow outward after simulation confirmation.

## Rendering architecture

- Gameplay is presented as a stylized 3D world viewed through a fixed orthographic `Camera3D`, producing the intended 2.5D miniature-diorama composition in portrait orientation.
- World movement uses the X/Z plane and Y only for visual height. Simulation remains expressed as route IDs, graph decisions, and normalized route progress rather than scene coordinates.
- Route and entity views may sample `Path3D` or `Curve3D` geometry, but physics, navigation meshes, animation, lighting, and camera state never decide gameplay outcomes.
- HUD, signal controls, previews, pause screens, and accessibility indicators live in a resolution-independent 2D `CanvasLayer` above the 3D world.
- The MVP uses the Compatibility renderer. Changing renderer, camera projection, or allowing camera rotation requires a superseding ADR and renewed mobile performance validation.

## Initial autoload budget

At most four MVP autoloads:

- `AppState`: app lifecycle and high-level navigation.
- `ContentRegistry`: validated immutable content and balance configuration.
- `SaveService`: versioned atomic local persistence.
- `AudioService`: buses, preferences, and interruption recovery.

Do not add an autoload without documenting why ownership cannot remain in a feature scene.

## Data ownership

- `RunSimulation` owns current deterministic run state.
- `WorldGenerator` owns seed streams and produces immutable route plans.
- `RunController` owns the active simulation and translates player input into commands.
- Feature views own animation state only.
- `SaveService` owns serialization, migration, and atomic replacement, not gameplay decisions.

## Version fields

Persist and report:

- `save_schema_version`
- `content_version`
- `balance_version`
- `generator_version`
- `run_seed`
