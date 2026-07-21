---
name: fix-bug
description: Diagnose and fix a reproducible Lumen Trail defect without broad refactoring.
argument-hint: Provide symptoms, reproduction steps, logs, and seed if applicable.
agent: godot-implementer
---

Fix `${input:bug:the reported defect}`.

First reproduce or reduce the failure. For generation or simulation defects, capture run seed, generator version, content version, and balance version. Identify the violated specification or invariant. Add a failing regression test before the fix when practical.

Make the narrowest safe correction. Do not change balance, public behavior, save format, or architecture unless the relevant spec is updated first. Run regression, smoke, and import validation, then report root cause, test evidence, and residual device checks.

