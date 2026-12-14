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
- No Loop Lab-owned backend, external music-generation API, analytics or advertising in V1 unless a concrete requirement is approved. A centralized SmartSpectra credential broker is now a requested requirement, but do not build a custom proxy or return the master key to clients unless Presage confirms a supported short-lived token-exchange contract. See skills/looplab/references/SMARTSPECTRA-AUTH-ARCHITECTURE.md.
- If a product decision changes, update the skill and relevant reference files in the same change.

## Iteration rule

Work in small vertical slices. For each milestone: define acceptance criteria, implement, build, test, harden, test again, record evidence, and update documentation. Never claim success without verification.


## Mandatory UI/UX preflight

Before creating, editing or reviewing any screen, form, sheet, component, navigation flow or interaction, you MUST read:
- skills/looplab/references/UI-DESIGN-STANDARD.md
- skills/looplab/references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md
- skills/looplab/references/M06-SCREEN-BY-SCREEN-PLAN.md
- skills/looplab/references/IMPECCABLE-NATIVE-IOS-REFERENCE.md
- skills/looplab/references/SCREEN-ARCHITECTURE.md
- skills/looplab/references/TWXSTARS-ENGINEERING-REFERENCE.md
- skills/looplab/references/TWXSTARS-UIUX-RULES.md
- skills/looplab/references/UI-UX-QUALITY-GATE.md
- the relevant TWXstars source files, phased UI/UX documents and tests
- relevant Apple Human Interface Guidelines and SwiftUI documentation

This rule applies in every chat and every scheduled automation. Record which references were inspected. Transfer TWXstars engineering/UX lessons into native SwiftUI; do not copy Flutter code or TWXstars visual styling. Do not begin screen implementation until the preflight and acceptance criteria are written.

## Page-by-page UI delivery gate

For M02/M06 UI work, follow skills/looplab/references/M02-UI-SHELL-PLAN.md. Implement one page or interaction slice at a time. Do not start the next page until the current page's real actions, route transitions, state continuity, empty/error/recovery states, focused tests and accessibility/layout checks pass and evidence is recorded. Keep the six-screen scope; Settings & Privacy is supporting, system sheets are not custom pages. Never expose test fixtures or fake sensing/audio states in production.
