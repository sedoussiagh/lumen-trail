# Source layout

Code is organized by feature, with a small deterministic core:

- `autoload/`: only lifecycle-wide services such as settings, save, audio, and content registry.
- `core/`: pure rules, seeded random streams, shared value objects, and simulation contracts.
- `features/`: run, world generation, convoy, signals, and Shadows. Each feature owns its scenes and scripts.
- `ui/`: menus, HUD, tutorial, settings, accessibility, and reusable controls.
- `platform/`: filesystem, haptics, analytics, and future online adapters.

Do not create a generic `managers/` directory. Give every service a narrow responsibility and an owner.

