# ADR 0001 — Native iOS app foundation

Date: 2026-12-10  
Status: Proposed implementation; awaiting macOS/Xcode CI verification.

## Context

Loop Lab is approved as a native iPhone app using Swift, SwiftUI and AVFAudio. The existing `LoopLabCore` Swift package contains platform-independent signal interpretation and deterministic composition rules. M02 needs a native app target without moving hardware lifecycles or UI state into the core package.

The CircleCI project connection and the Linux LoopLabCore starter job have been verified. The project now needs a real macOS/Xcode job to validate its first app target and Home screen.

## Decision

- Create a native `LoopLab.xcodeproj` at the repository root.
- Keep SwiftUI app code in `LoopLabApp/`; keep reusable domain logic in `LoopLabCore/`.
- Link `LoopLabCore` as a local Swift package dependency.
- Use a shared `LoopLab` Xcode scheme with a dedicated `LoopLabAppUITests` target.
- Use typed navigation routes and one app-level coordinator; use a separate Home presentation model for library state.
- Keep the current jam session in the actor-isolated `JamSessionStore` in LoopLabCore.
- Keep local library access behind `LoopLibraryRepository`; production uses an honest empty implementation until M07 local persistence.
- Keep test-only sample loops and failure scenarios inside `#if DEBUG` and activate them only with explicit UI-test launch arguments.
- Keep camera and audio inactive on Home and when opening a saved-loop route.
- Use a temporary simulator-only bundle identifier `app.looplab.mobile`. Confirm and replace it before signing or distribution; no signing credentials or team identifiers are configured.
- Build/test the native app on CircleCI's managed macOS executor with Xcode 27.1.0 and `m4pro.medium`. The existing Linux Swift job remains responsible for platform-independent core tests.

## Home screen scope

Home is the first vertical slice. It contains the Loop Lab identity, Settings entry, New Jam action, Your Loops section, honest empty/loading/error states, saved-loop rows backed by the repository contract and a Control Guide entry. Other destinations are explicit placeholders until their own page-by-page implementation begins.

The final visual identity remains undecided. Home uses a grayscale structural treatment until the user supplies and approves the admired interface reference.

## Consequences

- A macOS/Xcode executor is required for app build and UI tests; the Linux VPS cannot run Xcode.
- The app can compile and exercise Home navigation without camera, Presage credentials, audio assets or a backend.
- Saved-loop metadata is not persisted yet; no sample loops ship in Release.
- XCUITest results are converted from Apple's `.xcresult` JSON into file-attributed JUnit for CircleCI Smarter Testing.
- Simulator success does not prove physical iPhone capture, audio quality or performance.

## Verification required

- [ ] CircleCI macOS job resolves the local package and builds the Xcode project.
- [ ] All Home XCUITests pass on an available iPhone simulator.
- [ ] LoopLabCore's expanded 17-test suite passes.
- [ ] Both Smarter Testing doctors pass.
- [ ] User reviews the actual Home screen build.
- [ ] Physical-device launch is recorded separately.
