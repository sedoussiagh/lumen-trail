# Data flow

## Boot

1. Load and validate localization and `data/gameplay_balance.json`.
2. Load settings and the latest valid save.
3. Build an immutable `ContentRegistry` snapshot.
4. Enter the title screen; do not require network availability.

## Start run

1. Select or receive a seed.
2. Derive independent simulation, generation, event, and cosmetic random streams.
3. Generate a route plan from authored chunks.
4. Validate topology, budgets, spawn safety, and completion.
5. Fall back to a known valid plan if attempts are exhausted.
6. Construct `RunSimulation` and bind presentation views.

## Player command

```text
Touch → InputController → typed command → RunController
      → RunSimulation validation → state mutation → domain events
      → views/audio/haptics/analytics adapters
```

Rejected commands return a reason for UI feedback and tests. Presentation never predicts a persistent simulation result without reconciliation.

## Save

1. Serialize versioned state to a temporary file.
2. Parse and validate the temporary file.
3. Preserve a recoverable previous copy.
4. Atomically replace the active save.
5. Never block or corrupt the active run when an optional save fails.

