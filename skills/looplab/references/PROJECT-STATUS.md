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
- Native Swift + SwiftUI + AVAudioEngine.

## Documentation completed
- Full M00–M11 roadmap, individual M00–M10 milestone briefs and a separate deferred post-V1 backlog.
- Mandatory TWXstars-derived UI/UX rules and per-screen quality gate.
- Loop Lab project skill and product definition.
- Approved output direction.
- Live Jam input semantics and proposed signal mappings.
- Music engine specification.
- UI/UX craft standard with Apple HIG references.
- Screen architecture.
- Milestone 01 plan and acceptance criteria.
- SmartSpectra iOS integration, expression payload and telemetry notes.
- Contest compliance.
- TWXstars engineering reference.

## Code started
A platform-independent Swift package exists at LoopLabCore/:
- signal freshness/confidence model;
- pulse-to-groove mapping;
- breathing modulation abstraction;
- stable facial-expression command gate for LIFT/SPARK;
- deterministic, authored Afro Groove composition model;
- 14 original unit tests passed in GitHub Actions; 3 workspace/session tests have now been added and await the next CI run.
- GitHub Actions workflow added. The first run failed because ubuntu-latest resolved to Ubuntu 26.04, unsupported by swift-actions/setup-swift@v2. Runner was pinned to ubuntu-24.04; follow-up run 48440278253 passed: 14 tests executed, 0 failures. Evidence: https://github.com/muhammedsaugt3306/PulsePrint/actions/runs/48440278253.

The LoopLabCore package does not yet include AVAudioEngine playback, SmartSpectra integration or physical-device proof. The native iOS app target is tracked separately under M02.

## Not completed
- Verify the new native SwiftUI app and Xcode project on CircleCI macOS/Xcode and in Simulator.
- Pinned SmartSpectra dependency in app.
- Physical-device SmartSpectra proof.
- Audio renderer and original sound assets.
- Real signal-to-audio mapping.
- Expression command reliability/coexistence tests.
- Final screen-by-screen visual design.
- A fully passing Home UI acceptance suite; the latest hosted run completed six tests with three passing and three fixture-dependent failures, now diagnosed and fixed pending rerun.
- Audio export, local library and remix.
- Code-verified privacy disclosure.
- Demo video and DEV submission.

## Current milestone
**Milestone 02 — Native iOS foundation and app architecture. Active; LoopLabCore CI is green and the hosted iOS build/test runner works. Home UI suite #78 completed six tests (3 passed, 3 fixture-dependent failures); the missing DEBUG compilation condition has been fixed and awaits hosted rerun.**

See MILESTONE-02.md.

## Immediate next work
1. Run the hosted iOS job with the explicit DEBUG compilation condition and @MainActor UI tests; inspect JUnit and xcresult output.
2. Require all six Home UI tests to pass, including populated library, retry and return-state continuity.
3. Fix any remaining verified failures; do not mask or skip the fixture-dependent tests.
4. Complete Home's accessibility, Dynamic Type, safe-area and layout checks and record Simulator evidence.
5. Review the Home screen build with the user; keep final styling deferred until the admired reference is supplied.
6. Continue with Sound Kit only after Home's acceptance gate passes.
7. Add camera/audio owners and the remaining app service boundaries in their appropriate M02 vertical slices.

## Backend decision
No first-party backend is needed for local-only V1. Presage's own authentication/service traffic remains external. Reassess only if accounts, cloud sync, server-side processing or remote sharing become real requirements.

## UI quality
Do not use generic AI-generated UI. Follow UI-DESIGN-STANDARD.md; use Apple HIG, real iPhone review and user-approved references. SwiftUI is the implementation tool, not the design decision-maker.

## UI shell planning update

Created [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md) as the detailed six-screen grayscale shell contract. It adds explicit user goals, layout hierarchy, action behaviour, state owners, M02-versus-later-milestone boundaries and tests for each page. Settings & Privacy is a supporting page; system permission/share sheets are not extra custom screens.

The user requires one-page-at-a-time implementation: the current page must build, work, pass focused tests and accessibility/layout review, and have evidence recorded before the next page starts. No final visual style is selected until the user supplies and approves the admired interface reference.

The native Xcode project, SwiftUI app composition, first grayscale Home screen and six Home XCUITests are now present on m02-native-ios-foundation. CircleCI project connectivity and the managed macOS executor are verified; the LoopLabCore job is green. The iOS Simulator job remains a blocker after two failed hosted attempts. Home must pass its own interaction, state-continuity, empty/error and accessibility gates before Sound Kit work begins.

The first page has its own detailed specification: [SCREEN-01-HOME.md](SCREEN-01-HOME.md). It is a grayscale structural contract only; native SwiftUI implementation is in place, but Home's acceptance gate remains open. Home must pass its own interaction, state continuity, empty/error, navigation and accessibility tests before Sound Kit work begins.

## CircleCI starter pipeline

A starter CircleCI pipeline has been implemented on branch `circleci-project-setup` (main remains unchanged). It builds and tests the currently existing `LoopLabCore` Swift package with Swift 6.2.1, uses CircleCI Smarter Testing through a custom XCTest adapter, and uploads JUnit results. The config validates locally, Smarter Testing doctor has no action items, and all 14 XCTest cases pass locally.

The user's VPS has CircleCI CLI 1.22.0 and the published function list works. No Swift setup function or `cimg/swift` image exists, so the starter uses the official `swift:6.2.1` image. No functions, orbs, external dependencies, lockfile, linter, secrets or services are needed.

The CircleCI CLI on the VPS has no API token, so the detailed CircleCI failure-report command is unavailable there. However, the job's uploaded `.xcresult` artifact was retrieved and its SQLite test database inspected directly. Pipeline 55 core job #77 passed. iOS job #78 ran on CircleCI's managed macOS/Xcode 27.1.0 executor, built the app and executed six UI tests (3 passed, 3 failed). The result bundle showed the Debug-only fixture repository was excluded because the Xcode Debug project configuration lacked an explicit DEBUG Swift compilation condition. This has been corrected in the latest commit; hosted verification is pending.


## M02 first implementation slice

The m02-native-ios-foundation branch contains a native Xcode project, shared scheme, SwiftUI app entry/composition root, typed navigation coordinator, actor-isolated jam session store, local loop-library contract, first grayscale Home screen and six XCUITests. Other routes are explicitly labelled placeholders. Three additional core tests cover session ownership and loop metadata.

CircleCI pipeline 55 on commit 4c478eb passed the LoopLabCore job (#77). The managed macOS/Xcode 27.1.0 job (#78) built the app and ran the six Home UI tests on iPhone 17 Pro Simulator / iOS 26.5 / arm64: 3 passed and 3 failed. The result bundle established that the failure was test-fixture configuration, not app navigation: the fixture repository is guarded by `#if DEBUG`, but the project Debug configuration omitted `SWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG`. The app therefore used the production empty repository in every test scenario. The current fix enables DEBUG in project Debug only, leaves Release unchanged, and marks the XCTest class @MainActor to remove actor-isolation warnings. The next hosted run must confirm 6/6 before Home can be accepted.

Architecture rationale: ADR 0001 (docs/decisions/0001-native-ios-app-foundation.md).
