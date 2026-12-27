# Judge guide

Loop Lab can be reviewed and built from the public repository. An Apple-signed device build is needed for installation. The touch-only experience is available without a Presage account; a personal Presage API key is required to test the camera signal path until production OAuth registration is complete. Enter it directly in the app; Loop Lab does not collect the key.

## Option A — build from source

1. On macOS, install a compatible Xcode (the verified CircleCI environment is Xcode 27.1) and XcodeGen. Clone the repository.
2. Run `swift test --package-path LoopLabCore`, then `cd LoopLabApp && xcodegen generate --spec project.yml`.
3. Open `LoopLab.xcodeproj`, select the LoopLab scheme and a physical iPhone, and select your Apple signing team. If your team cannot sign the existing bundle identifier, use a unique development identifier and make sure the credential/configuration is compatible with it.
4. Register for your own [Presage developer credential](https://physiology.presagetech.com/). Enter it in the app when camera sensing is requested. For private development, the Xcode Run scheme environment variable `LOOPLAB_SMARTSPECTRA_API_KEY` is also supported. Do not commit, screenshot or share the key.
5. Run. New Jam → choose the starting feel and instruments → continue. Tap **Play without camera** to hear and control the local arrangement, or explicitly enable camera sensing for live inputs. Keep your face and upper chest visible in steady lighting. Wait for valid input; no fake values will be displayed.

## Option B — use the unsigned device package

1. Download the [latest verified IPA](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS.ipa) and check its [manifest](https://kurtstechservices.xyz/loop/downloads/LoopLab-iOS-manifest.txt).
2. Sign and sideload the unsigned IPA using your own legitimate iOS signing method. An Apple account/signing identity is still required. Loop Lab is not currently distributed through the App Store or TestFlight.
3. Open Loop Lab. Touch-only play works immediately. For live camera sensing, choose **Enable camera sensing**, enter your own Presage API key when prompted, and grant camera permission. You can add, replace or remove your key under **Settings & Privacy**. The key is stored on the device and sent directly to Presage by SmartSpectra, not to Loop Lab.
4. Keep your face and upper chest in steady lighting and wait for accepted live readings. No Python script is required for in-app activation.

The [Python provisioning helper](https://github.com/muhammedsaugt3306/PulsePrint/blob/main/tools/provision_smartspectra_ipa.py) remains available as an optional private-development method. Never upload a locally provisioned IPA containing a reusable key.

## What to verify

- Start a touch-only jam, change instrument patterns, mute/solo, finish and replay a saved loop.
- In a separate live session, consent to camera use, wait for accepted live inputs, listen and watch the instrument changes. Compare two sessions. Do not deliberately manipulate pulse or hold your breath.
- Check that missing/stale sensing does not produce invented signals. Deny camera or background the app, then return and use explicit restart where offered.
- Save/replay/remix/export a loop, then test individual deletion and bulk-deletion confirmation. The audio path is local and separate from sensing.

## Production authentication boundary

The preferred public production route is app-specific Presage OAuth/App Attest, not a server returning a master API key. Register Bundle ID and exact Apple Team ID with Presage, enable sandbox for private testing, and retrieve the local `PresageService-Info.plist`. Place it at `LoopLabApp/PresageService-Info.plist` when building. The runtime validates the OAuth configuration, gives it precedence and fails closed if invalid. The plist is ignored by Git and prohibited in public IPA builds. App Attest requires physical device verification.

The public website does not serve a reusable API key. See the [privacy disclosure](../CONSENT-DATA-HANDLING.md).

## Verify the live experience

The permanent download URL serves the latest promoted unsigned package; its build number and SHA-256 are in the manifest. Simulator tests validate the software but cannot prove a live camera-to-music interaction. A genuine, consented physical-iPhone session is required for that demonstration. Only features in the demonstrated build should be evaluated as released features.
