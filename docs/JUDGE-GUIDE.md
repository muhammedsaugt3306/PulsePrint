# Judge guide

Loop Lab can be reviewed and built from the public repository. An Apple-signed device build is needed for installation. The touch-only experience is available without a Presage account; a valid private Presage credential is required to test the camera signal path until production OAuth registration is complete.

## Option A — build from source

1. On macOS, install a compatible Xcode (the verified CircleCI environment is Xcode 27.1) and XcodeGen. Clone the repository.
2. Run `swift test --package-path LoopLabCore`, then `cd LoopLabApp && xcodegen generate --spec project.yml`.
3. Open `LoopLab.xcodeproj`, select the LoopLab scheme and a physical iPhone, and select your Apple signing team. If your team cannot sign the existing bundle identifier, use a unique development identifier and make sure the credential/configuration is compatible with it.
4. Register for your own [Presage developer credential](https://physiology.presagetech.com/). For a private development run, add `LOOPLAB_SMARTSPECTRA_API_KEY` as an environment variable to the Xcode Run scheme. Do not commit, screenshot or share the key.
5. Run. New Jam → choose the starting feel and instruments → continue. Tap **Play without camera** to hear and control the local arrangement, or explicitly enable camera sensing for live inputs. Keep your face and upper chest visible in steady lighting. Wait for valid input; no fake values will be displayed.

## Option B — use the unsigned device package

- [Build 311 IPA](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-unsigned.ipa), [manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-Build311-manifest.txt), [Python provisioning helper](https://github.com/muhammedsaugt3306/PulsePrint/blob/main/tools/provision_smartspectra_ipa.py).
- Download the raw Python script and IPA into the same local folder. On Windows, open a terminal in that folder and run:

```powershell
py -3 provision_smartspectra_ipa.py LoopLab-iOS-Build311-unsigned.ipa
```

- On macOS, use `python3` instead of `py -3`. Enter your own Presage key when prompted (input is hidden). The script creates a separate `-SmartSpectra-local.ipa`. Use your own legitimate iOS signing method to install that local copy. Never upload it, since a reusable development key is inside it. The original unsigned package remains credential-free.
- You can sign the original IPA without provisioning to test touch-only play. The app is not App Store/TestFlight distributed at this time.

## What to verify

- Start a touch-only jam, change instrument patterns, mute/solo, finish and replay a saved loop.
- In a separate live session, consent to camera use, wait for accepted live inputs, listen and watch the instrument changes. Compare two sessions. Do not deliberately manipulate pulse or hold your breath.
- Check that missing/stale sensing does not produce invented signals. Deny camera or background the app, then return and use explicit restart where offered.
- Save/replay/remix/export a loop, then test individual deletion and bulk-deletion confirmation. The audio path is local and separate from sensing.

## Production authentication boundary

The preferred public production route is app-specific Presage OAuth/App Attest, not a server returning a master API key. Register Bundle ID and exact Apple Team ID with Presage, enable sandbox for private testing, and retrieve the local `PresageService-Info.plist`. Place it at `LoopLabApp/PresageService-Info.plist` when building. The runtime validates the OAuth configuration, gives it precedence and fails closed if invalid. The plist is ignored by Git and prohibited in public IPA builds. App Attest requires physical device verification.

A centralized secret broker has not been deployed: the public website is informational only. See [authentication architecture](../skills/looplab/references/SMARTSPECTRA-AUTH-ARCHITECTURE.md) and [privacy disclosure](../CONSENT-DATA-HANDLING.md).

## Evidence

Automated evidence and exact source/package identity are in [project status](../skills/looplab/references/PROJECT-STATUS.md). Build 311 is a verified historical baseline with known owner-reported music/UI limitations; the pending audio and UI branches are not advertised as installed or approved.
