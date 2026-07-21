---
name: Data and balance
description: Validation and compatibility rules for gameplay data.
applyTo: "data/**/*.json"
---

- Use stable `snake_case` keys and explicit integer `schema_version` fields.
- Keep gameplay values in data and consume them through validated typed models.
- A balance change must state its hypothesis, affected metrics, test seeds, and rollback value.
- Preserve backward compatibility or add a documented migration.
- Do not add duplicate derived values that can drift from a source field.
- Reject invalid required data at boot with a clear developer-facing error.
- Never add secrets, remote endpoints, personal data, or store credentials.

