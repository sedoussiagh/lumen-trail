# Changelog

All notable changes to Lumen Trail will be documented here.

The project follows semantic versioning after the first public build. During pre-alpha, use `0.y.z` versions and describe player-visible changes rather than implementation detail.

## [Unreleased]

### Changed

- Pinned the project, CI, and AI guidance to Godot 4.7.1 standard build.
- Batched Blender meshes by material after profiling, reducing the representative desktop scene from 118 to 72 draw calls without a visual regression.

### Added

- AI-ready project specification, architecture, rules, agents, prompts, and skills.
- Godot 4.7.1 portrait project configuration and headless test suites.
- Playable offline MVP shell with local settings, atomic best-score save, pause/resume, French and English localization, reduced motion, and haptics toggle.
- Deterministic twelve-sector five-minute run with Guide, Anchor, Beacon, Lastlight, Pursuing Shadow, Shadow Root, final Shade chase, four environmental interactions, and six temporary run upgrades.
- Original Blender source and eighteen optimized GLB assets for the orthographic 2.5D forest-night presentation.
- Android and iOS export presets without credentials or signing material.
