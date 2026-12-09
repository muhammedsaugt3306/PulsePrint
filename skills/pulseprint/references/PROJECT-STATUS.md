# PulsePrint project status

As of: 2026-12-10  
Repository: https://github.com/muhammedsaugt3306/PulsePrint  
Contest: Presage SmartSpectra SDK Challenge — Round Two

## Honest status

PulsePrint is at the product-definition and documentation stage. It is **not yet a working app and is not ready for the contest submission post**.

The GitHub repository is public, but its current tree contains project instructions and planning/reference documents only. It has no Swift source, Xcode project, SmartSpectra dependency, CircleCI workflow, automated tests, live signal proof or demo video.

## Completed documentation

- Product thesis and output hypothesis.
- Product/design principles rejecting generic AI-looking UI.
- Initial six-screen proposal (not locked).
- SmartSpectra iOS API, signal, auth and telemetry notes.
- Challenge Round Two rules and submission checklist.
- TWXstars Flutter/iOS engineering reference.
- Initial delivery milestones.
- Draft screen architecture and navigation/state outline.

## Not completed

- Output concept selection and sample print validation.
- Final signal-to-artwork mapping.
- Final screen count and navigation decision.
- Detailed specification for every screen and its error/interruption states.
- Final visual design system and reviewed iPhone layouts.
- SwiftUI app and Xcode project.
- Pinned SmartSpectra package and working SDK integration.
- Real live Presage signal test on a physical iPhone.
- Signal/session engine and deterministic renderer.
- Local artifact persistence, replay, export and gallery.
- CircleCI build/test workflow.
- Unit/UI/device test evidence and performance hardening.
- Code-verified privacy disclosure.
- Public setup instructions, demo video and final DEV entry.

## Backend decision — scoped, not absolute

No PulsePrint-owned backend is planned for V1 because there is no user login, cloud sync, remote gallery, multi-device account or server-side processing requirement.

SmartSpectra itself still uses Presage's authenticated service/network. The SDK's API-key quickstart embeds the key in the app and is suitable only as a controlled development shortcut; a compiled key is extractable. The production route to evaluate is Presage OAuth with App Attest, subject to confirming the physical-device signing path. A first-party backend is reconsidered only if a concrete product requirement demands it.

Telemetry is intended to be disabled using `sdk.config.enableTelemetry = false` before readiness checks and measurement. This does not disable SDK authentication/network traffic. The final privacy disclosure must match the code and current official SDK documentation.

## Next work, in order

1. Define and compare 2–3 output concepts. Decide what is genuinely worth keeping, sharing and repeating.
2. Prove the required live signal with the actual SmartSpectra Swift SDK on the physical iPhone. Do not use mocked data as contest evidence.
3. Lock signal mappings and the replayable artifact format.
4. Lock the screen architecture and write detailed specifications for every screen/state.
5. Define the final visual system and review device layouts.
6. Implement the native iOS app, tests and CircleCI gates incrementally.
7. Harden lifecycle, performance, memory, thermal, battery, interruption, save/export and privacy behaviour.
8. Record the demo, finish public setup instructions and submit one complete DEV entry.

## Contest submission decision

Do not publish the official DEV submission post yet. The entry must be a functional app with at least one live Presage signal, a public code repository with setup instructions, a demo video and a complete Consent and Data Handling section. Only one entry is allowed and the first is the one considered.

Round Two deadline: December 27, 2026 at 11:59 PM Pacific Time (December 28 at 8:59 AM Nigeria/WAT). Winners: January 14, 2027.
