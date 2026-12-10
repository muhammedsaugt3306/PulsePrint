# Milestone 02 — Native iOS foundation and app architecture

Status: Planned; do not start until Milestone 01's core contract is stable enough to consume.

## Objective
Create a clean native iOS application foundation that can own camera capture, audio playback, navigation and local creative state without coupling those responsibilities to SwiftUI views.

## Scope
- Create the native Xcode/iOS app target using Swift and SwiftUI, iOS 17+.
- Integrate the existing LoopLabCore Swift package as a local package dependency.
- Establish a small, explicit app architecture: app entry and dependency composition; navigation/route state; SmartSpectra adapter and single capture-session owner; audio engine and sequencer owner; composition/session store; local library persistence; UI presentation models.
- Define protocols around hardware/services so logic can be tested without a camera or audio device.
- Establish concurrency ownership: SDK lifecycle on its required actor; audio scheduling off the SwiftUI render path; UI state updates coalesced and main-actor safe.
- Add a session-generation identifier so late SDK/audio events from an old session cannot mutate a new jam.
- Add CircleCI macOS build/test workflow, pin Swift package versions and commit Package.resolved.
- Build a grayscale navigation shell, not polished final screens.

## App navigation foundation
Home / My Loops → New Jam → Sound Kit → Consent → Position & Readiness → Live Jam → Your Loop / Arrange. Supporting surfaces: Control Guide and Settings & Privacy. The camera is not activated when opening a saved loop.

## Required engineering rules
- One active SmartSpectra camera/preprocessing session.
- One clear audio engine/clock owner.
- No camera, audio, file I/O or expensive artwork work in SwiftUI View bodies.
- No high-frequency SDK frame publishing to the whole SwiftUI tree.
- Cancellation and teardown are idempotent.
- A saved-loop route must not create or restart a camera session.
- Keep the app useful as a local creative workspace if Presage authentication/network is unavailable.

## Acceptance criteria
- [ ] Xcode project opens and builds for iOS 17+.
- [ ] LoopLabCore is imported as a package dependency.
- [ ] CircleCI runs core tests and an iOS build.
- [ ] App launches to a native Home shell.
- [ ] Navigation between the planned stages works.
- [ ] Camera and audio services have one owner each.
- [ ] Unit tests cover session generation, cancellation and stale-event rejection.
- [ ] No secrets are committed.
- [ ] Simulator build is verified; physical-device launch is recorded separately.

## Out of scope
SmartSpectra live measurement proof (M03), production audio playback (M04), full visual design (M06), cloud/backend and account features.
