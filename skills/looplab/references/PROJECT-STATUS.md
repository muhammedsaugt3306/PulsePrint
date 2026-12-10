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
**Milestone 02 — Native iOS foundation and app architecture. Active; Xcode project, app composition, Home screen and UI tests have been authored on m02-native-ios-foundation; hosted macOS/Xcode verification is pending.**

See MILESTONE-02.md.

## Immediate next work
1. Run the new CircleCI macOS/Xcode job and fix all Xcode project/compiler failures.
2. Run all Home XCUITests and LoopLabCore tests; inspect JUnit and xcresult artifacts.
3. Fix and rerun any navigation, retry, state-continuity or accessibility failures until green.
4. Review the Home screen build with the user; keep final styling deferred until the admired reference is supplied.
5. Continue with the next page only after Home's acceptance gate passes.
6. Add camera/audio owners and the remaining app service boundaries in their appropriate M02 vertical slices.

## Backend decision
No first-party backend is needed for local-only V1. Presage's own authentication/service traffic remains external. Reassess only if accounts, cloud sync, server-side processing or remote sharing become real requirements.

## UI quality
Do not use generic AI-generated UI. Follow UI-DESIGN-STANDARD.md; use Apple HIG, real iPhone review and user-approved references. SwiftUI is the implementation tool, not the design decision-maker.

## UI shell planning update

Created [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md) as the detailed six-screen grayscale shell contract. It adds explicit user goals, layout hierarchy, action behaviour, state owners, M02-versus-later-milestone boundaries and tests for each page. Settings & Privacy is a supporting page; system permission/share sheets are not extra custom screens.

The user requires one-page-at-a-time implementation: the current page must build, work, pass focused tests and accessibility/layout review, and have evidence recorded before the next page starts. No final visual style is selected until the user supplies and approves the admired interface reference.

No native app or SwiftUI screen has been created by this update. M02 remains active and implementation is still pending. The CircleCI project connection and macOS executor remain unverified.

The first page has its own detailed specification: [SCREEN-01-HOME.md](SCREEN-01-HOME.md). It is a grayscale structural contract only; no native SwiftUI implementation has started. Home must pass its own interaction, state continuity, empty/error, navigation and accessibility tests before Sound Kit work begins.

## CircleCI starter pipeline

A starter CircleCI pipeline has been implemented on branch `circleci-project-setup` (main remains unchanged). It builds and tests the currently existing `LoopLabCore` Swift package with Swift 6.2.1, uses CircleCI Smarter Testing through a custom XCTest adapter, and uploads JUnit results. The config validates locally, Smarter Testing doctor has no action items, and all 14 XCTest cases pass locally.

The user's VPS has CircleCI CLI 1.22.0 and the published function list works. No Swift setup function or `cimg/swift` image exists, so the starter uses the official `swift:6.2.1` image. No functions, orbs, external dependencies, lockfile, linter, secrets or services are needed.

The CircleCI CLI on the VPS has no API token; the CircleCI project connection and first hosted pipeline run are not yet verified. The native iOS app/Xcode/macOS pipeline remains pending because the app target has not yet been created.


## M02 first implementation slice

The m02-native-ios-foundation branch now contains a native Xcode project, shared scheme, SwiftUI app entry/composition root, typed navigation coordinator, actor-isolated jam session store, local loop-library contract, first grayscale Home screen and six XCUITests. Other routes are explicitly labelled placeholders. Three additional core tests cover session ownership and loop metadata. No iOS build or UI test result is claimed until the macOS CircleCI job passes.

CircleCI project connectivity is verified: the circleci-project-setup branch received a successful ci/circleci: looplab-core commit status. The new M02 branch extends CI with Xcode 27.1.0 on CircleCI macOS and a Home UI Smarter Testing suite; that run is pending.

Architecture rationale: ADR 0001 (docs/decisions/0001-native-ios-app-foundation.md).
