# Changelog

All notable changes to Lumen Trail will be documented here.

The project follows semantic versioning after the first public build. During pre-alpha, use `0.y.z` versions and describe player-visible changes rather than implementation detail.

## [Unreleased]

### Changed

- Pinned the project, CI, and AI guidance to Godot 4.7.1 standard build.
- Batched Blender meshes by material after profiling, reducing the representative desktop scene from 118 to 72 draw calls without a visual regression.
- Lowered the fixed orthographic camera for a stronger 2.5D angle and remodeled the caravan, Sanctuary, routes, Pursuing Shadow, and Shade with locally generated Blender geometry.
- Replaced HUD branch buttons with direct branch and area selection in the 3D world, while retaining cancellation and keyboard navigation.
- Lastlight now rewards shared-signal and environmental risk instead of a hard-coded right-branch choice; environmental danger sides alternate deterministically.
- Implemented the Wide Beacon radius in deterministic simulation and added a regression test for latching before expiration.
- Added shared UI and material styling, a diorama menu, signal previews, threat intent, an irregular shadow boundary, pulses, improved buttons, and a dedicated Lastlight meter.
- Re-profiled the polished representative scene at 1080×1920: 60 FPS and 94 draw calls with the new effects active.

### Added

- AI-ready project specification, architecture, rules, agents, prompts, and skills.
- Godot 4.7.1 portrait project configuration and headless test suites.
- Playable offline MVP shell with local settings, atomic best-score save, pause/resume, French and English localization, reduced motion, and haptics toggle.
- Deterministic twelve-sector five-minute run with Guide, Anchor, Beacon, Lastlight, Pursuing Shadow, Shadow Root, final Shade chase, four environmental interactions, and six temporary run upgrades.
- Original Blender source and eighteen optimized GLB assets for the orthographic 2.5D forest-night presentation.
- Android and iOS export presets without credentials or signing material.
- Automated direct-touch integration coverage and portrait framing captures for 720×1280, 1080×1920, a tall phone, and a tablet ratio.
