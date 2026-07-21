# ADR-0001: Offline-first MVP

- Status: Accepted
- Date: 2026-07-21

## Context

The first release must be achievable by a solo beginner, support short mobile sessions, and remain playable without connectivity. Accounts and synchronous services multiply implementation, QA, privacy, and operational scope without proving the core loop.

## Decision

The complete MVP is local and offline. No account, server, remote configuration, leaderboard, ad SDK, or analytics endpoint is required to play. Future shared seeds and friend ghosts must be adapters around the offline simulation.

## Consequences

- The deterministic simulation, seed, save, and content versions become stable boundaries.
- Competitive online scores cannot trust local results and will need a later server design.
- Offline lifecycle and save integrity receive MVP test coverage.

