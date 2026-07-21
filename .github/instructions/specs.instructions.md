---
name: Specifications and architecture
description: Change-control rules for normative product and architecture documents.
applyTo: ".github/specs/**/*.md,.github/architecture/**/*.md,.github/rules/**/*.md"
---

- Write testable normative statements and explicit acceptance criteria.
- Update dependencies and affected documents together; do not leave contradictory rules.
- Record player-visible, persistence, platform, service, monetization, privacy, or architectural changes through the `change-game-spec` skill.
- Do not rewrite historical accepted ADRs. Supersede them with a new ADR.
- Distinguish current MVP requirements from future ideas.
- Preserve the no-ads, no-account, offline-first MVP unless a user-approved scope decision explicitly changes it.

