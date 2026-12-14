# SmartSpectra iOS — integration and signal notes

Last reviewed: 2026-12-14 against the official SmartSpectra v3.5.0 Swift, OAuth, telemetry/privacy and data-type documentation. Re-verify exact signatures and the latest stable package immediately before the release-candidate freeze.

## Platform and package
- Swift SDK supports iOS 17+.
- Official Swift package: https://github.com/Presage-Security/SmartSpectra-Swift/
- Use an exact released package version and commit Package.resolved.
- Physical iPhone required for live camera proof.
- Start with SDK-owned front-camera capture unless a demonstrated requirement needs custom AVFoundation input.

## Metric bundles
Current Swift docs expose SmartSpectraConfig metric bundles:
- breathingMetrics: chest breathing, abdominal breathing, breathing rate.
- cardioMetrics: pulse rate, arterial-pressure trace, HRV.
- faceMetrics: face landmarks, blinking, talking, expressions.
- edaMetrics: EDA proxy (not needed for V1).

Request only the metrics needed for a defined product behaviour. Initial feasibility request: breathing + cardio without HRV + face expressions. Add blink/talking/landmarks only if a tested interaction requires them. Confirm exact enum/API names for the pinned release.

## Signal data types

### Physiological
- Pulse rate arrives as a measurement with confidence/stability and timestamp.
- Arterial-pressure trace is an uncalibrated, unitless trace; it is not a clinical blood-pressure value.
- Breathing contains chest and abdominal traces and breathing-rate measurements.
- Rate samples are not guaranteed in every update; an empty rate array does not automatically mean the session stopped.
- HRV is not required for V1.

### Facial
The official data-type docs define:
- ExpressionType: ANGRY, CONTEMPT, DISGUST, FEAR, HAPPY, NEUTRAL, SAD, SURPRISE, UNSPECIFIED.
- ExpressionScore: expression type and confidence in the 0–100 range.
- Expression: stable flag, timestamp and score distribution.
- Face: repeated blinking detection statuses, talking detection statuses, landmarks and expression samples.

These are classifications/detections, not proof of actual emotion or intent. Loop Lab's LIFT/SPARK commands are our app-defined mappings, not built-in SDK gestures.

## Timing and measurement quality
Existing planning estimates:
- Pulse rate takes roughly 12 seconds to stabilize.
- Breathing rate/waveform confidence can take roughly 30 seconds.
- HRV can require roughly 60 seconds.
These are estimates, not guaranteed timers. Verify on the device.

Use SDK validationStatus and real guidance. Keep phone stable, frame face and upper chest for combined capture, avoid talking and large movements. Test facial expression play with pulse/breathing because facial movement may degrade signal quality.

## Swift API/lifecycle notes
The SDK's recent migration guide documents:
- import SmartSpectra
- SmartSpectraSDK.shared
- sdk.config.requestedMetrics
- sdk.config.enableTelemetry
- try sdk.useCamera(.front) while stopped
- try await sdk.start()
- try await sdk.stop()
- observable sdk.metrics, sdk.validationStatus, sdk.processingStatus, sdk.error
- SmartSpectraSDK and config are @MainActor-isolated in recent releases.
- SDK camera/preprocessing lifecycle is process-global; only one active camera/preprocessing session is supported.
- The SwiftUI sample UI has to be host-app-owned; don't assume an SDK-provided SmartSpectraView exists in the latest SDK.

Verify every exact signature against the selected package version. Old sample code may be obsolete.

## Metric update handling
- sdk.metrics exposes the latest payload of newly available samples.
- Payloads may omit fields.
- Keep the latest valid timestamped sample according to an explicit freshness policy.
- Never replace a good value with nil just because the latest payload contains no new rate sample.
- Normalize SDK protobuf data into Loop Lab domain events.
- Reject out-of-order, stale and prior-session events.
- Keep SDK types out of the composition engine.

## Telemetry and privacy
Telemetry is enabled by default in the SDK.
- It may send session summaries and device-readiness diagnostics.
- Readiness diagnostics may include device/OS/SDK context, requested metrics, frame/camera details, performance checks, validation states and technical diagnostic messages.
- Current docs state telemetry does not include raw camera frames or measured physiological values.
- Set sdk.config.enableTelemetry = false before readiness checks/measurement if this remains the product decision.
- Disabling telemetry does not disable authentication or all required Presage service traffic.
- Do not claim fully offline or “no data ever leaves the phone” without a separate network audit.
- Consent/Data Handling copy must reflect the actual implementation.

## Authentication and backend
- API-key mode is the controlled development fallback only. A key compiled into an IPA is extractable; never commit it, log it, upload a credentialed IPA, or use it as the public/judge-facing release architecture.
- The production target is Presage OAuth. Register the exact Loop Lab Bundle ID plus the Apple Team ID, download PresageService-Info.plist, include it only in the app target, and add the App Attest capability.
- Current v3.5.0 OAuth docs allow Presage sandbox mode to additionally accept development App Attest identities from locally signed builds while still accepting production TestFlight/App Store identities. Use sandbox for private pre-release validation only when the registered Presage app is configured for it.
- IS_OAUTH_ENABLED=true selects OAuth. If OAuth is enabled and an API key is also present, OAuth takes precedence; invalid OAuth static configuration is non-retryable and must never silently fall back to an API key.
- OAuth config must contain nonblank CLIENT_ID and SUB values. BUNDLE_ID, when present, must match the running app exactly. Treat PresageService-Info.plist as configuration that belongs to the registered app, not as a reusable master API secret.
- Physical OAuth validation must confirm App Attest support, successful authentication, camera start, real signal delivery and the existing bounded recovery path before the judge-facing release is accepted.
- Loop Lab now resolves OAuth mode from the bundled `PresageService-Info.plist`. `IS_OAUTH_ENABLED=true` selects OAuth and takes precedence over any API key; invalid flag/client/subject/bundle configuration is a non-retryable configuration failure and never falls back to the API key. An absent/older mode flag or explicit false uses the private API-key development fallback.
- Place the downloaded config at `LoopLabApp/PresageService-Info.plist` on the private Mac. XcodeGen's app-target build phase copies it into the app bundle when present. The root `.gitignore` excludes this file; never commit or upload it with public CI artifacts.
- `LoopLabApp/LoopLabApp.entitlements` declares `com.apple.developer.devicecheck.appattest-environment` through `APP_ATTEST_ENVIRONMENT`, defaulting to `development` for local/sandbox builds. Use the development Presage sandbox for locally signed device builds; for a production archive explicitly set `APP_ATTEST_ENVIRONMENT=production`. TestFlight/App Store distribution uses Apple's production App Attest environment.
- CircleCI and Bitrise public device packaging intentionally reject both `LoopLabSmartSpectraAPIKey` and `PresageService-Info.plist`. Therefore Build 304 and other public CI artifacts remain key/config-free. OAuth testing must use a private locally signed build after the app registration/config is ready.
- App Attest requires a supported physical device and a registered Apple App ID. The simulator cannot create an App Attest identity; verify `DCAppAttestService.shared.isSupported` on the iPhone.
- The product owner now requires a centrally managed Presage service identity with no per-user key entry. Prefer the documented Presage OAuth path; a custom Loop Lab credential broker is blocked pending Presage confirmation of an SDK-supported server-side token exchange. Never return the master key to the app. See [SMARTSPECTRA-AUTH-ARCHITECTURE.md](SMARTSPECTRA-AUTH-ARCHITECTURE.md).
- No backend is needed for local music creation, saved loops and native sharing. Do not reverse-proxy undocumented SDK endpoints or stream raw camera frames through Loop Lab infrastructure. Presage authentication/service traffic remains external.
- Revisit a custom backend for accounts, cloud sync, remote library or secure credential brokering only when the scope is approved and the provider documents a supported integration contract.

## Official references
- https://presagetech.com/docs/smartspectra-sdk/swift
- https://presagetech.com/docs/smartspectra-sdk/swift/metrics
- https://presagetech.com/docs/smartspectra-sdk/data-types
- https://presagetech.com/docs/smartspectra-sdk/measurement-quality
- https://presagetech.com/docs/smartspectra-sdk/swift/migration-guide
- https://presagetech.com/docs/smartspectra-sdk/swift/option-1-api-key
- https://presagetech.com/docs/smartspectra-sdk/swift/option-2-oauth
- https://presagetech.com/docs/smartspectra-sdk/telemetry-and-privacy

## Pinned M03 baseline — 2026-12-11

- Swift package: `https://github.com/Presage-Security/SmartSpectra-Swift/`
- Exact stable: `3.5.0` / tag `v3.5.0`
- Tag commit: `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d`
- Binary checksum from Presage Package.swift: `6ddbccaa3b4f30ec109b3f137f601ea6f5b056fce6026e72e70d0fddb7b1a451`
- Current prerelease observed: `v3.6.0-rc.1`; do not use as baseline.

Initial request: `SmartSpectraConfig.breathingMetrics + [.pulseRate, .expressions]`. Do not request HRV, arterial-pressure trace, landmarks, blinking, talking or EDA until a defined product use requires them. SDK timestamps are absolute microseconds since Unix/Linux epoch; convert to seconds for LoopLabCore `TimeInterval`. Confidence is 0...100. The linked-SDK build keeps telemetry and image output disabled and must not start capture merely by constructing/configuring the service.
