# AI development pack

This directory configures GitHub Copilot and compatible agents for Lumen Trail.

## Layers

| Folder/file | Purpose |
|---|---|
| `copilot-instructions.md` | Always-on repository context and non-negotiable rules |
| `instructions/` | Rules automatically applied to matching paths |
| `agents/` | Selectable specialist personas with restricted tools |
| `prompts/` | Reusable slash-command workflows |
| `skills/` | Detailed workflows loaded when relevant |
| `specs/` | Normative product and gameplay requirements |
| `architecture/` | Boundaries, data flow, generation, tests, and ADRs |
| `rules/` | Coding, privacy, scope, naming, and Definition of Done |
| `workflows/` | Deterministic validation in GitHub Actions |

## Recommended use

1. Use `/plan-mvp-slice` before implementing a new feature.
2. Use `/implement-feature` for a scoped acceptance criterion.
3. Use `/generate-procedural-system` only after reading the generation architecture.
4. Use `/review-change` and `/verify-mobile` before opening a pull request.
5. Use `/change-spec` whenever a request alters player behavior, scope, persistence, platform support, monetization, or architecture.

Prompts and custom agents are editor features and may remain in preview. The normative specifications and rules remain valid even when an editor does not expose those UI features.

