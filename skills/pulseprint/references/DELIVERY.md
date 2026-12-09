# PulsePrint delivery plan

## Goal

Ship the smallest product that feels complete, looks intentionally designed, proves real SmartSpectra integration, and produces an output people would actually want to create again.

## Milestone 0 — Output proof

Before final app UI:
- define 2–3 candidate output renderers on paper/prototype
- choose one based on keep/share/repeat/agency tests
- decide exact signal-to-visual mappings
- define what the final saved artifact contains
- define what “Replay” means

Do not polish home/consent screens until this is credible.

## Milestone 1 — iOS skeleton + CI

- SwiftUI iOS 17+ app
- bundle identifier selected
- package dependency pinned
- CircleCI macOS build
- secrets injected safely
- build artifact downloadable
- physical-device install path proven

## Milestone 2 — SmartSpectra proof

Create a temporary internal debug screen that shows:
- SDK processing state
- ValidationStatus
- blink
- pulse + confidence
- breathing + confidence
- waveform samples

Success = real values on the test iPhone.

This debug screen is not the product UI.

## Milestone 3 — Signal engine

Normalize SDK updates into app-domain events:
- blink event
- double-blink event
- pulse rhythm/input
- breathing waveform/input
- quality/ready state

Keep the renderer independent of SmartSpectra protobuf/model types where practical.

## Milestone 4 — Renderer/output

Build the chosen renderer.

Requirements:
- visibly reacts to live signals
- deterministic enough to replay a completed session
- different sessions produce meaningfully different results
- user interaction leaves identifiable marks
- can render a clean final still
- no random decorative behavior that cannot be explained

## Milestone 5 — Product UX

Implement:
- home
- consent
- positioning
- creation
- result
- local gallery
- signal inspector/about

Use real validation hints.

## Milestone 6 — Privacy and quality

- telemetry disabled before readiness/session start
- no raw video storage
- no raw metric persistence by default
- artifact save is user-initiated
- privacy copy matches actual behavior
- error states for camera permission, auth, credit/network failure, low frame rate, invalid framing

## Milestone 7 — Evidence

Create demo flow that shows:
1. app identity
2. consent
3. camera positioning
4. live signal inspector proving SmartSpectra values
5. same signals visibly changing the artwork
6. finished PulsePrint
7. replay/save/gallery

The demo must make SDK integration obvious without turning the whole product into a dashboard.

## Milestone 8 — Submission

Public repo should contain:
- polished README
- setup/build instructions
- architecture note
- signal mapping note
- privacy/data handling
- screenshots/demo link
- license
- no secrets

DEV post should follow the official template exactly and include `#presagechallenge`.

## Quality bar

Before submission, ask:
- Would this product make sense if the contest disappeared tomorrow?
- Does the output justify a second session?
- Does the UI look like a real iOS product rather than generated concept art?
- Can the judge verify SmartSpectra in under 30 seconds?
- Are privacy claims true in code?
- Is every visual reaction explainable by a real signal or intentional user action?
