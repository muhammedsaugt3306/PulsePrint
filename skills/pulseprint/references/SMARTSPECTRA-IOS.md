# SmartSpectra iOS integration notes

Last verified against the official SmartSpectra docs: 2026-12-09.

Always re-check the live docs before implementation because SDK APIs can change.

## Platform

- Swift SDK supports iOS 17+.
- Live camera testing requires a physical iPhone.
- SwiftUI is supported.
- SDK can own the camera or accept custom AVFoundation/CVPixelBuffer/CMSampleBuffer input.
- V1 should use SDK-owned front camera capture unless a product requirement forces custom input.

## Package

Official Swift package:
`https://github.com/Presage-Security/SmartSpectra-Swift/`

Pin an exact released SDK version for repeatable CI builds. The SmartSpectra site currently advertises stable 3.5.0; verify the Swift package release tag before pinning.

## Core API shape

Current documented pattern:

```swift
import SmartSpectra

let sdk = SmartSpectraSDK.shared
sdk.config.apiKey = "..."
sdk.config.enableTelemetry = false
sdk.config.requestedMetrics =
    SmartSpectraConfig.breathingMetrics +
    SmartSpectraConfig.cardioMetrics +
    SmartSpectraConfig.faceMetrics

try sdk.useCamera(.front)
try await sdk.start()

// Latest observable payload:
let metrics = sdk.metrics

try await sdk.stop()
```

Exact enum spelling/signatures must be confirmed against the pinned release.

## Metrics we care about

Breathing bundle:
- chest breathing waveform
- abdomen breathing waveform
- breathing rate

Cardio bundle:
- pulse rate
- relative arterial pressure trace
- HRV

Face bundle:
- face landmarks
- blinking
- talking
- expressions

Avoid requesting documented unavailable metrics:
- breathing amplitude
- apnea
- respiratory line length
- baseline
- inhale/exhale ratio

Requesting unavailable metrics can make `start()` fail with configuration failure.

## Timing / confidence realities

- Pulse rate uses about a 12-second analysis window.
- Breathing rate and breathing-waveform confidence require about 30 seconds.
- HRV requires about 60 seconds.
- Face/blink/expression data is frame-driven and can update much sooner.

Product implication:
- the experience should give immediate interaction via face/blink,
- then layer in pulse,
- then breathing,
- while never pretending an early zero-confidence reading is valid.

## Capture conditions

For breathing:
- phone/camera should be stationary
- face and upper chest need to be visible
- subject should remain still
- avoid talking
- avoid very dark clothing and tight high-contrast stripes

Pulse/HRV tolerate a relatively stable handheld camera better than breathing, but our combined experience should coach the user to place the phone on a stable surface.

Target ~30 fps; sustained low frame rate can stop measurement.

## ValidationStatus

Use the SDK's live validation state instead of inventing our own camera-quality guesses.

Current documented codes include:
- OK
- NO_FACE_FOUND
- MULTIPLE_FACES_FOUND
- FACE_NOT_CENTERED
- TOO_DARK
- TOO_BRIGHT
- CHEST_NOT_VISIBLE
- CAMERA_TUNING
- FRAME_RATE_TOO_LOW
- EXCESSIVE_MOTION
- FACE_TOO_CLOSE
- FACE_TOO_FAR
- FACE_TOO_HIGH
- FACE_TOO_LOW
- FACE_NOT_FORWARD

Surface the SDK-provided human-readable hint, but debounce repeated/flickering states.

## Authentication

Two supported iOS paths:
- API key: fastest manual setup
- OAuth: better for production because it avoids embedding an API key

For our initial CircleCI + sideload workflow:
- use API-key mode,
- inject the key from CI secret/environment configuration,
- never commit it,
- never print it into build logs.

For a public production distribution, migrate to OAuth/App Attest if appropriate.

## Telemetry and privacy

SmartSpectra telemetry defaults to enabled.

PulsePrint decision:
```swift
sdk.config.enableTelemetry = false
```

Official docs say disabling it prevents SDK session telemetry. When telemetry is enabled, aggregate session diagnostics do not include raw video or measured vital values. Device-readiness reporting has its own documented diagnostic behavior, so keep telemetry off before any readiness check/session if we want no SDK telemetry reports.

Even with telemetry off, authentication/subscription validation requires network access. Do not describe PulsePrint as fully offline unless we later verify a supported offline deployment.

## LLM Insights

Do not use for V1.

It would add off-device metric transmission and additional disclosure/UX complexity without improving the core creative output enough to justify it.

## Official references

- https://smartspectra.presagetech.com/docs/
- https://smartspectra.presagetech.com/docs/swift/
- https://smartspectra.presagetech.com/docs/data-types/
- https://smartspectra.presagetech.com/docs/measurement-quality/
- https://smartspectra.presagetech.com/docs/telemetry-and-privacy/
- https://github.com/Presage-Security/SmartSpectra
- https://smartspectra.presagetech.com/docs/agent-skill/
- https://smartspectra.presagetech.com/docs/mcp-server/
