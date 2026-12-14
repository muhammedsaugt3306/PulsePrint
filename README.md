# Loop Lab

**Make music with your live rhythm, expressive play and simple touch controls.**

Loop Lab is a native iPhone music-making game. It turns live SmartSpectra signals into meaningful musical changes, gives users optional facial-expression commands to learn and play, and lets them shape the result with simple touch controls.

The music is composed locally from authored musical patterns and original/licensed sound assets. It is not a random track generator or a medical app.

## Current status

**Canonical memory snapshot — 2026-12-14**

- **Contest priority is now explicit:** Round Two closes **Dec 27, 2026 at 11:59 PM PST**. Finish the already-started M07.6 candidate, then prioritize M03 physical SmartSpectra proof and M05 real signal-to-music integration over additional nonessential result features. Primary category: Best Game or Interactive Experience; secondary category: Best Accessibility or Wellbeing Use only without medical framing. See M10-WINNING-SUBMISSION-PLAN.md.
- **M00, M01 and M02 are complete.** M02 is closed at engineering-foundation scope; the old grayscale shell is historical scaffolding, not the current milestone.
- **M03 is active:** SmartSpectra 3.5.0 is pinned/configured, but real consented camera lifecycle plus physical pulse/breathing/expression proof remain open.
- **M04 is active:** real local Afro Groove playback, sample-time transport, three authored Live Jam lanes, per-track Mute and single-track Solo are implemented. **M04.6 Solo passed Build #297 with 240/240 automated executions.** Physical-iPhone speaker/headphone listening, loop-seam, interruption/route and longer stability evidence remain open.
- **M06 main-flow convergence is accepted in automated CI:** exact commit 3524227099facdf67bfea94b707a6a839d34086c passed Build #302 on standard iPhone 13 and compact iPhone 13 mini. Core 14/14 + (89 app unit + 24 UI) × 2 = **240/240, 0 failures**. Builds #300/#301 were superseded only by CI infrastructure events; no product source changed for them. Physical-device visual review and actual VoiceOver remain open.
- **M07.0 through M07.5 are green in automated CI:** M07.5 exact head ba9653b passed **369/369** across Core + exact iPhone 13 + iPhone 13 mini. Lighter / Original / Fuller use an authored deterministic transform; the original stays saved; real preview uses the shared audio owner; Save Remix creates a new record only after a real change. **Next: M07.6 local WAV export and native sharing.** Arbitrary note editing remains intentionally out of scope for this slice.

Active implementation branch: codex/m03-device-bootstrap-smartspectra-20261211.

**Memory rule:** implementation may remain on the active feature branch, but main must carry the latest verified project-memory snapshot after every accepted milestone or material gate change. Historical build notes are evidence only; they must never override this current-status block.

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
- [CircleCI iOS fallback pipeline](skills/looplab/references/CIRCLECI-PIPELINE.md)
- [Bitrise iOS pipeline and historical acceptance evidence](skills/looplab/references/BITRISE-PIPELINE.md)
- [M02 manual acceptance packet](skills/looplab/references/M02-MANUAL-ACCEPTANCE.md)

## Design and engineering rules

The UI must look intentionally designed and native to iOS, not like a generic AI-generated mockup. Use Apple Human Interface Guidelines, grayscale wireframes, real-device review, clear musical controls and repeated user feedback. Do not copy the Akai MPC's proprietary UI or assets.

No secrets, API keys, OAuth configuration, signing credentials or personal data belong in this repository.

## Historical M02 shell reference

The original six-screen grayscale shell and its M02 acceptance history remain in [M02-UI-SHELL-PLAN.md](skills/looplab/references/M02-UI-SHELL-PLAN.md) for reference only. Current visual implementation follows [M06-SCREEN-BY-SCREEN-PLAN.md](skills/looplab/references/M06-SCREEN-BY-SCREEN-PLAN.md), [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](skills/looplab/references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md) and [IMPECCABLE-NATIVE-IOS-REFERENCE.md](skills/looplab/references/IMPECCABLE-NATIVE-IOS-REFERENCE.md).

- [Home / My Loops screen specification](skills/looplab/references/SCREEN-01-HOME.md) — Screen 01 implementation and automated gate; manual screenshot, VoiceOver and physical-iPhone review remain open.

## Native iOS app foundation

The first M02 app-shell implementation is in [LoopLabApp](LoopLabApp/README.md). It uses a reviewable XcodeGen manifest and imports LoopLabCore as a local package. The generated Xcode project is not committed.

The Bitrise macOS workflow remains defined in [bitrise.yml](bitrise.yml), but its workspace reached the plan resource limit. The explicitly requested CircleCI fallback is defined in [.circleci/config.yml](.circleci/config.yml) and documented in [CIRCLECI-PIPELINE.md](skills/looplab/references/CIRCLECI-PIPELINE.md). CircleCI now has a green exact-device acceptance run: head 45ad6fc passed Core 14/14 + iPhone 13 105 app/27 UI + iPhone 13 mini 105 app/27 UI = 278/278, with both result bundles uploaded.
