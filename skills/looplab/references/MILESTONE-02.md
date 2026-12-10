# Milestone 02 — Native iOS foundation and app architecture

Status: **Active — native app foundation and Home functional flows verified; accessibility hardening is in progress after pipeline 57 found contrast and Retry hit-region defects.**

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

## UI shell detail and page-by-page gate

Use [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md) as the detailed grayscale screen contract. It defines six core product screens (Home/My Loops, Sound Kit, Consent & Readiness, Live Jam, Your Loop/Arrange, Control Guide) plus supporting Settings & Privacy.

Build and verify one page at a time. Do not begin the next page until the current page's actual actions, navigation, state preservation, error/empty paths and focused tests pass; accessibility/layout checks and evidence are recorded. Keep the visual language grayscale until the user's admired interface reference has been inspected and the user approves the interpretation.

M02 screens must not pretend later features already work: no fake camera preview/readiness, live signal values, audio playback, playhead, saved loops or share/export success. Test-only fixtures must remain isolated from production builds.


## Implementation update — 2026-12-10

The first M02 implementation slice is now on branch m02-native-ios-foundation:

- LoopLab.xcodeproj and a shared LoopLab scheme.
- Native SwiftUI app entry point and explicit dependency composition.
- Local LoopLabCore Swift package reference.
- Typed app routes and one navigation/jam-start coordinator.
- Actor-isolated JamSessionStore, lightweight SavedLoopSummary and a local LoopLibraryRepository contract.
- Home presentation model with request-generation protection, preserved snapshots on failed refresh and explicit retry.
- First grayscale Home / My Loops view.
- Honest route placeholders for Sound Kit, Your Loop, Settings & Privacy and Control Guide; these are not accepted as completed screens.
- Debug-only UI-test repositories, excluded from Release builds.
- Eleven Home UI acceptance tests covering empty state, New Jam navigation, Settings/Guide navigation, saved-loop navigation without camera, retry and return-state continuity, three appearance-state accessibility audits, dark appearance and largest Dynamic Type.
- Three additional core workspace tests for session ownership and saved-loop duration formatting.

The Home screen's final visual identity is still deferred. The user has not yet supplied the admired interface reference. The current view is a functional grayscale structure only.

### Current verification gate

The first hosted iOS build and test execution completed in CircleCI pipeline 55 on commit 4c478eb. LoopLabCore job #77 passed. The managed macOS/Xcode 27.1.0 job #78 built the app and executed all six Home UI tests on an arm64 iPhone 17 Pro simulator (iOS 26.5); three passed and three failed. The passing tests covered first-launch empty state, New Jam navigation and Settings/Control Guide navigation. The failing tests covered retry after a library read failure, populated saved-loop navigation and preserving a loaded library snapshot when returning from a child route.

The uploaded `.xcresult` bundle confirmed that all three failures saw the empty-library accessibility tree (only Settings, New Jam and Control Guide controls); the expected retry and saved-loop controls were absent. The app selects its fixture-backed `DebugLoopLibraryRepository` only inside `#if DEBUG`, but the Xcode project Debug configuration did not explicitly set `SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG`. As a result, the UI-test app fell back to `EmptyLoopLibraryRepository` for every launch scenario. The failure was not caused by the 30-minute no-output timeout: the Xcode test action completed and recorded the six individual results.

Commit `981377a` adds the DEBUG compilation condition to the project Debug configuration only (Release remains unchanged) and marks `HomeScreenUITests` as `@MainActor`. Pipeline 56 passed both jobs: LoopLabCore #79 and iOS #80; all six functional Home tests passed. Pipeline 57 on commit `a1a2bd9` passed core job #82 but iOS job #81 failed three of ten tests. The three failing tests were the empty, error and populated accessibility audits; the other seven tests passed, including largest Dynamic Type. The uploaded result bundle recorded eleven low-contrast text findings and one Retry hit-region finding. The current patch uses dynamic grayscale text contrast, increases both Retry targets to at least 44 points, adds a dark-appearance audit and runs Smarter Testing doctor on macOS. Home is not accepted until the next hosted run has eleven passing tests and zero accessibility issues. Do not begin Sound Kit before that gate and the Simulator review pass.

The Xcode project uses the temporary simulator bundle identifier app.looplab.mobile; it must be confirmed/replaced before signing or distribution. No signing credentials are configured.

Architecture rationale: docs/decisions/0001-native-ios-app-foundation.md.
