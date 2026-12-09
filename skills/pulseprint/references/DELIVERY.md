# PulsePrint delivery plan

Last reviewed: 2026-12-10. This is a plan, not a report of completed implementation.

## Goal

Ship the smallest product that feels complete, looks intentionally designed, proves real SmartSpectra integration, and produces an output people would actually want to create again.

## Current stage

**Product definition and documentation only. No functional iOS app has been implemented yet.**

The public repository currently contains project instructions and planning/reference documents only. There is no Swift/Xcode app target, SmartSpectra package dependency, CircleCI workflow, automated test suite, live-signal proof or demo video.

## Milestone 0 — Output proof (not complete)

Before final UI polish:
- define 2–3 genuinely different output concepts;
- assess each for keep/share/repeat/agency;
- choose one output family and define what makes a print recognisable;
- decide exact live signal-to-visual mappings;
- define the saved artifact and replay model;
- create and review a small set of deterministic sample outputs.

Do not polish the home/consent screens around an unproven output.

## Milestone 1 — Product and screen specification (not complete)

- agree the V1 screen count and navigation;
- define each screen's purpose, content hierarchy, controls and transitions;
- specify first-load, ready, low-quality, permission-denied, network/auth failure, interruption, cancellation, save-failure, empty-gallery and recovery states;
- define the design tokens and interaction/accessibility rules;
- review the actual iPhone layouts before implementation.

The current six-screen map is a proposal only, not a locked specification. See `SCREEN-ARCHITECTURE.md`.

## Milestone 2 — iOS skeleton + CI (not started)

- SwiftUI iOS 17+ app;
- bundle identifier selected;
- exact SmartSpectra package version pinned;
- commit `Package.resolved`;
- CircleCI macOS build/test workflow;
- secrets/config injected without logging;
- build artifact available;
- physical-device install path proven.

## Milestone 3 — SmartSpectra proof (not started)

Create a temporary internal integration/inspector screen that shows:
- SDK processing state;
- actual `ValidationStatus` and guidance;
- at least one live Presage metric (prefer pulse and/or breathing);
- confidence and sample timestamps where available;
- blink events if included;
- enough evidence to correlate live metric changes with renderer input.

Success means real values/events from the SDK on the physical test iPhone. A mock, static value, sample video or generated signal does not satisfy the contest requirement.

## Milestone 4 — Signal engine (not started)

Normalize SDK updates into app-domain events:
- pulse rhythm;
- breathing waveform/rhythm;
- blink event and deliberate double-blink if validated;
- quality/ready state;
- timestamp, confidence and session identity.

Keep the renderer independent of SmartSpectra protobuf/model types. Ignore stale events from stopped or superseded sessions. Bound buffers and serialize camera/session lifecycle ownership.

## Milestone 5 — Renderer/output (not started)

Requirements:
- visibly reacts to real live signals;
- different sessions produce meaningfully different results;
- deliberate user interaction leaves identifiable marks;
- deterministic enough to replay the same completed session;
- creates a clean, high-quality still;
- no unexplained random decoration;
- CPU-heavy rendering and image encoding do not block the UI.

## Milestone 6 — Product UX (not started)

Implement only the agreed screen architecture:
- home/create;
- camera consent/privacy;
- positioning/readiness;
- live creation;
- result/replay/save/share;
- local My Prints gallery;
- supporting inspector/settings/privacy surfaces as specified.

Use real SDK validation hints. Preserve user state where appropriate. Keep the creative output dominant and the surrounding iOS UI restrained.

## Milestone 7 — Privacy, tests and quality (not started)

- telemetry disabled before readiness/session if that remains the product decision;
- no raw video storage by PulsePrint;
- no raw metric persistence by default;
- artifact save is user-initiated;
- actual storage/retention/deletion behaviour verified in code;
- explicit camera consent and permission denial flow;
- errors for auth/network/credit, low frame rate, invalid framing, interruptions and save failures;
- unit tests for signal normalization, session lifecycle, event mapping and deterministic rendering;
- SwiftUI state/accessibility tests;
- physical-device tests for live signals, interruptions, thermal/memory/battery and frame pacing.

## Milestone 8 — Submission evidence (not started)

Create a short demo showing:
1. app identity and what the user makes;
2. camera consent;
3. real camera positioning and SDK validation;
4. live Signal Inspector or equivalent proof of real Presage values/events;
5. those same values/events visibly changing the artwork;
6. completed PulsePrint;
7. replay, save and local gallery.

The demo must make SmartSpectra use obvious without turning the product into a vitals dashboard.

## Milestone 9 — Public release and contest submission (not started)

Public repository must contain:
- working source code;
- exact dependency/setup/build instructions;
- architecture and signal-mapping notes;
- privacy/data-handling disclosure;
- screenshots and demo link;
- license and attribution where applicable;
- no API keys, OAuth config, signing credentials or personal data.

The DEV post must use the official Round Two template, include `#presagechallenge`, link the public repo and demo, explain live signal behaviour and include the mandatory Consent and Data Handling section.

**Do not publish the official DEV entry yet.** Only one entry is allowed and only the first is considered. Publish after the functional app, live signal proof, setup instructions, demo and code-verified privacy disclosure are ready. Target completion ahead of the December 27, 2026 11:59 PM PST deadline.

## Quality bar

Before submission, ask:
- Would this product make sense if the contest disappeared tomorrow?
- Does the output justify a second session?
- Does the UI look like a real iOS product rather than generated concept art?
- Can a judge verify SmartSpectra in under 30 seconds?
- Are privacy claims true in code and consistent with SDK documentation?
- Is every visual reaction explainable by a real signal or intentional user action?
