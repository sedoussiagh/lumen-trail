# ADR-0002: Data-driven balance and localized text

- Status: Accepted
- Date: 2026-07-21

## Context

AI-generated code easily duplicates tunable numbers and display strings across scenes. That makes iteration, localization, and testing unreliable.

## Decision

Tunable gameplay values live in validated versioned files under `data/`. User-facing strings live in translation catalogs under `localization/`. Scripts reference stable content IDs and localization keys.

## Consequences

- Boot must validate required data before entering gameplay.
- Tests read production data or explicit fixtures rather than copied values.
- Scene files contain visual defaults only when they are not balance or localized content.

