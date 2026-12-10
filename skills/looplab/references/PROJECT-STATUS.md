# Loop Lab — project status

As of: 2026-12-10.  
Repository currently named: muhammedsaugt3306/PulsePrint (user plans to rename it manually).  
Product name: **Loop Lab**.

## Product decisions
- Music-making game / micro-instrument, not visual art.
- Live Jam mode selected.
- User's body signals influence music; facial-expression classifications may trigger learned LIFT/SPARK commands; touch controls provide deliberate arrangement.
- First palette: Afro Groove.
- First tracks: percussion, bass, keys/melody.
- Local constrained music engine; no external music-generation API.
- No Loop Lab-owned backend for V1.
- Admin dashboard deferred.

## Completed
- TWXstars engineering reference.
- Contest compliance reference.
- SmartSpectra integration and telemetry research.
- Loop Lab product direction and three-track concept.
- Live Jam interaction model and proposed signal semantics.
- Initial music-engine grammar and UI craft standards.
- Milestone 01 scope and acceptance criteria written.

## Not completed
- Native SwiftUI app and Xcode project.
- Pinned SmartSpectra dependency in app.
- Physical-device SmartSpectra proof.
- Audio renderer, original sound kit and tested compositions.
- Real signal-to-audio mapping.
- Expression command reliability/coexistence tests.
- Final screen-by-screen visual design.
- CircleCI workflow and test evidence.
- Audio export, local library and remix.
- Code-verified privacy disclosure.
- Demo video and DEV submission.

## Current milestone
**Milestone 01 — Live Jam feasibility and interaction contract. Started; no implementation or device proof claimed.**

See MILESTONE-01.md.

## Immediate next work
1. Build the minimal Swift app/core structure.
2. Verify exact SmartSpectra Swift package version and current APIs.
3. Prove camera + real pulse/breathing/expression data on physical iPhone.
4. Implement one authored Afro Groove kit and local audio engine.
5. Connect real signals to audible variations.
6. Test facial expressions during body measurement and choose concurrent or phased control.
7. Run automated tests, CircleCI and physical-device hardening.

## Backend decision
No first-party backend is needed for local-only V1. Presage's own authentication/service traffic remains external. Reassess only if accounts, cloud sync, server-side processing or remote sharing become real requirements.

## UI quality
Do not use generic AI-generated UI. Follow UI-DESIGN-STANDARD.md; use Apple HIG, real iPhone review and user-approved references. SwiftUI is the implementation tool, not the design decision-maker.
