# Decisions required

Record unresolved choices here instead of guessing during implementation. Resolve each item through a specification update or ADR before dependent production code is merged.

## Open

| ID | Decision | Needed before |
|---|---|---|
| DR-001 | Final public title and trademark/store-name clearance for “Lumen Trail” | Store assets and public launch |
| DR-004 | Minimum supported iOS and Android versions | Export and physical-device matrix |
| DR-005 | Save-slot behavior after app reinstall or platform backup restore | Public beta |
| DR-006 | Analytics provider, consent model, and data retention | Any remote telemetry |

## Resolved

| ID | Decision | Resolution |
|---|---|---|
| DR-R001 | Engine version | Godot 4.7.1 standard build |
| DR-R002 | Orientation | Portrait, one-hand direct touch |
| DR-R003 | MVP connectivity | Fully offline, no account |
| DR-R004 | Monetization | None in MVP |
| DR-R005 | Rendering direction | Stylized orthographic 3D with a fixed portrait camera, producing a 2.5D miniature-diorama presentation; 2D CanvasLayer UI and Compatibility renderer |
| DR-R006 | Four MVP environmental interactions | Fragile Bridge, Wind Path, Light Crystal, and Hiding Grass; Sanctuary remains the destination and Shadow Pool remains a post-MVP candidate |
| DR-R007 | Six temporary run upgrades | Lingering Guide, Deep Anchor, Wide Beacon, Quick Signals, Patient Signals, and Lastlight Reservoir; all are run-only data-driven trade-offs |
