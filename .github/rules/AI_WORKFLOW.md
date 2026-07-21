# AI code-generation workflow

## Before editing

1. Read repository-wide and path-specific instructions.
2. Read the governing specifications, architecture, and open decisions.
3. Restate the acceptance criteria and identify out-of-scope temptations.
4. Search for existing patterns before creating new abstractions.

## While editing

1. Implement one end-to-end behavior at a time.
2. Keep simulation deterministic and presentation separate.
3. Add tests in the same change.
4. Do not invent content values, identifiers, analytics properties, or platform requirements.
5. If a missing choice changes player experience or architecture, stop and use the `change-game-spec` skill.

## Before finishing

1. Run the narrowest relevant tests, then smoke/import validation.
2. Check generated files for hardcoded UI text, duplicate balance values, unsafe randomness, hidden node coupling, and missing lifecycle states.
3. Compare the result against the Definition of Done.
4. Summarize files changed, behavior delivered, tests run, known risks, and physical-device checks still required.

