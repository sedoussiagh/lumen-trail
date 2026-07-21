# ADR-0004: Orthographic 3D for the 2.5D visual direction

- Status: Accepted
- Date: 2026-07-21
- Owners: Project team

## Context

Lumen Trail needs a polished, non-pixel-art mobile presentation with strong silhouettes and a miniature-diorama composition. The original product wording specified high-definition 2D illustration, but the selected visual direction is now a genuine 3D world viewed orthographically to provide depth, lighting, height, and reusable environmental composition without adopting a free perspective camera.

The change affects the product promise, MVP scope, scene composition, asset pipeline, mobile rendering budget, viewport adaptation, and visual testing. It does not change deterministic gameplay rules, procedural topology, persistence, telemetry, privacy, monetization, or offline operation.

## Decision

- Present gameplay as stylized 3D through a fixed orthographic `Camera3D` in portrait orientation, producing a 2.5D miniature-diorama composition.
- Use the X/Z plane for route presentation and Y for visual height.
- Keep simulation state independent of 3D transforms. Views project route IDs and normalized route progress onto `Path3D` or `Curve3D` geometry.
- Render HUD and touch interaction in a resolution-independent 2D `CanvasLayer` above the world.
- Retain the Compatibility renderer for the MVP.
- Do not allow perspective projection or player-controlled camera rotation in the MVP.

## Alternatives considered

- **Keep high-definition 2D:** smallest implementation and rendering cost, but does not deliver the selected depth, lighting, and diorama direction.
- **Perspective 3D:** offers stronger depth cues, but adds framing, occlusion, touch-target, and asset-production complexity that does not improve the core tactical loop.
- **2D sprites imitating 3D:** can resemble a diorama, but limits dynamic composition and creates a larger sprite-production burden for route and camera variants.
- **Make no change:** rejected because it leaves the normative visual promise in conflict with the selected product direction.

## Consequences

- Environment, route, caravan, threat, and signal presentation assets become 3D resources.
- The initial vertical slice must establish orthographic camera angle, framing, readable scale, lighting, materials, and portrait viewport behavior before route-chunk production expands.
- Repeated geometry, transparent effects, materials, lights, and shadows require profiling on representative mobile devices.
- UI remains 2D and retains existing accessibility, safe-area, localization, and touch-target requirements.
- Deterministic tests remain independent of rendering. Presentation removal or substitution must not change a run result.
- No save, content, balance, or generator schema version changes are required by this specification-only decision. Future asset or presentation migrations remain reversible until production scenes depend on them; reversal after that point requires a superseding ADR and asset rework.

## Acceptance and rollout

- Product, MVP, architecture, scene, and non-functional documents contain no contradictory 2D-only gameplay direction.
- A visual-target scene demonstrates a fixed orthographic portrait view, readable caravan and threat silhouettes, and a 2D signal interface at supported aspect ratios.
- A gameplay-lab scene demonstrates route movement driven by deterministic simulation state rather than 3D physics or navigation.
- The five-minute representative run meets the performance targets in `specs/NON_FUNCTIONAL.md` on the approved Android and iOS reference devices.
- Physical-device review confirms that required route choices, signal previews, and threat indicators remain readable without rotating the camera.
