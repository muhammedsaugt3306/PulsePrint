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

The current SmartSpectra configuration requests the signal groups needed for the Loop Lab interaction: pulse/cardio, breathing and expressions.

Loop Lab uses validated live estimates as bounded game controls. The current first causal mapping uses fresh stable pulse to influence Drums energy on a musical bar boundary and fresh stable breathing rate to influence Keys energy. Invalid, stale or unstable samples do not trigger a musical change.

Relevant source:
- [SmartSpectra adapter](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- [Signal-to-audio owner](LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift)
- [Live Jam proof UI](LoopLabApp/Sources/Features/LiveJam/LiveJamView.swift)

## Raw camera video

Loop Lab does **not** record or persist raw camera video or image frames.

The SmartSpectra session is configured with image output disabled. Presage documents that its SDK processes camera images/video on the end user's device and does not send raw images/video or derived face data to Presage.

Loop Lab does not make a broader claim that the SDK has zero network traffic: SmartSpectra authentication/service traffic may still occur as required by the SDK.

## SmartSpectra telemetry

Loop Lab explicitly sets SmartSpectra session telemetry to **disabled** before a sensing session starts.

Relevant source:
- [SmartSpectra configuration](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)

## Live signal retention

Pulse, breathing and expression estimates are transient gameplay inputs.

- They are held in app memory only while needed for the active sensing session.
- The app-owned live signal snapshot is reset when the sensing session ends.
- Loop Lab does not write these live signal values into the saved-loop record.
- Finished-loop state contains the selected kit, authored musical composition, session mode and timestamps—not the user's pulse, breathing or expression estimates.

Relevant source:
- [Live sensing snapshot owner](LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift)
- [Finished jam model](LoopLabApp/Sources/Core/Session/FinishedJamSnapshot.swift)
- [Saved loop model](LoopLabApp/Sources/Core/Library/SavedLoopRecord.swift)

## Saved loops

Saved loops are local-first records containing the musical result and basic loop metadata. Loop Lab V1 does not use a Loop Lab-owned backend for saved loops.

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

## Health and emotion claims

Loop Lab does not diagnose, treat or make medical decisions. It does not claim to detect stress, determine a user's true emotional state, or interpret camera-derived values as a health verdict.

Expression classifications, if enabled as game commands, are treated as optional interaction inputs rather than proof of an actual emotion.

## Challenge verification boundary

Automated fixtures are test inputs only. They must never be presented as live Presage evidence.

Submission/demo evidence must show a physical iPhone running a real, consented SmartSpectra session and a visible/audible causal path from a fresh live signal to the resulting musical change.
