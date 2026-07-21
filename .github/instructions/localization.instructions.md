---
name: Localization
description: Translation key and proper-name rules.
applyTo: "localization/**/*.json"
---

- Use keys formatted as `domain.section.element` and keep the same key set in every locale.
- Keep Lumen Trail, Guide, Anchor, Beacon, Lastlight, Shadow, Shade, and Sanctuary in English unless an approved terminology ADR changes them.
- Preserve placeholders and plural variables exactly across locales.
- Avoid concatenating translated fragments in code.
- Test at least 35% text expansion and do not solve overflow by shrinking below accessible sizes.

