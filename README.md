# Loop Lab

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

Product direction is approved and Milestone 01 (music engine core) is complete. Milestone 02 (native iOS foundation and app architecture) remains active on branch `codex/m02-native-ios-foundation-20261210`; PR #1 is open, draft and unmerged. M03 has not started.

The last complete cross-screen automated M02 pass remains Build #61 (84 successful test executions). The latest exact-head verification attempts on commit `d7c9d33c` are not green. Build #102 passed LoopLabCore 14/14 and native app unit tests 27/27, but the standard iPhone 13 UI suite was 21/22: its one failure was an intermittent XCUITest app-termination error during fresh launch. Build #103 passed LoopLabCore 14/14 and 21/22 standard iPhone 13 UI tests; its remaining failure is a dark-mode AX3 contrast audit on the Readiness introduction explanation. The compact iPhone 13 mini step was skipped after each standard-suite failure. Build #103's Xcode log compiled the app unit-test target but did not show its tests executing, so no app-unit pass is claimed for that run. Both builds used 0 Bitrise credits.

M02 remains unapproved. The next correction adds an explicit semantic system-background surface and stable accessibility identifier to the Readiness introduction explanation, then reruns both simulator sizes. Screenshot approval, physical VoiceOver review and a physical-iPhone smoke test remain outstanding. Camera/SmartSpectra and production audio remain intentionally disconnected until their later milestones.

The platform-independent Swift package at LoopLabCore/ has 14 authored unit tests. GitHub Actions run 48440278253 passed: 14 tests executed, 0 failures. This core package verifies signal confidence/freshness handling, expression-command gating and deterministic composition. It is not yet an audio renderer and does not prove SmartSpectra or physical-device behaviour.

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
- [Project status](skills/looplab/references/PROJECT-STATUS.md)
- [Bitrise iOS CI pipeline](skills/looplab/references/BITRISE-PIPELINE.md)

## Design and engineering rules

The UI must look intentionally designed and native to iOS, not like a generic AI-generated mockup. Use Apple Human Interface Guidelines, grayscale wireframes, real-device review, clear musical controls and repeated user feedback. Do not copy the Akai MPC's proprietary UI or assets.

No secrets, API keys, OAuth configuration, signing credentials or personal data belong in this repository.

## M02 screen implementation plan

The current six-screen grayscale shell and page-by-page acceptance gates are documented in [M02-UI-SHELL-PLAN.md](skills/looplab/references/M02-UI-SHELL-PLAN.md). Each page must work and pass focused tests, state/navigation checks and accessibility review before the next page is started. Final styling remains user-led and awaits the admired interface reference.

- [Home / My Loops screen specification](skills/looplab/references/SCREEN-01-HOME.md) — Screen 01 implementation and automated gate; manual screenshot, VoiceOver and physical-iPhone review remain open.

## Native iOS app foundation

The first M02 app-shell implementation is in [LoopLabApp](LoopLabApp/README.md). It uses a reviewable XcodeGen manifest and imports LoopLabCore as a local package. The generated Xcode project is not committed.

The Bitrise macOS workflow is defined in [bitrise.yml](bitrise.yml) and documented in [BITRISE-PIPELINE.md](skills/looplab/references/BITRISE-PIPELINE.md). The existing Bitrise app is connected and configured for Xcode 27.2. Pushes to the dedicated M02 branch trigger the iOS build and test workflow automatically.
