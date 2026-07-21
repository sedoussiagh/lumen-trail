# Lumen Trail

Lumen Trail is a portrait, offline-first tactical mobile game for iOS and Android. The player guides a three-lantern caravan through procedurally assembled paths while a living shadow consumes the world from behind. Signals affect both the caravan and hostile creatures, creating fast risk-versus-reward decisions in runs that target five minutes.

This repository is a Godot 4.7.1 starter and an AI-ready specification pack. The first milestone is a single-player MVP with no ads, accounts, purchases, or real-time multiplayer.

## Source of truth

Read these documents before generating or changing code:

1. [Product specification](.github/specs/PRODUCT.md)
2. [Gameplay specification](.github/specs/GAMEPLAY.md)
3. [MVP scope](.github/specs/MVP_SCOPE.md)
4. [Architecture overview](.github/architecture/OVERVIEW.md)
5. [Definition of Done](.github/rules/DEFINITION_OF_DONE.md)

If implementation and specification disagree, stop and update the specification through the [spec-change process](.github/skills/change-game-spec/SKILL.md) before changing behavior.

## Technology

- Engine: Godot 4.7.1, standard build, typed GDScript.
- Rendering: orthographic 3D with a 2.5D presentation, portrait, Compatibility renderer.
- Platforms: Android and iOS.
- Runtime: fully playable offline; online challenges are post-MVP.
- Content: data-driven values under `data/`; localized strings under `localization/`.
- Tests: headless Godot smoke tests plus deterministic domain and generation tests.

## Planned repository layout

```text
src/
  autoload/                 Small cross-cutting services only
  core/                     Pure deterministic rules and shared types
  features/
    run/                    Run lifecycle and difficulty timeline
    world_generation/       Chunk assembly, validation, seeds
    convoy/                 Caravan movement and lantern state
    signals/                Guide, Anchor, Beacon
    shadows/                Threat movement and interactions
  ui/                       Menus, HUD, tutorial and accessibility
  platform/                 Save, haptics, analytics adapters
data/                       Balance and content values
localization/               Translation catalogs
tests/                      Headless tests and fixtures
assets/                     Source and imported audiovisual assets
```

## Start

1. Install Godot 4.7.1.
2. Open `project.godot`.
3. Run the headless smoke test when Godot is on `PATH`:

   ```powershell
   godot --headless --path . --script res://tests/smoke_test.gd
   ```

4. Use the prompts under `.github/prompts/` to plan and implement the first vertical slice.

## Current playable MVP

- Main scene: `res://src/app/app.tscn`.
- Visual target: `res://src/presentation/labs/visual_lab.tscn`.
- Gameplay laboratory: `res://src/presentation/labs/gameplay_lab.tscn`.
- Generated twelve-sector run: `res://src/features/run/mvp_run_screen.tscn`.
- Original Blender source: `assets/models/source/lumen_trail_mvp.blend`.
- Android and iOS presets are present in `export_presets.cfg`. Signing credentials are intentionally absent.
- Signal controls use direct world-space touch targets with color-independent icons, tactical previews, cancellation, threat intent, and a dedicated Lastlight meter.
- The polished portrait presentation uses a lower fixed orthographic camera, shared mobile materials, an accessible UI theme, deterministic environment-side previews, and restrained world-space VFX.

The local Windows environment still requires Android export templates/SDK tools and a macOS/Xcode machine for signed iOS export. Minimum supported OS versions remain unresolved in `DR-004`; the presets therefore do not override Godot's platform minimums.

The complete offline entry point is `res://src/app/app.tscn`; press `F6` or run the project from Godot 4.7.1 to start from the menu.
