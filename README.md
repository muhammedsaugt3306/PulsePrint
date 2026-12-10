# Loop Lab

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

Product direction and Milestone 01 (core music grammar and signal interpreter) are complete. Milestone 02 is active: the native Xcode project, SwiftUI app composition, first grayscale Home screen and six Home UI acceptance tests are on m02-native-ios-foundation. CircleCI pipeline 55 (commit 4c478eb) passed the LoopLabCore job (#77). The managed macOS/Xcode job (#78) built the app and completed all six Home UI tests on an arm64 iPhone 17 Pro simulator (iOS 26.5): three passed and three failed. The failures were all fixture-dependent library paths (retry, populated saved loop and return-state continuity). The .xcresult showed the app had only the empty-library controls; the Debug-only fixture repository was not being compiled because the Xcode project Debug configuration did not explicitly define the Swift DEBUG compilation condition. This was a test configuration defect, not a timeout. The fix adds DEBUG only to the project Debug configuration and marks the XCTest class @MainActor; the corrected hosted run passed all six functional Home tests with zero recorded build issues. Home's page gate remains open while automated accessibility audits and largest-Dynamic-Type interaction checks are added and verified.

The platform-independent Swift package at LoopLabCore/ contains 17 authored unit tests (14 original signal/composition tests plus 3 workspace/session tests). The expanded package builds and passes 17/17 tests with Swift 6.2.1 on the VPS; the hosted CircleCI LoopLabCore job (#77 in pipeline 55) also passed. The earlier GitHub Actions run passed its original 14-test suite: [View CI run](https://github.com/muhammedsaugt3306/PulsePrint/actions/runs/48440278253). This core package tests signal confidence/freshness handling, expression-command gating and deterministic composition. It is not yet an audio renderer and does not prove SmartSpectra or physical-device behaviour.

The GitHub repository may still be named PulsePrint until the owner manually renames it. The product name is Loop Lab.

## Product decisions

- Live Jam is the core experience: the music starts immediately and valid signals shape it.
- First palette: Afro Groove.
- First instrument roles: percussion, bass, keys/melody.
- Facial-expression controls are optional and experimental: LIFT and SPARK.
- Touch gestures are app controls, not SmartSpectra output.
- Constrained local composition, not random music.
- Swift + SwiftUI + AVAudioEngine.
- No external music-generation API or Loop Lab-owned backend in V1.

## Core package

Run the pure Swift core tests:

```sh
cd LoopLabCore
swift test
```

Synthetic signal fixtures are unit-test inputs only. They must never be presented as live Presage proof.

## Project memory

Read AGENTS.md before contributing.

The durable skill and references live in skills/looplab/:

- [Loop Lab project skill](skills/looplab/SKILL.md)
- [Product definition](skills/looplab/references/PRODUCT.md)
- [Approved output direction](skills/looplab/references/OUTPUT-DIRECTION.md)
- [Live Jam interaction contract](skills/looplab/references/LIVE-JAM-INTERACTION.md)
- [Music engine specification](skills/looplab/references/MUSIC-ENGINE.md)
- [UI/UX craft standard](skills/looplab/references/UI-DESIGN-STANDARD.md)
- [Screen architecture](skills/looplab/references/SCREEN-ARCHITECTURE.md)
- [Milestone 00 — Product direction](skills/looplab/references/MILESTONE-00-PRODUCT-DIRECTION.md) — complete
- [Milestone 01](skills/looplab/references/MILESTONE-01.md) — complete
- [Milestone 02](skills/looplab/references/MILESTONE-02.md) — active
- [Milestone 03](skills/looplab/references/MILESTONE-03.md)
- [Milestone 04](skills/looplab/references/MILESTONE-04.md)
- [Milestone 05](skills/looplab/references/MILESTONE-05.md)
- [Milestone 06](skills/looplab/references/MILESTONE-06.md)
- [Milestone 07](skills/looplab/references/MILESTONE-07.md)
- [Milestone 08](skills/looplab/references/MILESTONE-08.md)
- [Milestone 09](skills/looplab/references/MILESTONE-09.md)
- [Milestone 10](skills/looplab/references/MILESTONE-10.md)
- [Future backlog](skills/looplab/references/MILESTONE-11-FUTURE.md)
- [Milestone plan](skills/looplab/references/MILESTONES.md)
- [SmartSpectra iOS notes](skills/looplab/references/SMARTSPECTRA-IOS.md)
- [Contest compliance](skills/looplab/references/CHALLENGE.md)
- [TWXstars engineering reference](skills/looplab/references/TWXSTARS-ENGINEERING-REFERENCE.md)
- [TWXstars UI/UX rules](skills/looplab/references/TWXSTARS-UIUX-RULES.md)
- [UI/UX quality gate](skills/looplab/references/UI-UX-QUALITY-GATE.md)
- [Full milestone roadmap](skills/looplab/references/MILESTONES.md)
- [Project status](skills/looplab/references/PROJECT-STATUS.md)

## Design and engineering rules

The UI must look intentionally designed and native to iOS, not like a generic AI-generated mockup. Use Apple Human Interface Guidelines, grayscale wireframes, real-device review, clear musical controls and repeated user feedback. Do not copy the Akai MPC's proprietary UI or assets.

No secrets, API keys, OAuth configuration, signing credentials or personal data belong in this repository.

## M02 screen implementation plan

The current six-screen grayscale shell and page-by-page acceptance gates are documented in [M02-UI-SHELL-PLAN.md](skills/looplab/references/M02-UI-SHELL-PLAN.md). Each page must work and pass focused tests, state/navigation checks and accessibility review before the next page is started. Final styling remains user-led and awaits the admired interface reference.

- [Home / My Loops screen specification](skills/looplab/references/SCREEN-01-HOME.md) — first page to build and verify.

## CircleCI pipeline

The m02-native-ios-foundation branch uses a managed macOS/Xcode 27.1.0 executor. Pipeline 55's core job (#77) passed; the iOS job (#78) built and ran six Home UI tests, with three passing and three fixture-dependent tests failing. The cause was the missing DEBUG compilation condition in the Xcode Debug project settings. The fix is committed and awaiting hosted verification. See the CircleCI pipeline guide for the failure evidence and next acceptance gate.


## Native iOS app

Open LoopLab.xcodeproj and choose the shared LoopLab scheme. The native app links LoopLabCore as a local Swift package. The first Home implementation is a grayscale functional shell; other destinations are placeholders until their own page-by-page gates pass. See LoopLabApp/README.md and ADR 0001 (docs/decisions/0001-native-ios-app-foundation.md).
