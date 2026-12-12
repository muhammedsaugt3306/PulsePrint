# Loop Lab

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

M00 and M01 are complete. M02 is complete at engineering-foundation scope. The active branch is `codex/m03-device-bootstrap-smartspectra-20261211`; M03 SmartSpectra proof and M04 local audio are active in parallel, while M06 visual refinement proceeds in bounded slices.

- **M03:** SmartSpectra 3.5.0 is pinned, linked and privacy-first configured. Production capture remains intentionally dormant until the real-device consent/lifecycle gate is completed. Build #270 is the latest verified public unsigned **Release** ARM64 sideload artifact from the M04.2 source.
- **M04.1:** deterministic three-track PCM rendering and AVAudioEngine ownership are implemented.
- **M04.2:** real one-bar percussion, bass and keys auditions passed Build #269; Build #270 packages the same tested source in Release configuration.
- **M04.3:** the full-loop bar/beat transport is driven by AVAudioPlayerNode sample time, not a UI timer. Exact-head Build #274 passed **184/184** executions including LoopLabCore.
- **M04.4:** a truthful **Play without camera** route now starts the real eight-bar Afro Groove in Live Jam, with audio-clock bar position, Pause/Resume, route/background/interruption handling and no fake sensing. Build #277 is its first full cross-device regression.
- **M06:** the working product direction is Facebook-inspired blue-and-white without cloning Facebook. The grayscale M02 shell is historical scaffolding, not the visual target.

Physical-iPhone listening remains mandatory before accepting the sound palette, loop seam, speaker/headphone balance, interruption feel or thermal performance. Real pulse/breathing/expression proof also remains an M03 physical-device gate.

The repository may still be named PulsePrint until the owner renames it. The product name is **Loop Lab**.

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
- [Milestone 02](skills/looplab/references/MILESTONE-02.md) — complete at engineering-foundation scope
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
- [M02 manual acceptance packet](skills/looplab/references/M02-MANUAL-ACCEPTANCE.md)

## Design and engineering rules

The UI must look intentionally designed and native to iOS, not like a generic AI-generated mockup. Use Apple Human Interface Guidelines, grayscale wireframes, real-device review, clear musical controls and repeated user feedback. Do not copy the Akai MPC's proprietary UI or assets.

No secrets, API keys, OAuth configuration, signing credentials or personal data belong in this repository.

## M02 screen implementation plan

The current six-screen grayscale shell and page-by-page acceptance gates are documented in [M02-UI-SHELL-PLAN.md](skills/looplab/references/M02-UI-SHELL-PLAN.md). Each page must work and pass focused tests, state/navigation checks and accessibility review before the next page is started. Final styling remains user-led and awaits the admired interface reference.

- [Home / My Loops screen specification](skills/looplab/references/SCREEN-01-HOME.md) — Screen 01 implementation and automated gate; manual screenshot, VoiceOver and physical-iPhone review remain open.

## Native iOS app foundation

The first M02 app-shell implementation is in [LoopLabApp](LoopLabApp/README.md). It uses a reviewable XcodeGen manifest and imports LoopLabCore as a local package. The generated Xcode project is not committed.

The Bitrise macOS workflow is defined in [bitrise.yml](bitrise.yml) and documented in [BITRISE-PIPELINE.md](skills/looplab/references/BITRISE-PIPELINE.md). The existing Bitrise app is connected and configured for Xcode 27.2. Pushes to the dedicated M02 branch trigger the iOS build and test workflow automatically.
