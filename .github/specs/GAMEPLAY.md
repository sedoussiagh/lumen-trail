# Gameplay specification

## Core loop

1. Reveal the next route fragment and its hazards.
2. Read the caravan, threat, and advancing-shadow positions.
3. Place or withhold a signal at a junction.
4. Accept the consequences as every affected entity obeys the same signal rule.
5. Choose a safer route or a riskier route with a better score opportunity.
6. Reach the Sanctuary with as many lanterns as possible.

## Run structure

| Phase | Target time | Purpose |
|---|---:|---|
| Safe opening | 0:00–0:30 | Teach movement and one signal |
| First pressure | 0:30–2:00 | Introduce the first Shadow and route risk |
| Tactical build | 2:00–3:30 | Combine signals, hazards, and one upgrade choice |
| Escalation | 3:30–4:15 | Reduce spare capacity and combine threats |
| Final chase | 4:15–5:00 | Reach the Sanctuary while a large Shade advances |

Times are balance data, not script constants.

## Caravan

- Starts with three lanterns.
- Moves automatically along connected routes.
- Losing one lantern reduces score and audiovisual intensity but does not immediately end the run.
- The run fails when no lantern remains or the remaining caravan is consumed by the advancing shadow.
- The run succeeds when at least one lantern reaches the Sanctuary.

## Signals

### Guide

Assigns the outgoing branch used by every entity that reaches its junction while active.

### Anchor

Slows every entity inside its area. It buys thinking time but also delays the caravan.

### Beacon

Attracts eligible nearby entities toward its junction. It can rescue a straggler or lure a Shadow onto a dangerous branch.

## Signal invariants

- A signal never secretly distinguishes allies from threats.
- A signal preview shows the affected junction, direction or radius before placement.
- Tactical selection slows simulation to the configured time scale.
- The player selects a signal, then confirms it by touching the highlighted branch or world-space area; separate left/right HUD buttons are not required.
- Placement may be cancelled until the first entity crosses or enters the signal effect.
- Visual shape, color, animation, and sound identify every signal.

## MVP threats

- **Pursuing Shadow:** selects the shortest currently valid route toward the nearest lantern and obeys signals.
- **Shadow Root:** blocks one route until triggered or bypassed; its occupied path must be visible before commitment.
- **Shade:** final-chase pressure entity; it is escaped rather than defeated.

## Environment

The four MVP environmental interactions are:

1. **Fragile Bridge:** a clearly marked route edge collapses after the first complete entity crossing and becomes blocked for every later entity.
2. **Wind Path:** a directional route edge applies the same visible movement-speed modifier to every entity travelling through it.
3. **Light Crystal:** the first eligible entity to touch it releases one telegraphed pulse that briefly slows every entity in its radius and delays the advancing shadow by a configured amount.
4. **Hiding Grass:** every targetable entity inside the marked area is temporarily excluded from Pursuing Shadow target selection; entities already committed to a route do not teleport or silently retarget.

Environmental interactions use the same deterministic route, area-effect, duration, and telegraphing primitives as signals and threats. Their occupied branch is assigned deterministically from the run seed and sector rather than always using the same side. Each interaction is visible before the last reversible route decision. `Shadow Pool` remains a post-MVP content candidate. `Sanctuary` is the run destination and does not count as one of the four interactions.

## Temporary run upgrades

The MVP offers exactly six data-driven upgrades. They apply only to the active run and preserve the shared signal rules:

1. **Lingering Guide:** Guide remains active for one additional eligible crossing, including threat crossings.
2. **Deep Anchor:** Anchor has a smaller radius but a stronger movement slowdown for every affected entity.
3. **Wide Beacon:** Beacon has a larger attraction radius but a shorter active duration for every affected entity.
4. **Quick Signals:** all signals recover sooner but remain active for less time.
5. **Patient Signals:** all signals remain active longer but recover more slowly.
6. **Lastlight Reservoir:** Lastlight slows the world for longer but requires more charge before activation.

Upgrade values and trade-offs live in versioned balance data. No upgrade grants permanent power, changes faction eligibility, or survives the result screen.

## Lastlight

Risky, skillful play fills a single emergency meter. Charge comes from a signal affecting multiple eligible sides of the chase, from committing the caravan to a telegraphed environmental risk, or from losing a lantern. Merely selecting a fixed left or right branch grants no charge. The MVP effect slows all threats and the advancing shadow for a short configured duration. It cannot create leaderboard advantage through payment or advertising.

## Fairness

- Threat intent is telegraphed before the player commits.
- A generated sector must have a validated completion path within its command budget.
- The first 30 seconds contain no unavoidable loss.
- A loss screen records the causal event and seed for debugging, using no personal data.
