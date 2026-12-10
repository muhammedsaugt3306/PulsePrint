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
- 14 unit tests passing in GitHub Actions.
- GitHub Actions workflow added. The first run failed because ubuntu-latest resolved to Ubuntu 26.04, unsupported by swift-actions/setup-swift@v2. Runner was pinned to ubuntu-24.04; follow-up run 48440278253 passed: 14 tests executed, 0 failures. Evidence: https://github.com/muhammedsaugt3306/PulsePrint/actions/runs/48440278253.

The native SwiftUI app target is now scaffolded and imports LoopLabCore. The Xcode project still needs to be generated and compiled on macOS. This does not yet include AVAudioEngine playback, SmartSpectra integration or physical-device proof.

## Not completed
- Verified XcodeGen project generation, iOS Simulator build and app unit/UI test run.
- Pinned SmartSpectra dependency in app.
- Physical-device SmartSpectra proof.
- Audio renderer and original sound assets.
- Real signal-to-audio mapping.
- Expression command reliability/coexistence tests.
- Final screen-by-screen visual design.
- First Bitrise macOS build, iOS Simulator test evidence and physical-device handoff.
- Audio export, local library and remix.
- Code-verified privacy disclosure.
- Demo video and DEV submission.

## Current milestone
**Milestone 02 — Native iOS foundation and app architecture. Active; the first app-shell implementation has started on branch codex/m02-native-ios-foundation-20261210. M01 core logic is complete and its 14-test GitHub Actions run is green.**

See MILESTONE-02.md.

## Immediate next work
1. Create the native Xcode project and SwiftUI app target for iOS 17+.
2. Add LoopLabCore as a local Swift package dependency.
3. Define app/service boundaries, navigation state, camera/audio ownership and session-generation protection.
4. Run the Bitrise m02_ios_test workflow for LoopLabCore and the native iOS app; fix any compile/test failures.
5. Complete the Home / My Loops acceptance gate with populated, empty, loading and failure/retry UI coverage; review the actual Simulator build.
6. Only then implement the Sound Kit page, preserving the page-by-page gate.
7. Record the physical-iPhone handoff for the later SmartSpectra milestone.

## Backend decision
No first-party backend is needed for local-only V1. Presage's own authentication/service traffic remains external. Reassess only if accounts, cloud sync, server-side processing or remote sharing become real requirements.

## UI quality
Do not use generic AI-generated UI. Follow UI-DESIGN-STANDARD.md; use Apple HIG, real iPhone review and user-approved references. SwiftUI is the implementation tool, not the design decision-maker.

## UI shell planning update

Created [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md) as the detailed six-screen grayscale shell contract. It adds explicit user goals, layout hierarchy, action behaviour, state owners, M02-versus-later-milestone boundaries and tests for each page. Settings & Privacy is a supporting page; system permission/share sheets are not extra custom screens.

The user requires one-page-at-a-time implementation: the current page must build, work, pass focused tests and accessibility/layout review, and have evidence recorded before the next page starts. No final visual style is selected until the user supplies and approves the admired interface reference.

The first native app-shell slice is now scaffolded on branch codex/m02-native-ios-foundation-20261210. It contains the XcodeGen project manifest, SwiftUI app entry, navigation coordinator, jam-session store, Home repository/view model/view, focused unit tests and Home navigation UI tests. The Xcode project has not yet been generated or built because this working environment is Linux. CircleCI configuration is committed on the branch, but the CircleCI project connection and macOS run remain unverified. The CircleCI project connection and macOS executor remain unverified.

The first page has its own detailed specification: [SCREEN-01-HOME.md](SCREEN-01-HOME.md). It is a grayscale structural contract only; no native SwiftUI implementation has started. Home must pass its own interaction, state continuity, empty/error, navigation and accessibility tests before Sound Kit work begins.


## M02 implementation update — 2026-12-10

- Added LoopLabApp/project.yml as the native iOS project manifest (iOS 17+, Swift 6 language mode).
- Added the SwiftUI application entry point and a value-based NavigationStack coordinator.
- Added a single JamSessionStore and a local LoopLibraryRepository boundary.
- Added the first Home / My Loops screen with honest empty, loading, populated, error and retry states.
- Added unit tests for new-jam duplicate protection, saved-loop routing, Home state continuity, sorting and error recovery.
- Added UI tests for Home empty state and the New Jam, Settings and Control Guide routes.
- Added CircleCI macOS Xcode 27.1.0 configuration. The current CircleCI docs list this image and the m4pro.medium resource class; the project itself is not yet connected or verified.
- The generated Xcode project, iOS Simulator tests and real-iPhone review are still pending. No M02 acceptance gate is marked complete yet.
- Final visual styling remains deferred until the user supplies and approves an admired interface reference. The first shell is deliberately grayscale and functional.


- Additional static validation on the M02 branch: both YAML manifests parsed successfully, and the Swift app source passed swiftc syntax parsing on Linux. These checks do not type-check SwiftUI, generate an Xcode project, compile an iOS target or replace Simulator tests.
