# UX and accessibility specification

## Input

- Support direct touch as the complete primary control scheme.
- Keep frequent controls at least 44 × 44 points and away from system safe areas.
- A tap selects a junction; a short directional drag or large button chooses a signal action.
- Never require two simultaneous fingers, rapid repeated tapping, or precise pixel selection.
- Pause automatically when the app loses focus. Resume only after an explicit player action.

## Required states

Every screen or asynchronous operation must define loading, empty, error, offline, interrupted, and resumed behavior where relevant. Core gameplay cannot require a connection.

## Perception

- Never encode state by color alone.
- Pair threat audio with directional visual indicators.
- Pair important visual events with optional sound and haptics.
- Support reduced motion by replacing camera shake, rapid zoom, and large flashes with restrained alternatives.
- Maintain readable contrast for HUD, previews, routes, and danger boundaries.

## Onboarding

- First interaction occurs within 20 seconds.
- Teach Guide through action, then introduce one Pursuing Shadow.
- Teach shared signal behavior by showing the same Guide redirect both caravan and Shadow.
- Introduce Anchor and Beacon in later sectors; do not front-load explanations.
- Allow replaying or skipping the tutorial after completion.

## Localization

- Store user-facing text in translation catalogs.
- Keys use `domain.section.element`.
- Proper nouns such as Lumen Trail, Guide, Anchor, Beacon, Lastlight, Shadow, Shade, and Sanctuary remain English unless a future terminology ADR says otherwise.
- Layout must tolerate at least 35% text expansion.

