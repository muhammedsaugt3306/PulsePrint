# Milestone 02 — Native iOS foundation and app architecture

Status: **Active — initial native app-shell implementation started on branch codex/m02-native-ios-foundation-20261210; Xcode build and Simulator verification pending.**

## Objective
Create a clean native iOS application foundation that can own camera capture, audio playback, navigation and local creative state without coupling those responsibilities to SwiftUI views.

## Scope
- Create the native Xcode/iOS app target using Swift and SwiftUI, iOS 17+.
- Integrate the existing LoopLabCore Swift package as a local package dependency.
- Establish a small, explicit app architecture: app entry and dependency composition; navigation/route state; SmartSpectra adapter and single capture-session owner; audio engine and sequencer owner; composition/session store; local library persistence; UI presentation models.
- Define protocols around hardware/services so logic can be tested without a camera or audio device.
- Establish concurrency ownership: SDK lifecycle on its required actor; audio scheduling off the SwiftUI render path; UI state updates coalesced and main-actor safe.
- Add a session-generation identifier so late SDK/audio events from an old session cannot mutate a new jam.
- Add Bitrise macOS build/test workflow, keep LoopLabCore and app unit/UI tests in the same verification path, and pin external Swift package versions when introduced.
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
- [ ] Bitrise runs LoopLabCore tests and builds/runs the native iOS unit and UI tests.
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


## Implementation log — 2026-12-10

### Scaffolded

- XcodeGen project manifest at LoopLabApp/project.yml, targeting iOS 17+.
- SwiftUI app entry point and root NavigationStack.
- AppCoordinator with lightweight route values and duplicate New Jam activation protection.
- JamSessionStore with one current session.
- LoopLibraryRepository protocol and an honest empty production implementation.
- HomeViewModel and HomeView with loading, empty, populated, error and retry states.
- Unit tests for session creation, route identity, Home state continuity, library sorting, failed-refresh preservation and stale-response rejection.
- UI tests for the Home empty state and New Jam, Settings and Control Guide navigation.
- CircleCI macOS Xcode workflow in .circleci/config.yml.

### Verification status

- [x] Source scaffold and project manifest committed to the M02 working branch.
- [x] Focused unit and UI tests authored.
- [x] Bitrise macOS Xcode workflow authored and validated with no YAML/schema errors or warnings.
- [x] Bitrise app configured for Xcode 27.2 and default branch main.
- [x] Project YAML syntax parsed locally.
- [x] Swift app source passed a compiler syntax-parse check (syntax only; not SwiftUI type-checking).
- [ ] XcodeGen project generation verified.
- [ ] Xcode build for iOS Simulator verified.
- [ ] Unit and UI tests executed on macOS.
- [ ] First Bitrise build completed and logs/test reports inspected.
- [ ] Home screenshot reviewed at narrow and standard iPhone sizes.
- [ ] Physical iPhone launch recorded.

This is an implementation start, not a completed M02 gate. The current Linux environment can run the platform-independent LoopLabCore tests but cannot compile SwiftUI or run an iOS Simulator. Do not claim those checks passed until the macOS job provides evidence.


## CI handoff — 2026-12-10

The existing Bitrise app for PulsePrint was discovered in the connected workspace and finished as an iOS project. The app default branch is main and the stable Xcode 27.2 macOS stack is selected. A repository-root bitrise.yml now runs LoopLabCore tests, generates the Xcode project with XcodeGen, runs the app unit/UI tests on Bitrise's prewarmed Simulator, and publishes test reports. Bitrise's YAML validator returned no errors or warnings. The first actual build is still pending; no iOS compile or Simulator pass is claimed.
