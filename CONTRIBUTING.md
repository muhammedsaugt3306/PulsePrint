# Contributing to Loop Lab

This repository is the durable source of truth for the Loop Lab product and engineering decisions. Read this guide before making changes.

## Required reading

1. AGENTS.md
2. skills/looplab/SKILL.md
3. skills/looplab/references/MILESTONES.md
4. The active milestone document
5. skills/looplab/references/CODE-ORGANIZATION-STANDARD.md
6. skills/looplab/references/CIRCLECI-PIPELINE.md
7. For any UI work: VISUAL-REFERENCE-PROTOCOL.md, UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md and UI-UX-QUALITY-GATE.md.

## Design

The final visual direction is user-led. The user has an interface they genuinely admire and will supply its name/link/screenshots when visual design begins. Do not invent the aesthetic or choose a palette/type/texture system before inspecting the reference and obtaining the user's approval. Until then, keep UI work functional and grayscale.

TWXstars is an engineering and UX discipline reference, not a visual template. Translate its continuity, state management, lifecycle, accessibility, performance and testing lessons into native SwiftUI. Do not copy its Flutter code or styling.

## Code quality

Code must be easy for another developer to read and maintain. Use meaningful folder names, focused files/types, clear dependency direction, explicit resource ownership, deterministic tests and documented decisions. Every directory must have a real responsibility. The root README and module guides must explain what the app does and how it works. Avoid monolithic files, god objects, dumping-ground folders and unnecessary abstractions.

## CI

- **Bitrise is the current primary provider for native iOS builds and simulator tests.** The active workflow is defined by the repository-root `bitrise.yml`; see `skills/looplab/references/BITRISE-PIPELINE.md`.
- CircleCI is retired for this project. `CIRCLECI-PIPELINE.md` is a historical note; do not reactivate another provider without the user's approval.
- The current Bitrise workflow is simulator-only. It does not create a release IPA, use release signing credentials, upload to TestFlight or deploy to the App Store.
- A normal Linux VPS can build/test Android but cannot run Xcode or build iOS. iOS tests require a managed macOS executor or supported self-hosted macOS runner.

## Development discipline

For each milestone: define the smallest vertical slice, implement, build, test, harden, test again, record evidence and update project documentation. A successful compile is not proof of device correctness. Never fake live SmartSpectra signals, physical-device results, audio quality evidence or CI passes.

## Product constraints

Loop Lab is a native iPhone Live Jam music-making experience with authored coherent music, Afro Groove as the first kit, percussion/bass/keys, real SmartSpectra signals, optional validated LIFT/SPARK expression commands, touch editing and local-first V1. No Loop Lab-owned backend, external music-generation API, analytics, advertising or social infrastructure is approved for V1.

## Page-by-page UI delivery

Follow skills/looplab/references/M02-UI-SHELL-PLAN.md. Implement one page or interaction slice at a time. The current page must build, perform its actual in-scope actions, preserve shared state/navigation, pass focused unit/UI tests and accessibility/layout checks, and have evidence recorded before work begins on the next page. Use grayscale wireframes until the user's admired interface reference has been inspected and approved. Never expose test fixtures, fake sensor values, fake playback or fake saved-loop data in production.
