---
name: verify-mobile
description: Audit a feature against Lumen Trail mobile UX, lifecycle, accessibility, and performance gates.
argument-hint: Name the scene, feature, or build being verified.
agent: mobile-qa-reviewer
---

Use the `verify-mobile-quality` skill to audit `${input:target:the selected feature}`.

Read [UX and accessibility](../specs/UX_ACCESSIBILITY.md) and [non-functional requirements](../specs/NON_FUNCTIONAL.md). Run safe automated checks, then produce a physical-device matrix for anything that cannot be proven headlessly.

Cover portrait safe areas, 44-point touch targets, one-hand reach, interruption, pause/background/resume, offline launch, reduced motion, haptics toggle, color-independent cues, text expansion, frame pacing, memory, battery and thermal risk.

