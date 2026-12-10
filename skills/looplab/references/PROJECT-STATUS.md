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

This does not yet include AVAudioEngine playback, an iOS app target, SmartSpectra integration or physical-device proof.

## Not completed
- Verify the new native SwiftUI app and Xcode project on CircleCI macOS/Xcode and in Simulator.
- Pinned SmartSpectra dependency in app.
- Physical-device SmartSpectra proof.
- Audio renderer and original sound assets.
- Real signal-to-audio mapping.
- Expression command reliability/coexistence tests.
- Final screen-by-screen visual design.
- First successful CircleCI macOS/Xcode build and Home UI test evidence.
- Audio export, local library and remix.
- Code-verified privacy disclosure.
- Demo video and DEV submission.

## Current milestone
**Milestone 02 — Native iOS foundation and app architecture. Active; Xcode project, app composition, Home screen and UI tests are authored on m02-native-ios-foundation. LoopLabCore CI is green; hosted iOS Simulator verification remains unresolved.**

See MILESTONE-02.md.

## Immediate next work
1. Inspect the latest CircleCI iOS failure report; do not guess at a compiler or test cause.
2. Run the Xcode UI-test job with the 30-minute no-output timeout and explicit phase markers; inspect JUnit and xcresult output.
3. Fix the verified build/test failure and rerun until the hosted iOS job is green.
4. Complete Home's remaining navigation, retry, state-continuity and accessibility checks.
5. Review the Home screen build with the user; keep final styling deferred until the admired reference is supplied.
6. Continue with the next page only after Home's acceptance gate passes.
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

The CircleCI CLI on the VPS has no API token, so detailed hosted job failure reports cannot currently be fetched from the VPS. CircleCI project connectivity is verified, the LoopLabCore hosted job is green, and the managed macOS/Xcode executor has run the native iOS job. The iOS job has failed twice after approximately 12 minutes; the exact post-fix failure cause is not yet known. The native app target and Xcode job exist, but a successful hosted iOS build and Home UI test run remain outstanding.


## M02 first implementation slice

The m02-native-ios-foundation branch now contains a native Xcode project, shared scheme, SwiftUI app entry/composition root, typed navigation coordinator, actor-isolated jam session store, local loop-library contract, first grayscale Home screen and six XCUITests. Other routes are explicitly labelled placeholders. Three additional core tests cover session ownership and loop metadata. No iOS build or UI test result is claimed until the macOS CircleCI job passes.

CircleCI project connectivity is verified. On commit 96e4ac5, the LoopLabCore hosted status passed and the managed macOS/Xcode 27.1.0 job executed. The first iOS run exposed an arm64/x86_64 module mismatch; the same commit pins the simulator and app build architecture to arm64. Two post-fix iOS attempts then failed after about 12 minutes with generic status messages. The detailed failure report cannot be fetched from the VPS without a CircleCI API token. The next run adds a 30-minute no-output timeout and explicit progress markers. No iOS pass is claimed yet.

Architecture rationale: ADR 0001 (docs/decisions/0001-native-ios-app-foundation.md).
