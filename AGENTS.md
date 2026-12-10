# Loop Lab — repository instructions

Before changing this repository, read:
1. skills/looplab/SKILL.md
2. The relevant references under skills/looplab/references/

These files are the durable product and engineering memory for Loop Lab.

## Non-negotiables

- Product name is **Loop Lab**, even if the GitHub repository has not yet been manually renamed from PulsePrint.
- Loop Lab is a real standalone iOS music-making game, not a contest-themed demo.
- The product is a Live Jam musical instrument controlled by live SmartSpectra signals, optional facial-expression commands and touch.
- The music must follow an authored musical grammar. Never create random notes and pretend they are sensor-driven.
- Every input must have a meaningful, testable musical effect.
- The UI must look intentionally designed and production-ready, not AI-generated.
- Use Swift and SwiftUI; use native AVFAudio for local music.
- Do not copy Akai MPC UI, brand assets or proprietary sounds.
- Use Apple HIG and the Loop Lab UI/UX craft standard.
- Verify current SmartSpectra APIs against official documentation before implementation.
- Test on a physical iPhone; Simulator cannot prove live camera signals.
- No medical, diagnostic, treatment, psychological or emotion claims.
- Camera use must be explicit and consensual.
- Do not commit API keys, OAuth plist, signing credentials or personal data.
- No Loop Lab-owned backend, external music-generation API, analytics or advertising in V1 unless a concrete requirement is approved.
- If a product decision changes, update the skill and relevant reference files in the same change.

## Iteration rule

Work in small vertical slices. For each milestone: define acceptance criteria, implement, build, test, harden, test again, record evidence, and update documentation. Never claim success without verification.
