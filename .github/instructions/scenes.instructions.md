---
name: Godot scenes and resources
description: Composition and ownership rules for Godot scene and resource files.
applyTo: "**/*.tscn,**/*.tres,project.godot"
---

- Follow `.github/architecture/SCENE_TREE.md`.
- Prefer small composed scenes over deep inheritance.
- A scene owns its child nodes; cross-feature access uses a documented API or signal.
- Do not store user-facing text, gameplay balance, content IDs derived from labels, or secrets in scene files.
- Keep touch controls inside safe areas and at least the configured minimum target size.
- Ensure UI anchors support tall phones, tablets, and text expansion.
- Presentation effects may observe confirmed events but may not determine route, collision, score, lantern loss, or run outcome.
- Preserve the fixed orthographic 3D camera, 2.5D presentation, portrait orientation, 2D `CanvasLayer` interface, and Compatibility renderer unless an approved ADR changes them.
