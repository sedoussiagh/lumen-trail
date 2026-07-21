---
name: generate-tests
description: Generate focused deterministic tests for an existing Lumen Trail behavior.
argument-hint: Name the behavior or select the changed code.
agent: godot-implementer
---

Generate tests for `${input:behavior:the selected behavior}` using [test strategy](../architecture/TEST_STRATEGY.md) and [gameplay invariants](../specs/GAMEPLAY.md).

Cover public behavior, boundary conditions, invalid commands, and regression risk. Inject randomness and time. Use stable named seeds and print complete reproduction inputs on failure. Avoid private implementation assertions, frame-count sleeps, copied production formulas, and weakened assertions.

Run the narrow test set and report exactly what it proves.

