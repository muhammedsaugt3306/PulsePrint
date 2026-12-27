# Loop Lab

**Your body becomes the instrument.**

Loop Lab is an iPhone music-making game that turns live pulse, breathing and facial-expression signals into musical changes. Start a groove, shape the drums, bass and keys with your body or touch, then save, remix and share your creation.

[Try Loop Lab](https://kurtstechservices.xyz/loop/) · [Setup guide](docs/JUDGE-GUIDE.md) · [Consent and data handling](CONSENT-DATA-HANDLING.md)

## Play

1. Choose a sound kit and starting feel.
2. Start a Live Jam with optional camera sensing.
3. Shape the rhythm, bass and melody as you play. Mute, solo or change instrument patterns by touch.
4. Finish your jam, replay it, save it or export it as audio.

## How it responds to you

Loop Lab integrates the Presage SmartSpectra Swift SDK (3.5.0). Valid camera-derived signals influence an original, locally composed arrangement.

| Live signal | Musical response |
| --- | --- |
| Pulse rate | Changes drum pattern density |
| Breathing rate | Selects keys phrases |
| Upper-chest movement | Shapes keys tone |
| Abdominal movement | Shapes bass expression |
| Stable facial-expression classifications | Trigger optional melodic and rhythmic variations |

The music engine keeps instrument timing and harmony aligned. It checks signal quality and freshness before applying changes, so an unavailable input does not produce invented measurements. The music continues without camera input, and touch controls remain available.

## Technology

Built with Swift, SwiftUI, Apple AVFAudio and Presage SmartSpectra.

- [SmartSpectra integration](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- [Live signal-to-music mapping](LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift)
- [Local audio engine](LoopLabApp/Sources/Core/Audio/LoopAudioEngine.swift)
- [Musical composition and signal interpretation](LoopLabCore)

## Run on iPhone

Requires iOS 17 or later. Live camera sensing requires a physical iPhone and valid Presage developer credentials. Touch-only play needs no Presage credentials. For camera mode, enter your own Presage API key when prompted; it stays in the device Keychain and is used directly by SmartSpectra. No Python provisioning is required for this installation path.

[Download Loop Lab — latest verified iPhone build](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS.ipa) · [Build from source and signing instructions](docs/JUDGE-GUIDE.md)

To build on macOS with Xcode and XcodeGen:

```sh
git clone https://github.com/muhammedsaugt3306/PulsePrint.git
cd PulsePrint
swift test --package-path LoopLabCore
cd LoopLabApp
xcodegen generate --spec project.yml
open LoopLab.xcodeproj
```

The permanent download link points to the latest verified unsigned build. Check the [release manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-manifest.txt) for its build number and checksum. The downloadable build must be signed before installation and contains no Presage key. Follow the setup guide to enable sensing privately.

## Consent and data handling

Camera use is optional and explicitly authorized. Loop Lab does not record raw camera frames, persist physiological histories or use external AI music generation. Live estimates remain transient, SDK telemetry is disabled, and saved loops contain the musical result and basic metadata. Presage authentication and required service traffic may still use Presage infrastructure. Audio export and sharing are initiated by the user; saved loops can be deleted.

Read the [full consent and data handling disclosure](CONSENT-DATA-HANDLING.md). Loop Lab is a creative instrument, not a medical or emotion-assessment application.

## Demo

Physical-iPhone demo video pending. The demonstration will show accepted live SmartSpectra measurements, audible musical responses and two sessions using the same sound kit with different arrangements. Synthetic test inputs are not live-camera evidence.

Created for the [Presage SmartSpectra SDK Challenge: Round Two](https://dev.to/challenges/presage-2026-12-09), in the **Best Game or Interactive Experience** category.
