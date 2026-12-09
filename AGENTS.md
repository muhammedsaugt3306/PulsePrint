# PulsePrint agent instructions

Before changing this repository, read:

1. `skills/pulseprint/SKILL.md`
2. The relevant files under `skills/pulseprint/references/`

These files are the durable project memory for PulsePrint. They capture product intent, UX rules, SmartSpectra integration facts, privacy decisions, build strategy, and challenge requirements.

## Non-negotiables

- PulsePrint is a real standalone iOS product, not a contest-themed demo.
- Product code and product-facing README/UI must not be branded around a competition.
- The output is the product. Never reduce PulsePrint to a vitals dashboard.
- UI must feel intentionally designed and production-ready, not AI-generated.
- Prefer native iOS patterns, restraint, typography, spacing, motion, and clarity over gratuitous gradients, glass cards, neon, and decorative copy.
- Never commit API keys, signing credentials, Apple account data, or other secrets.
- Verify current SmartSpectra API signatures against the live official docs before implementing or migrating SDK code.
- Do not make diagnosis, treatment, medical-decision, or covert-monitoring claims.
- Camera use must be explicit and consensual.
- If a product decision changes, update the project skill/reference files in the same change so future sessions do not inherit stale assumptions.
