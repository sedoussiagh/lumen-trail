---
name: GitHub workflows
description: Security and reliability rules for CI and repository automation.
applyTo: ".github/workflows/**/*.yml,.github/workflows/**/*.yaml,.github/scripts/**/*"
---

- Give workflows minimum permissions and no write permission unless the workflow purpose requires it.
- Use official actions where possible and review any third-party action before addition.
- Never print secrets or upload signing material.
- Keep validation deterministic and reproducible locally.
- Pin the Godot version used by CI to the project version.
- Separate unsigned validation from platform signing and store release workflows.
- A skipped test must be visible and justified; do not silently convert failures into success.

