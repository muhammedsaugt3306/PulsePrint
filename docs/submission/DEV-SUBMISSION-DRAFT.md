# Loop Lab — DEV submission draft (unpublished)

**Publication gate:** Do not publish the official entry until the physical iPhone demo URL has been added and the owner has confirmed real-signal causality and approved the final post. This is the single official entry; no synthetic demo footage or unsupported claims.

**Title:** Loop Lab: Your body becomes the instrument  
**Tags:** devchallenge, presagechallenge, ios, swift

---

*This is a submission for the [Presage SmartSpectra SDK Challenge: Round Two](https://dev.to/challenges/presage-2026-12-09).*

## What I Built

Imagine starting a groove on your iPhone and having the music respond to you—not to a button alone, but to your live pulse, breathing and optional facial-expression commands.

**Loop Lab** is a native iOS music-making game built around that idea. Choose a sound kit, start a Live Jam, and hear an authored arrangement of drums, bass and keys. The groove plays while the camera-based SmartSpectra signals become ready. Instead of converting measurements directly into random notes or turning a heartbeat into a metronome, Loop Lab uses the signals to select musical variations and shape instrument expression. Touch controls remain available, even without the camera.

Finish a jam to keep the musical result: replay it, save it in a local library, remix its feel, or export a WAV through the native iOS share sheet. The goal is a creative instrument, not a health-monitoring application.

## Demo

**[REQUIRED: insert hosted physical-iPhone demo video before publishing.]**

The demo must show explicit camera consent, valid live SmartSpectra measurements and a clear, audible real-signal-driven musical change. Show two sessions if possible; never show synthetic fixtures as genuine camera input.

## Code

- [Public source repository](https://github.com/muhammedsaugt3306/PulsePrint).
- [Validated application source commit](https://github.com/muhammedsaugt3306/PulsePrint/tree/8de8fde548ab8cb29cad75a430382b15d677c664).
- [Public product page](https://kurtstechservices.xyz/loop/).
- [Loop Lab — latest verified unsigned iPhone IPA](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS.ipa) and [release manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-manifest.txt). iOS 17+, ARM64; requires signing to install. Neither a reusable Presage key nor the private OAuth configuration is embedded.
- [Local provisioning helper](https://kurtstechservices.xyz/loop/downloads/provision_smartspectra_ipa.py) — for a private, owner-signed or judge-signed test using the tester's own credential. Never share the provisioned copy.
- [Setup and judge verification guide](https://github.com/muhammedsaugt3306/PulsePrint/blob/main/docs/JUDGE-GUIDE.md).

**Local setup (macOS):** Use a compatible Xcode installation and XcodeGen; the verified CI toolchain is Xcode 27.1. Clone the public repository and run:

```bash
cd PulsePrint
swift test --package-path LoopLabCore
cd LoopLabApp
xcodegen generate --spec project.yml
open LoopLab.xcodeproj
```

Select a signing team and physical iPhone for live sensing. The touch-only path requires no login. For a private development test, set your own valid Presage credential in the Xcode scheme as `LOOPLAB_SMARTSPECTRA_API_KEY`. The intended production authentication path uses the app-specific Presage OAuth/App Attest configuration; follow the judge setup guide and keep credentials local. Do not publish a credentialed IPA.

**Verification:** The release manifest identifies the exact promoted package, checksum and validated source. Automated tests are distinct from the required physical-device sensing demonstration. Confirm the manifest matches the demonstrated build before publishing.

## How It Responds to Human Signals

The pinned Presage SmartSpectra Swift SDK supplies timestamped measurements. [The sensing service](https://github.com/muhammedsaugt3306/PulsePrint/blob/8de8fde548ab8cb29cad75a430382b15d677c664/LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift) converts SDK results into app-owned transient snapshots, and [the Live Jam audio controller](https://github.com/muhammedsaugt3306/PulsePrint/blob/8de8fde548ab8cb29cad75a430382b15d677c664/LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift) applies musical decisions to the authored arrangement.

| Input | Musical response |
| --- | --- |
| Pulse rate | Selects a lighter, steady or fuller authored drum pattern; changes are quantized to a bar. |
| Breathing rate | Chooses a soft, open or lifted keys phrase. |
| Upper-chest breathing trace | Shapes the keys tone through a smoothed, quality-gated filter. |
| Abdominal breathing trace | Shapes bass expression; interpreted session motion also affects authored bass note velocity, duration and syncopation. |
| Stable facial-expression classification | Optional LIFT and SPARK commands introduce temporary melodic/rhythmic changes; confidence, re-arming and cooldown gate the commands. |

The [body-session profiler](https://github.com/muhammedsaugt3306/PulsePrint/blob/8de8fde548ab8cb29cad75a430382b15d677c664/LoopLabApp/Sources/Core/Audio/BodySessionMusicProfiler.swift) uses accepted inputs to derive a deterministic composition seed, so the input can influence which coherent arrangement is created without using clock randomness. The [Live Jam screen](https://github.com/muhammedsaugt3306/PulsePrint/blob/8de8fde548ab8cb29cad75a430382b15d677c664/LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift) shows the available signal paths and musical feedback rather than treating unready signals as valid measurements.

The engineering challenge was keeping the audio clock independent of camera callbacks and SwiftUI rendering, checking signal freshness and quality, and respecting the user's Mute/Solo and touch decisions. The project also keeps replay, remix and file export separate from camera sensing.

## Prize Categories

**Best Game or Interactive Experience** — live human signals are part of the instrument's play mechanics, shaping the audible result and the visible instrument lanes.

## Consent and Data Handling

- Camera sensing is explicit and optional. The app explains its purpose before permission is requested, and users may choose **Play without camera**. The camera does not start on Home and sensing is stopped on exit/background.
- Loop Lab configures SmartSpectra with `imageOutputEnabled = false` and `enableTelemetry = false`. Loop Lab does not record or persist raw camera video; its public website receives no camera frames or raw biometric histories.
- Presage authentication and SDK-required service traffic may still use Presage infrastructure. Disabling telemetry does not imply that every SDK operation is offline.
- Accepted raw measurements/classifications are retained only in bounded in-memory session buffers, cleared on session end or relevant lifecycle transitions. Saved loops retain the composition (including its deterministic, signal-derived seed where used) and musical metadata, not raw physiological histories.
- Saved loops remain local and can be deleted individually or cleared from the library. WAV export is an explicit user action; the temporary local export is cleaned up after sharing/cancellation. Any subsequent sharing destination is chosen by the user.
- No external AI music-generation service, optional LLM Insights, third-party analytics, ads or Loop Lab-owned biometric collection backend are used in V1.
- Expression classifications are optional musical commands, not evidence of actual emotion or mental state. Loop Lab makes no diagnosis, treatment or medical decision-making claims.

The detailed [consent and data-handling disclosure](https://github.com/muhammedsaugt3306/PulsePrint/blob/main/CONSENT-DATA-HANDLING.md) is available in the public repository.

Built for Round Two with AI coding assistance. The musical grammar and app behavior are authored in Swift/SwiftUI and Apple AVFAudio using the Presage SmartSpectra SDK.

