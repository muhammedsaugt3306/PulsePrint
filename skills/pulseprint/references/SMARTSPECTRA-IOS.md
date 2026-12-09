# SmartSpectra iOS integration notes

Last checked against the official SmartSpectra Swift documentation on 2026-12-10. The documentation currently identifies SmartSpectra SDK v3.5.0 as the latest stable release. Re-check the actual Swift package release list and migration notes before implementation.

## Platform and package

- Swift SDK supports iOS 17+.
- Live camera measurement requires a supported physical iPhone; do not treat Simulator output as live camera proof.
- SwiftUI is supported.
- Official Swift package: `https://github.com/Presage-Security/SmartSpectra-Swift/`
- Pin an exact released package version and commit `Package.resolved`.
- V1 should start with SDK-owned front-camera capture unless a demonstrated product requirement forces custom AVFoundation input.

## Minimal signal request

Do not request every metric simply because the SDK offers it. Request only signals that have a clear role in the artwork and can be verified in the demo.

Current candidate request:
- `SmartSpectraConfig.breathingMetrics` for chest/abdomen traces and breathing rate.
- `.pulseRate` for pulse rhythm.
- `.blinking` for deliberate interaction marks, if the event semantics and reliability are confirmed on-device.

The Swift docs list:
- `breathingMetrics`: chest breathing, abdomen breathing, breathing rate.
- `cardioMetrics`: pulse rate, arterial-pressure trace, HRV.
- `faceMetrics`: face landmarks, blinking, talking, expressions.

HRV is not required for V1; its longer analysis window makes it a poor dependency for the core creative loop. Do not request documented unavailable metrics such as breathing amplitude, apnea, respiratory line length, baseline or inhale/exhale ratio.

## Current documented API shape

The SDK quickstarts use this general pattern:

```swift
import SmartSpectra

let sdk = SmartSpectraSDK.shared
sdk.config.enableTelemetry = false
sdk.config.requestedMetrics =
    SmartSpectraConfig.breathingMetrics + [
        .pulseRate,
        .blinking
    ]

try sdk.useCamera(.front)
try await sdk.start()

let metrics = sdk.metrics
let validation = sdk.validationStatus

try await sdk.stop()
```

Confirm exact type names and method signatures against the exact pinned package tag. The snippet is an integration reference, not a completed implementation.

## Metric update semantics

Important current SDK behaviour:
- `sdk.metrics` exposes the latest payload of samples that became available since the previous update.
- A payload is not guaranteed to contain every requested field.
- Rate arrays may be empty between valid updates while capture is active.
- Retain the latest valid value/sample and use its timestamp and confidence to judge freshness.
- Do not interpret one empty array as a lost signal or overwrite a good displayed value with nil.
- Clear retained samples at a real session boundary or when the requested metric set changes.
- Frame-driven face/blink and waveform metrics update more continuously when enabled and the signal is valid.

The signal adapter should convert SDK payloads into app-owned, timestamped domain events. The renderer must not depend directly on generated protobuf types.

## Timing and confidence

Existing planning estimates:
- Pulse-rate analysis takes roughly 12 seconds to stabilize.
- Breathing-rate and breathing-waveform confidence can take roughly 30 seconds.
- HRV may require roughly 60 seconds.
- Blink/face events are frame-driven and can be available earlier.

Treat these as planning estimates, not guaranteed timers. Validate actual latency and confidence on the physical iPhone. Never display a fabricated zero or imply a metric is ready before the SDK provides a valid result.

Product implication:
- provide immediate interaction only from a verified event such as blink;
- introduce pulse and breathing effects as valid samples arrive;
- do not make the entire creative experience depend on HRV.

## Capture conditions and validation

For combined pulse/breathing capture:
- keep the iPhone camera stable;
- frame the face and upper chest;
- ask the user to remain reasonably still and avoid talking during the measurement;
- avoid poor lighting and visually disruptive clothing patterns;
- monitor the SDK's real `validationStatus` and surface concise human-readable guidance;
- debounce flickering guidance without hiding meaningful changes;
- handle low frame rate, motion, face framing, lighting, and camera interruptions as explicit states.

Do not invent camera-quality heuristics when the SDK provides validation feedback.

## Authentication and backend decision

The official Swift guide provides two routes:

### API-key mode
- Fastest for a controlled development proof.
- The official quickstart explicitly places the API key in app code.
- A key compiled into an IPA can be extracted. Injecting it from CircleCI protects the repository and build logs, but does not make the distributed binary secret.
- Never commit the key, print it in logs, include it in screenshots/demo footage, or publish it in a sample config.
- Use only as a limited development route until the production authentication choice is settled.

### Presage OAuth
- Officially recommended for production because it avoids hard-coding an API key.
- Requires registering the app's exact Bundle ID and Apple Team ID in Presage, obtaining `PresageService-Info.plist`, adding App Attest capability, and verifying App Attest support on a physical device.
- The configuration plist must be available to the app target; do not commit private/configuration files without a deliberate review.
- Verify the current Apple signing/account requirements and the user's sideload workflow before locking OAuth.

### Do we need our own backend?
Not for the current V1 product scope. Presage already operates the authenticated SmartSpectra service. PulsePrint currently has no login, cloud sync, server-side gallery, remote processing or multi-device account feature. Use Presage's supported authentication route; do not invent a PulsePrint backend without a real need.

A first-party backend may become necessary only if product requirements change (for example, accounts, cloud synchronization, remote sharing, multi-device library or a secure credential broker). This is a scoped decision, not a claim that the SDK works offline.

## SDK telemetry and privacy — important correction

Telemetry is enabled by default.

When enabled, current official documentation says the SDK can send:
- aggregate measurement-session summaries (SDK build, platform/OS/device context, session shape, throughput/performance, counts of validation states, coarse failure code and timestamp);
- full device-readiness diagnostic reports, including device/OS/SDK context, requested metrics, input dimensions/frame rate/camera selection, performance checks, validation states and diagnostic messages. Free-text diagnostics may include technical context such as paths or platform error details.
- authenticated requests may be associated with a Presage account. Do not describe enabled telemetry as anonymous or categorically unlinked to identity.
- telemetry does not include raw video/image frames or measured physiological values.

PulsePrint decision:
```swift
sdk.config.enableTelemetry = false
```

Set this before any readiness check or measurement session. The current official documentation states that when disabled, the SDK starts no telemetry session and transmits nothing through telemetry, including readiness telemetry.

This does **not** disable SmartSpectra authentication or all network requests. Do not describe PulsePrint or SmartSpectra as fully offline. Do not make a broad “no data ever leaves the phone” claim without separately auditing all SDK/network behaviour.

The DEV Consent and Data Handling section must disclose the actual implemented setting and distinguish SDK telemetry from required authentication/service traffic. The app's own camera-frame, metric, artwork and metadata storage must be verified in code before making retention/deletion claims.

## LLM Insights

Do not use LLM Insights for V1. It introduces off-device AI processing and additional data disclosure without being necessary for the core creative output. If this decision changes, update consent and submission disclosures before enabling it.

## Official references

- https://presagetech.com/docs/smartspectra-sdk
- https://smartspectra.presagetech.com/docs/swift/
- https://smartspectra.presagetech.com/docs/swift/option-1-api-key/
- https://smartspectra.presagetech.com/docs/swift/option-2-oauth/
- https://smartspectra.presagetech.com/docs/swift/metrics/
- https://smartspectra.presagetech.com/docs/measurement-quality/
- https://presagetech.com/docs/smartspectra-sdk/telemetry-and-privacy
- https://github.com/Presage-Security/SmartSpectra-Swift/
