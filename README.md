# Loop Lab

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

Product direction and Milestone 01 (core music grammar and signal interpreter) are complete. Milestone 02 is active: the native Xcode project, SwiftUI app composition, first grayscale Home screen and UI acceptance tests have been authored on m02-native-ios-foundation. The hosted LoopLabCore job passed on commit 96e4ac5. The first iOS run exposed an arm64/x86_64 simulator module mismatch; commit 96e4ac5 pins the simulator destination and Swift build architecture to arm64. Two post-fix iOS attempts still ended as failed after about 12 minutes. CircleCI returned only a generic failure status, and the VPS has no CircleCI API token to retrieve its detailed failure report. The next diagnostic run extends the Xcode test step's no-output timeout to 30 minutes and adds explicit phase markers. No iOS build, simulator test or Home UI pass is claimed yet.

The platform-independent Swift package at LoopLabCore/ contains 17 authored unit tests (14 original signal/composition tests plus 3 workspace/session tests); the original 14-test CI run passed, and the expanded suite is awaiting the next CI run. The first GitHub Actions run failed during toolchain setup on Ubuntu 26.04; the workflow was pinned to Ubuntu 24.04. The follow-up run completed successfully: 14 tests executed, 0 failures. [View CI run](https://github.com/muhammedsaugt3306/PulsePrint/actions/runs/48440278253). This core package tests signal confidence/freshness handling, expression-command gating and deterministic composition. It is not yet an audio renderer and does not prove iOS, SmartSpectra or physical-device behaviour.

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

The circleci-project-setup branch's LoopLabCore job has a successful hosted CircleCI status. The m02-native-ios-foundation branch adds a managed macOS/Xcode 27.1.0 job for the native app and Home UI tests, plus a second Smarter Testing suite. The macOS executor has run, but the iOS job has not passed; see the CircleCI pipeline guide for the architecture fix, failed attempts and next diagnostic run. See the CircleCI pipeline guide for runner choice, commands and verification evidence.


## Native iOS app

Open LoopLab.xcodeproj and choose the shared LoopLab scheme. The native app links LoopLabCore as a local Swift package. The first Home implementation is a grayscale functional shell; other destinations are placeholders until their own page-by-page gates pass. See LoopLabApp/README.md and ADR 0001 (docs/decisions/0001-native-ios-app-foundation.md).
