---
name: pulseprint
description: Durable project memory and operating rules for building PulsePrint, an iOS human-sensing creative experience powered by SmartSpectra.
---

# PulsePrint Project Skill

## Product identity

**Name:** PulsePrint  
**Platform:** iPhone / iOS  
**Language/UI:** Swift + SwiftUI  
**Product line:** *Your body, drawn in light.*  
**Category:** human-sensing creative / interactive experience

PulsePrint must stand on its own as a product. It is not named or designed around the competition that motivated its first release.

## Output direction decision brief

Read `references/OUTPUT-DIRECTION-OPTIONS.md` before changing the product output. It compares three concepts and recommends Loop Lab (a body-rhythm music-making game) as a proposal pending the user's approval. Do not treat it as a locked decision until explicitly approved.

## Product thesis

The camera is the sensor, not the output.

PulsePrint uses live camera-derived human signals to create an expressive result the user wants to keep, replay, compare, and create again. A plain vitals dashboard, medical-looking chart, or random abstract blob is not enough.

The output is the primary reason to use PulsePrint.

## Current experience loop

1. Open PulsePrint.
2. Understand what it does in one sentence.
3. Explicitly consent to camera use.
4. Position the phone and body using real SmartSpectra validation feedback.
5. Start a short creative session.
6. Live signals visibly change the creation in real time.
7. Deliberate, safe interaction such as blink/double-blink can leave intentional marks.
8. The session resolves into a polished **PulsePrint**.
9. User can replay it in-app, save/export a finished image, and create another.
10. A local gallery can make repeat use rewarding without turning the app into a health tracker.

## Output rule: this is the most important unresolved design problem

Do not begin final UI polish until the result has a strong reason to exist.

The current direction is a **living signal print**: a generative visual artifact whose geometry and motion are produced by the session. However, the old “glowing contour blob” idea is only a starting point and is not automatically good enough.

The result must pass four tests:

- **Keep:** would a user save it?
- **Share:** could someone understand why it is special without a long explanation?
- **Repeat:** would a second session plausibly produce something meaningfully different?
- **Agency:** can the user intentionally influence the result without breaking measurement quality?

Preferred repeat-value ideas, in priority order:

1. A finished print plus an in-app motion replay of the exact session.
2. A small number of intentionally designed visual families/themes that share the same signal mapping.
3. Deliberate blink events that leave identifiable marks in the final piece.
4. A local “My Prints” collection ordered by date/session, without medical trends or health scoring.
5. Optional export of a still image first; motion export can follow if schedule allows.

Never label prints with inferred health, stress, anxiety, disease, personality, or emotional diagnoses.

## Signal mapping

Use only mappings we can explain technically and demonstrate visually.

Initial target:

- **Blinking**: immediate event/control; start interaction or create a deliberate visual mark.
- **Pulse rate / arterial pressure trace**: rhythm, pulse timing, line/particle emission, luminosity or micro-motion.
- **Upper chest breathing waveform / breathing rate**: slower geometry expansion, deformation, spacing, or flow.
- **Expressions**: optional enhancement only after core signals work reliably.
- **HRV**: not required for V1; 60-second warm-up makes it a poor dependency for the core loop.

The app must make it easy for a judge or developer to see which live SmartSpectra signal maps to which visual behavior.

## Product design non-negotiables

PulsePrint must not look like an AI-generated mockup.

Avoid:
- purple-neon-everywhere aesthetics
- unnecessary glassmorphism
- huge gradient buttons
- excessive rounded cards
- meaningless glowing particles
- verbose marketing text inside the app
- fake dashboards
- random gradients used as “premium”
- decorative UI that does not help the experience

Prefer:
- restrained native iOS typography
- a small neutral palette with one strong accent system
- clear hierarchy
- generous but intentional spacing
- subtle haptics
- purposeful motion
- one primary action per screen
- clean transitions
- edge-to-edge creative canvas where appropriate
- SF Symbols when they fit
- simple controls that look hand-designed, not template-generated

The result artwork may be expressive. The surrounding product UI should be quiet.

## Privacy and trust

- Explicit camera permission and in-app explanation before sensing.
- PulsePrint should not record or save raw camera video.
- Do not persist raw physiological streams by default.
- Save the final user-created artifact only when the user chooses to save it.
- SmartSpectra SDK telemetry is **disabled intentionally** in PulsePrint via `sdk.config.enableTelemetry = false`.
- Document any required SmartSpectra network/authentication behavior accurately.
- Do not use LLM Insights for V1.
- Do not add third-party analytics or advertising SDKs for V1.
- Never commit the Presage API key.

## SmartSpectra implementation direction

Use the official Swift SDK on iOS 17+.

Current integration assumptions to verify against live docs before coding:
- `import SmartSpectra`
- `let sdk = SmartSpectraSDK.shared`
- set `sdk.config.apiKey` for the challenge/sideload build
- set `sdk.config.enableTelemetry = false`
- configure requested metric bundles explicitly
- select/use the front camera while stopped
- call `try await sdk.start()` / `try await sdk.stop()`
- consume current results from `sdk.metrics`
- consume `sdk.validationStatus` and surface its human-readable guidance
- use a physical iPhone for live camera testing

For a public production distribution, reconsider OAuth instead of an embedded API key.

## Existing mobile engineering reference

Before designing navigation, screen states, performance budgets or testing, read `references/TWXSTARS-ENGINEERING-REFERENCE.md`. It records transferable patterns and pitfalls from the user's mature Flutter/iOS media app in `rahmon-tech/twxstars`. Reuse engineering lessons, not Flutter widgets or unrelated media-app services.

## Backend boundary

No PulsePrint-owned backend is planned for V1: no user login, cloud sync, remote gallery or server-side processing is in scope. SmartSpectra still uses Presage's authenticated service/network. API-key mode embeds a key in the app and is only a controlled development shortcut; a compiled key is extractable. Evaluate Presage OAuth + App Attest for production and confirm the physical-device signing path. Add a first-party backend only if a concrete product requirement appears. See `references/SMARTSPECTRA-IOS.md`.

## Submission discipline

Do not publish the official DEV contest entry until the functional app, live Presage signal, public setup instructions, demo video and code-verified Consent and Data Handling disclosure are ready. Round Two allows one entry; only the first is considered. See `references/CHALLENGE.md` and `references/PROJECT-STATUS.md`.

## Build/test strategy

- Swift + SwiftUI.
- GitHub repository: `muhammedsaugt3306/PulsePrint`.
- CI: CircleCI macOS executor.
- Produce an IPA/artifact through CI.
- Test on physical iPhone via the user's sideloading workflow (e.g. Sideloadly/iLoader).
- Keep secrets in CI environment/context, never in Git.
- Add automated tests around signal mapping and renderer determinism where possible.
- Do not rely on the iOS Simulator for live camera measurement.

## Challenge strategy

The challenge is a launch constraint, not the product identity.

Judging priorities:
1. use of underlying technology
2. usability and user experience
3. originality and creativity

PulsePrint should visibly qualify as an interactive experience because live human signals change what happens on screen.

Accessibility/wellbeing category should only be claimed if the finished product genuinely supports it; do not force the framing.

The public repo and demo must make SmartSpectra use easy to verify.

## Required submission evidence

Before submission:
- functional app
- public code repository
- clear setup instructions
- public demo video
- DEV post with required challenge tag
- explicit consent/data-handling disclosure
- storage/sharing/retention/deletion disclosure
- SDK telemetry disclosure
- optional AI-service disclosure if any is added
- no test/login credentials needed unless the app later adds login

## Development order

1. Product/output definition.
2. Minimal Swift project and CI build.
3. SmartSpectra integration + real camera signal proof.
4. Signal normalization/mapping layer.
5. Result renderer.
6. Result replay/save flow.
7. Positioning/validation UX.
8. Quiet, production iOS UI polish.
9. Privacy/settings documentation.
10. Demo, README, submission materials.

Do not reverse this order by polishing a fake UI before real signal capture works.

## Context preservation rule

At the end of every meaningful architecture/product milestone, update:
- this file for durable decisions,
- the relevant reference file,
- and the root README if the public product story changed.

Do not store secrets or private account data in these files.
