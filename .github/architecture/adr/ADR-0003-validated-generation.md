# ADR-0003: Authored chunks with validated procedural assembly

- Status: Accepted
- Date: 2026-07-21

## Context

Fully random topology is hard to make readable and fair, while entirely hand-authored levels slow content production and reduce replayability.

## Decision

Authors build a small library of route chunks with declared ports and properties. A deterministic generator assembles them, places content through separate random streams, and rejects invalid or unsolvable results. Exhausted attempts use a known valid fallback.

## Consequences

- Chunk metadata and generator versions are part of reproducibility.
- Generation needs property tests and a bounded solver.
- Content creators can add variety without changing the core algorithm.
- A map is never accepted merely because its topology loaded successfully.

