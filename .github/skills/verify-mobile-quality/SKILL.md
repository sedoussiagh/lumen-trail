---
name: verify-mobile-quality
description: Verify Lumen Trail changes against mobile touch, accessibility, lifecycle, stability, performance, battery, and visual-clarity requirements. Use before merging UI, effects, gameplay scenes, persistence, or platform integrations.
---

# Verify mobile quality

Read [UX and accessibility](../../specs/UX_ACCESSIBILITY.md), [non-functional requirements](../../specs/NON_FUNCTIONAL.md), and [Definition of Done](../../rules/DEFINITION_OF_DONE.md).

## Automated checks

- Run headless import, smoke, domain, and relevant integration tests.
- Inspect touch target configuration, anchors, localization keys, pause handling, and deterministic separation.
- Profile frame-critical loops and allocations when the change adds entities, particles, shaders, pathfinding, or generation.

## Physical-device matrix

Record device/OS/build and verify:

- portrait safe areas and one-hand reach;
- touch accuracy and cancellation;
- focus loss, interruption, background, resume, and audio recovery;
- offline cold launch and save recovery;
- reduced motion, haptics toggle, color-independent cues, and text expansion;
- average FPS, low percentiles, memory peak, battery and thermal behavior.

Clearly separate proven results, inferred risks, and unperformed checks. Never claim simulator or desktop evidence proves physical mobile behavior.

