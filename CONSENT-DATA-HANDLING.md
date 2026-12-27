# Loop Lab — Camera Consent and Data Handling

Loop Lab is a music-making game, not a medical app. Camera-derived signals are used only to shape the musical experience the user explicitly starts.

## Consent and camera lifecycle

- Loop Lab does **not** start camera sensing on launch.
- Readiness explains what the front camera is used for before the app requests iOS camera permission.
- The user must choose **Enable camera sensing** before Loop Lab requests permission and starts SmartSpectra.
- **Play without camera** remains available.
- Camera sensing stops when the sensing Live Jam leaves the screen or the app backgrounds.
- Loop Lab does not silently restart the camera after backgrounding. The user must choose **Restart camera sensing**.
- If permission is denied/restricted, credentials are unavailable, or SmartSpectra cannot start, the app keeps the touch/audio experience available and shows an honest failure state.

Relevant source:
- [Camera permission owner](LoopLabApp/Sources/Core/Sensing/CameraPermissionService.swift)
- [Readiness UI](LoopLabApp/Sources/App/ReadinessPlaceholderView.swift)
- [App lifecycle/consent routing](LoopLabApp/Sources/App/AppCoordinator.swift)

## What the camera data is used for

The SmartSpectra configuration requests five signal groups: pulse rate, breathing rate, upper-chest breathing trace, abdominal breathing trace and facial-expression score distributions.

Loop Lab uses validated live estimates as bounded game controls:

- **Pulse rate** → authored Drums pattern density (`Light` / `Steady` / `Full`) on bar boundaries.
- **Breathing rate** → authored Keys phrase (`Soft` / `Open` / `Lifted`) on bar boundaries.
- **Upper-chest breathing trace** → smoothed, unitless Keys filter/tone modulation.
- **Abdominal breathing trace** → bounded Bass expression, velocity, duration and selected syncopation.
- **Stable facial-expression classifications** → temporary one-bar `LIFT` (from stable Happy classification) and `SPARK` (from stable Surprise classification) musical commands, returning to the live Pulse/Breath state afterward.

Invalid, stale or unstable samples do not trigger a musical change. User Mute/Solo always takes precedence over sensing modulation.

Relevant source:
- [SmartSpectra adapter](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- [Body-to-session profiler](LoopLabApp/Sources/Core/Audio/BodySessionMusicProfiler.swift)
- [Signal-to-audio owner](LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift)
- [Live Jam UI](LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift)
- [Live Jam signal strip](LoopLabApp/Sources/Features/LiveJam/LiveJamSignalStrip.swift)

## Raw camera video

Loop Lab does **not** record or persist raw camera video or image frames.

In [SmartSpectraSensingService.swift](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift), `sdk.config.imageOutputEnabled` is off before consent, enabled only for the active consented camera session to display a live framing preview, and disabled when capture stops. Preview frames are not saved by Loop Lab. Presage documents that its SDK processes camera images/video on the end user's device and does not send raw images/video or derived face data to Presage.

Loop Lab does not make a broader claim that the SDK has zero network traffic: SmartSpectra authentication/service traffic (such as Presage OAuth / App Attest or SDK-required service calls) still uses external Presage infrastructure.

## Presage authentication and local credentials

The app prompts for a personal Presage API key only when the user explicitly chooses camera sensing and no usable credential is configured. Users can also add, replace or remove the key in Settings & Privacy. The key is stored in the iOS Keychain as a non-synchronizing, device-only item while the device is unlocked. It is not saved in UserDefaults, logs, exported loops, a Loop Lab backend or the public IPA. The SDK uses the key directly for Presage authentication. The user can remove it locally or rotate it through Presage. Touch-only play never needs a key. The separate developer provisioning helper remains optional for private development only.

## SmartSpectra telemetry

Loop Lab explicitly sets `sdk.config.enableTelemetry = false` before a sensing session starts.

Relevant source:
- [SmartSpectra configuration](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)

## Live signal retention

Pulse, breathing, chest/abdomen traces and expression estimates are transient gameplay inputs:

- They are held in bounded, app-owned in-memory buffers only while needed for the active sensing session.
- Pending biometric changes, modulation state, expression gate state and live signal snapshots are cleared when the sensing session ends or the app backgrounds.
- Loop Lab does **not** write raw pulse, breathing, waveform trace or expression estimates into `FinishedJamSnapshot` or `SavedLoopRecord`.
- A sensing session may derive a deterministic non-reversible musical `seed` (`Composition.seed`) from accepted session inputs via `BodySessionMusicProfiler` so a generated arrangement can be replayed identically without storing the underlying biometric values.
- Finished-loop and saved-loop records store the selected kit, authored `Composition` (notes/timing/derived seed), session mode/title and timestamps—not raw biometric history.

Relevant source:
- [Live sensing snapshot owner](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- [Body-to-session profiler](LoopLabApp/Sources/Core/Audio/BodySessionMusicProfiler.swift)
- [Finished jam model](LoopLabApp/Sources/Core/Session/FinishedJamSnapshot.swift)
- [Saved loop model](LoopLabApp/Sources/Core/Library/SavedLoopRecord.swift)

## Saved loops and public web surface

Saved loops are local-first records containing the musical result and basic loop metadata. Loop Lab V1 does **not** use a Loop Lab-owned backend for saved loops, camera frames or biometric history, and does **not** run a custom SmartSpectra master-key broker.

The public product page at `https://kurtstechservices.xyz/loop/` (health endpoint `/loop/api/health`) serves static product info and status only (`secret_broker: false`, `camera_frames_received: false`, `biometric_history_persisted: false`).

Users can delete individual saved loops or clear the local library from the app.

## Audio export and sharing

When the user explicitly exports a saved loop, Loop Lab renders an app-owned temporary WAV file and presents the native iOS share sheet.

- The export is temporary.
- Partial files are removed on failure/cancellation.
- The app cleans up the owned temporary export after the share flow completes or is cancelled.
- Sharing is user initiated.
- Exporting does not start the camera, SmartSpectra, JamSession or a Loop Lab network service.

Relevant source:
- [WAV export service](LoopLabApp/Sources/Core/Audio/CompositionAudioExportService.swift)
- [Export/share state owner](LoopLabApp/Sources/Features/SavedLoop/SavedLoopExportViewModel.swift)

## External AI services and analytics

Loop Lab V1 does **not** use external AI music-generation APIs, LLM Insights, third-party analytics or advertising.

## Health and emotion claims

Loop Lab does not diagnose, treat or make medical decisions. It does not claim to detect stress, determine a user's true emotional state, or interpret camera-derived values as a health verdict.

Stable facial-expression classifications (`Happy` → `LIFT`, `Surprise` → `SPARK`) are treated strictly as optional gameplay command inputs, never as proof of a person's actual emotion, personality or mental state.

## Challenge verification boundary

Automated fixtures are test inputs only. They must never be presented as live Presage evidence.

Submission/demo evidence must show a physical iPhone running a real, consented SmartSpectra session and a visible/audible causal path from fresh live signals to the resulting musical changes.
