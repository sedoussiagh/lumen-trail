# Security and privacy rules

- Never commit API keys, certificates, provisioning profiles, keystores, passwords, access tokens, or analytics secrets.
- Never log personal data, advertising identifiers, tokens, free-form user content, precise location, or full platform account identifiers.
- Treat imported assets, plugins, scripts, and agent skills as untrusted until reviewed.
- Pin dependencies and GitHub Actions to trusted versions; prefer official sources.
- Validate all loaded JSON before use and bound array sizes, string lengths, recursion, and generation attempts.
- Save only what the offline game requires. Document each new persisted field and its migration behavior.
- Future leaderboard clients are untrusted. Never make local scores authoritative for rewards or competitive ranking.
- Advertising and analytics SDKs require an ADR, privacy review, store disclosure review, and explicit configuration isolation.

