# Loop Lab

**Your body becomes the instrument.**

Loop Lab is a native iPhone music-making game. Start an original groove, then shape the drums, bass and keys with live camera-derived SmartSpectra signals and your own touch. Finish, save, replay, remix or share a loop. No camera is required to play with touch.

[Product page](https://kurtstechservices.xyz/loop/) · [Judge setup](docs/JUDGE-GUIDE.md) · [Consent and data handling](CONSENT-DATA-HANDLING.md) · [Project status](skills/looplab/references/PROJECT-STATUS.md)

## Try it

- iPhone with iOS 17 or later; a physical iPhone is required for real camera sensing.
- [Public unsigned Build 311](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-unsigned.ipa) · [Release manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-manifest.txt). Signing is required; the IPA deliberately has no Presage credential.
- Build from source using Xcode and XcodeGen, or follow the private device-testing path in the [Judge guide](docs/JUDGE-GUIDE.md).
- Presage SmartSpectra Swift **3.5.0** is pinned. A valid tester-owned Presage credential or correctly registered OAuth configuration enables live sensing. Touch-only play does not require one.

```sh
git clone https://github.com/muhammedsaugt3306/PulsePrint.git
cd PulsePrint
swift test --package-path LoopLabCore
cd LoopLabApp
xcodegen generate --spec project.yml
open LoopLab.xcodeproj
```

## How it works

| Signal | Musical effect |
| --- | --- |
| Pulse | Changes authored drum groove density |
| Breathing rate | Chooses a keys phrase |
| Upper-chest breathing trace | Shapes keys tone |
| Abdominal breathing trace | Shapes bass expression |
| Stable facial-expression classifications | Optional short LIFT or SPARK commands |

The local Swift music grammar keeps notes and rhythm coherent. The native audio clock owns playback; accepted signals influence musical decisions independently of SwiftUI. Touch can control the instruments, and mute/solo takes precedence. No fabricated live inputs, raw camera recording, diagnosis or external music-generation service.

## Code map

| Path | Purpose |
| --- | --- |
| [LoopLabCore](LoopLabCore) | Authored composition and signal interpretation |
| [SmartSpectra adapter](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift) | SDK integration and transient snapshots |
| [Live Jam controller](LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift) | Signal-to-music mapping and session lifecycle |
| [Audio engine](LoopLabApp/Sources/Core/Audio/LoopAudioEngine.swift) | Synchronized local audio playback |
| [Live Jam](LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift) | Native instrument lanes and touch controls |
| [Tests](LoopLabApp/Tests) · [UI tests](LoopLabApp/UITests) | Audio, sensing, navigation, library and accessibility regressions |
| [CircleCI](.circleci/config.yml) | Core and dual-device simulator validation |

See [engineering documentation](docs/README.md) for architecture, decisions and complete milestone history.

## Release status — December 26, 2026

- Main's verified application baseline: [8de8fde](https://github.com/muhammedsaugt3306/PulsePrint/tree/8de8fde548ab8cb29cad75a430382b15d677c664). Pipeline #520 passed Core and all 534 iOS simulator executions; Build 311 was packaged from the same app/Core source and its public SHA-256 verified.
- Owner testing identified repetitive music and UI issues. The updated library and audio candidates are still undergoing validation: [library #524](https://app.circleci.com/workflow/9e661518-7645-4808-8b49-fd0040cad7b6), [audio #525](https://app.circleci.com/workflow/ad29f5e6-1656-4ec0-883c-6d8fca9c922d). Audio Core tests passed; full iOS and physical listening gates are open. Do not treat candidate code as the released Build 311.
- Cumulative release candidate: [draft PR #3](https://github.com/muhammedsaugt3306/PulsePrint/pull/3) at `f99d6c9f6d1887e9dcca701835d5b7374402999c`, [CircleCI #526](https://app.circleci.com/workflow/4eeb0486-5aa8-4c82-9fbd-10144ea44baa). It preserves the selected starting feel on restart, applies a fresh snapshot after audio preparation, excludes blocked rate histories from the starting profile, and distinguishes a connected camera from useful live inputs. Draft PR has a clean merge tree with main's documentation. Final iOS and physical tests remain open.
- Public repository and product page available. The contest demo and final DEV entry remain pending. The [submission handoff](docs/submission/RELEASE-HANDOFF.md) identifies the exact remaining steps.

## Project identity and attribution

The repository retains its original name PulsePrint; the product is **Loop Lab**. Native Swift/SwiftUI, Apple AVFAudio and Presage SmartSpectra. Music is composed algorithmically using the project's authored musical grammar. See [attribution and dependencies](docs/ATTRIBUTION.md).

The engineering memory and historical build evidence are preserved in [the project roadmap](skills/looplab/references/MILESTONES.md), [status archive](skills/looplab/references/PROJECT-STATUS.md) and Git history. Contributors should read [AGENTS.md](AGENTS.md) and [CONTRIBUTING.md](CONTRIBUTING.md).
