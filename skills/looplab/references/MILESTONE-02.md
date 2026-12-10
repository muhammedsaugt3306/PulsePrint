# Milestone 02 — Native iOS foundation and app architecture

Status: **Active — native app foundation and first Home slice authored; LoopLabCore CI green, iOS Simulator verification unresolved.**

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
- Six Home UI acceptance tests covering empty state, New Jam navigation, Settings/Guide navigation, saved-loop navigation without camera, retry and return-state continuity.
- Three additional core workspace tests for session ownership and saved-loop duration formatting.

The Home screen's final visual identity is still deferred. The user has not yet supplied the admired interface reference. The current view is a functional grayscale structure only.

### Current verification gate

The hosted LoopLabCore job is green on commit 96e4ac5. The first iOS run exposed a module-architecture mismatch: LoopLabCore's simulator module was built for arm64 while the app compile targeted x86_64. Commit 96e4ac5 aligns the simulator destination and Xcode build architecture to arm64; VPS checks for CircleCI config validity and shell syntax passed. Two post-fix hosted iOS attempts still failed after approximately 12 minutes. GitHub received only a generic CircleCI failure status. The detailed CircleCI failure report requires an API token, which is not configured on the VPS, so the exact cause of those later failures remains unverified.

The diagnostic follow-up sets a 30-minute no-output timeout for the Xcode UI-test step and adds explicit simulator/build/JUnit phase markers. This is a diagnostic mitigation, not proof that the previous failures were caused by the default no-output timeout. No Xcode build, simulator run or XCUITest pass is claimed until the next hosted job completes and its result is inspected. The CircleCI configuration now adds a managed macOS/Xcode 27.1.0 job and a second Smarter Testing suite for Home XCUITests. The next gate is a successful hosted Xcode build and Home UI test run. Fix any project, compiler, navigation or test failure before treating Home as accepted.

The Xcode project uses the temporary simulator bundle identifier app.looplab.mobile; it must be confirmed/replaced before signing or distribution. No signing credentials are configured.

Architecture rationale: docs/decisions/0001-native-ios-app-foundation.md.
