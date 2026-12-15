# Milestone 03 — SmartSpectra live integration and signal proof


## 2026-12-15 — Build 306 accepted automated candidate

Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI run b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475 tests, zero failures**: LoopLabCore **21/21**; iPhone 13 **187 app unit + 40 UI**; iPhone 13 mini **187 app unit + 40 UI**. Both Xcode device-class runs ended TEST SUCCEEDED.

This head includes the branded AppIcon, the corrected Camera Setup → Live Jam entry gate, the native Control Guide, and hardened async export-test waits. There are no placeholder destinations left in LoopLabApp/Sources.

Unsigned ARM64 Release **Build 306** was produced by package run 5120a413-c717-4cf5-94fd-aea0764da3be / job dc930882-076b-43c0-b8c8-9a125291d64e from the same exact app-source head. Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa. SHA-256: 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce. Independent inspection confirms com.looplab.ios, version 0.1.0 (306), iOS 17+, ARM64, compiled AppIcon assets, empty reusable SmartSpectra API-key field, no Presage OAuth plist, and no signature. The public re-download matched the CI artifact byte-for-byte.

Build 306 is the current public key-free device candidate. For the owner's private physical SmartSpectra proof only, provision a separate local copy with the hidden-key provisioner and re-sign it privately. Do not upload or share the credentialed derivative.

Automated acceptance does **not** close physical sensing, listening, haptic, VoiceOver, visual, lifecycle or thermal gates.

Status: **ACTIVE — latest automated gate GREEN; physical SmartSpectra proof remains mandatory.** Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI run b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475, zero failures**. SmartSpectra 3.5.0 remains pinned with telemetry and preview output disabled. Build 306 is the current public unsigned ARM64 package and deliberately contains neither a reusable API key nor Presage OAuth plist. Genuine physical pulse/breathing causality remains outstanding.

## 2026-12-14 — centralized authentication requirement

The product owner requires a single admin-managed Presage service identity for all Loop Lab installs; end users must never supply their own API key. The supported production candidate remains Presage OAuth because the v3.5.0 Swift SDK documents an app-specific OAuth plist and App Attest flow, but no custom token-provider or API-key exchange hook for a Loop Lab-owned endpoint.

A custom backend that returns the permanent API key is explicitly rejected: the key would remain extractable from the client response. Do not build an undocumented SDK reverse proxy or stream raw camera frames through Loop Lab. A custom broker is blocked until Presage confirms a supported short-lived token exchange that the SDK can consume.

For the pre-December-20 physical proof, the existing private API-key IPA provisioner may be used on the owner's device only, with a private key and no public upload. This is development/demo evidence, not production distribution. See [SMARTSPECTRA-AUTH-ARCHITECTURE.md](SMARTSPECTRA-AUTH-ARCHITECTURE.md).

Home must remain free of an authentication spinner or Presage network dependency. The existing explicit-consent sensing-start path owns provider authentication; touch-only music remains immediately usable.

## 2026-12-14 — first private physical run found an entry-gate defect

The owner installed a privately API-key-provisioned Build 304. The run exposed a missing app icon and a Camera Setup UX/route defect: the SmartSpectra session could report connected while the primary Live Jam action stayed hidden until SDK validation was exactly .ok, leaving Play without camera as the visible footer action and preventing the owner from reliably reaching the core sensing experience. At least one startup error was also observed. No physical sensing acceptance is claimed from this run.

The correction makes active/running camera capture sufficient to enter Live Jam; signal validation remains mandatory before any signal can affect music. Live Jam already owns truthful warm-up/validation guidance and rejects invalid/stale data. A branded AppIcon catalog is also added. Rebuild and physical retest are required.

## Objective
First prove that the verified native foundation can be packaged for a real iPhone and booted outside the simulator. Then prove that the current supported SmartSpectra Swift SDK can start a consented front-camera session and deliver valid, timestamped physiological and facial data to Loop Lab.

## M03.0 — Device Bootstrap

Before adding SmartSpectra:
- Build for `iphoneos` / ARM64 with code signing disabled in CI.
- Package `Payload/LoopLab.app` as an **unsigned IPA**.
- Verify the app bundle, executable architecture, deployment target, bundle identifier, CFBundleShortVersionString and CFBundleVersion.
- Publish the unsigned IPA as a private Bitrise artifact.
- Re-sign/sideload with Sideloadly, AltStore or an Xcode development identity outside Git.
- Launch on a physical iPhone and record app-open, Home navigation, background/resume and crash/no-crash results.
- Do not call this App Store/TestFlight signing; it is a device-bootstrap artifact.

M03.0 acceptance:
- [x] CI produces an unsigned ARM64 IPA with version metadata from the Bitrise build number.
- [x] IPA package inspection passes, including bundle version 0.1.0 and CFBundleVersion 179 matching Bitrise Build #179.
- [x] User confirms Build #179 was installed/sideloaded and the app opens on a physical iPhone.
- [ ] Basic Home navigation and available screen transitions work without a crash.
- [ ] Background/resume smoke passes.

The earlier device-bootstrap gate is now complete enough to permit the consented SmartSpectra production path. Physical signal proof remains mandatory before M03 acceptance.

## Current production-wiring candidate — exact head 875989d (2026-12-14)

Automated acceptance is green on exact app-source head 875989d061dcec9eeb67513ac7e81df7c9ef2c11 / CircleCI run 3806f3b6-3306-433d-b3fa-49f50ad14e75: Core 21/21 + iPhone 13 184 app unit/39 UI + iPhone 13 mini 184 app unit/39 UI = **467/467, zero failures**.

Implemented and regression-verified:
- explicit iOS camera authorization service; no camera prompt or sensing starts automatically;
- production Readiness action starts SmartSpectra only after user intent and authorized camera access;
- OAuth runtime configuration loads a private local PresageService-Info.plist, gives OAuth precedence, validates required fields and fails closed on invalid static configuration;
- AppCoordinator checks sensing authentication/configuration before requesting camera permission;
- app target declares the App Attest environment entitlement; sandbox defaults to development;
- XcodeGen bundles the OAuth plist only when present in the private workspace; .gitignore excludes it;
- public CircleCI/Bitrise device packages force the reusable API key empty and reject a non-empty key or Presage OAuth plist;
- app-owned observable signal snapshot sourced from real SDK metrics/validation state;
- telemetry and image output remain disabled before every session start;
- touch-only fallback remains available when permission, credential, network or SDK startup fails;
- camera sensing stops when Live Jam backgrounds/exits and never auto-restarts;
- explicit production-only Restart camera sensing reuses the same permission/authentication path.

Latest public package:
- Build 304; unsigned Release ARM64; bundle com.looplab.ios; version 0.1.0 (304); minimum iOS 17.0.
- Device-package run a994722d-edcf-42a2-a7d3-82015d25f3b4; job 9f20f57d-46e0-4478-ba69-75d40a24fcb6.
- SHA-256 739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e.
- Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa.
- Manifest records smartspectra_credential=not-embedded and presage_oauth_configuration=not-embedded; this is a touch-only/audio package, not live-sensing proof.

Still required before M03 acceptance:
- Presage OAuth registration for Bundle ID com.looplab.ios and the actual Apple Team ID;
- download and private placement of PresageService-Info.plist (never commit it);
- local signed build with the App Attest capability and sandbox/development environment;
- physical iPhone App Attest support and successful OAuth authentication;
- real pulse, breathing and expression samples with stable/freshness/validation evidence;
- background/explicit-restart and repeated-session proof;
- sanitized physical-device logs and demo footage.

## Scope
- Pin a released SmartSpectra Swift package version and commit Package.resolved.
- Verify every API signature against the documentation for that exact version.
- Configure camera permission copy and iOS usage description before showing the system prompt.
- Configure only the metric bundles needed for V1: breathing, cardio/pulse and facial expressions. Do not request HRV, EDA, blink, talking or landmarks without a tested product reason.
- Implement an SDK adapter that converts SDK/protobuf values into LoopLabCore app-owned domain events.
- Preserve timestamp, stable state and confidence; validate freshness and reject out-of-order/old-session events.
- Read and surface the SDK's actual validationStatus, processingStatus and errors.
- Prove pulse, breathing and facial expression samples separately on the physical iPhone.
- Test signal warm-up and the SDK's variable measurement cadence; an empty new-rate array is not automatically a stopped session.
- Test camera denial, no face, multiple faces, poor light, framing, network/authentication errors and SDK startup failure.
- Keep telemetry disabled before readiness/measurement if that remains the approved privacy decision; accurately disclose Presage authentication/service traffic that still occurs.
- Do not record or persist raw camera frames.

## CircleCI physical package candidate — build 138 (2026-12-14)

Manual device-package run: `5d2441c0-66c9-4071-9f42-29f709789bd2`; package job `8ce275c5-d299-4f82-bd89-92576e08f7e0`.

Verified independently after artifact download:
- configuration: **Release**;
- bundle ID: `com.looplab.ios`;
- minimum iOS: 17.0;
- marketing version: 0.1.0;
- build version: 138;
- executable: Mach-O 64-bit **arm64**;
- signing: intentionally unsigned; no `embedded.mobileprovision` and no `_CodeSignature`;
- IPA archive integrity passed;
- manifest SHA-256 and downloaded IPA SHA-256 both equal `73ffcd1e1a99a6aa872d3e37efe57a66aa7736b0ba9c72bfd65742a69e9b5f48`;
- credential state: **`smartspectra_credential=not-embedded`**.

This closes the historical fresh packaging mechanics, not the live sensing gate. The old Bitrise guarded-key injection path is no longer approved for CI artifacts; M08 hardening now requires both CircleCI and repository Bitrise packaging to reject reusable SmartSpectra keys. Private API-key device testing uses the local provisioner only, while the judge-facing release target is OAuth + App Attest after physical validation.

A cross-platform local fallback now exists at `tools/provision_smartspectra_ipa.py`. It reads the credential from a hidden prompt or local environment, rewrites only the unsigned IPA's app plist while preserving ZIP metadata, and produces a separate private IPA for re-signing. A dummy-key dry run against build 138 passed archive integrity and executable-metadata preservation. The credentialed result must never be uploaded publicly.

Physical-device execution packet: [M03-PHYSICAL-SMARTSPECTRA-PROOF.md](M03-PHYSICAL-SMARTSPECTRA-PROOF.md).

Reliability contract: [SMARTSPECTRA-RELIABILITY-CONTRACT.md](SMARTSPECTRA-RELIABILITY-CONTRACT.md). The post-physical-feedback automated reliability implementation is now accepted at exact head `f39253d6d11af8ded574ef77493bf2805e2e7c6a` / CircleCI run `102ac64a-c817-4e75-a129-ba3d61afc921`: Core 20/20 + iPhone 13 170 unit/39 UI + iPhone 13 mini 170 unit/39 UI = **438/438, 0 failures**. This covers bounded 3-attempt SmartSpectra startup (7 s per attempt), 450 ms / 1.2 s backoff, fatal-vs-transient retry classification, ~2 s bounded teardown, distinct biometric warm-up messaging, cancellation of pending sensing ownership on background/route exit, responsive touch/audio fallback, simplified staged camera setup, and AX3 light/dark reachability on both device classes. Physical reconnect/warm-up/signal evidence remains mandatory; M03 itself is not yet accepted.


## CircleCI physical package candidate — Build 167 (2026-12-14)

Exact green source: `f39253d6d11af8ded574ef77493bf2805e2e7c6a`.

Manual package run: `25b0244b-1055-4844-a3bf-b9d1581fbabd`; package job `a397b476-7d1e-46c0-8ccb-5b2609fe3da1`.

Independent verification after artifact download:
- configuration: **Release**;
- bundle ID: `com.looplab.ios`;
- minimum iOS: 17.0;
- marketing version: 0.1.0;
- build version: **167**;
- executable: Mach-O 64-bit **arm64**;
- signing: intentionally unsigned; no `embedded.mobileprovision` and no `_CodeSignature`;
- IPA archive integrity passed;
- manifest SHA-256 and downloaded IPA SHA-256 both equal `f434b289b0c108d04fb24affece1cf3a56e6bd7324eb206d5cf995c6ca4bad05`;
- credential state: **`smartspectra_credential=not-embedded`**;
- public uncredentialed IPA: `https://livepersona.app/downloads/LoopLab-iOS-Build167-unsigned.ipa`; the public file was downloaded back and matched the same SHA-256 byte-for-byte.

Build 304 supersedes Build 167 for touch-only physical review. For live sensing, use the private OAuth/App Attest build from exact source head 875989d after Presage registration; the API-key provisioner is development fallback only and must never be used as judge-facing proof.

## Required evidence
- Exact SDK version and Package.resolved.
- Physical iPhone model and iOS version.
- Sanitized logs with timestamps, confidence/stable flags and SDK validation state.
- A short on-device recording of the app showing real SDK state; no fabricated/synthetic signal may be described as live proof.
- A clear record of which metrics were requested and which were actually delivered.

## Acceptance criteria
- [ ] Real SmartSpectra session starts and stops cleanly on the iPhone.
- [ ] At least one valid real pulse sample is observed.
- [ ] Valid breathing data is observed and its signal quality is understood.
- [ ] Real facial expression scores and stable flag are observed.
- [ ] Old-session, stale and out-of-order events are rejected.
- [ ] Camera permission and SDK error states have clear recovery paths.
- [ ] No raw camera recording is stored by Loop Lab.
- [ ] Telemetry/authentication/service behaviour is accurately documented.
- [ ] Repeated start/stop does not leak or duplicate camera sessions.

## Out of scope
Music playback and musical effects are M04/M05. Do not infer a medical value or actual emotion from any SDK output.

## M03.0 implementation slice A — CI device package

The first implementation slice is intentionally independent of SmartSpectra:
- add Bitrise workflow `m03_device_bootstrap`;
- run LoopLabCore tests;
- generate the Xcode project;
- build Debug for generic `iphoneos` with signing disabled;
- assert bundle ID `com.looplab.ios`, executable name and ARM64 architecture;
- assert the app remains unsigned;
- package `Payload/LoopLab.app` into `LoopLab-M03-DeviceBootstrap-unsigned.ipa`;
- validate the zip and publish a SHA-256/package manifest.

This proves device compilation and packaging only. Installation/launch remains a physical-iPhone gate.

## Build #140 — ARM64/package proof passed; artifact deploy format failed

Build #140 on commit `9ce6683b` proved:
- LoopLabCore tests passed.
- Xcode project generation passed.
- Generic `iphoneos` build with signing disabled passed.
- Unsigned app bundle inspection and IPA packaging passed.
- The deploy step failed only because Bitrise treats a root-level `.ipa` as an installable and requires `Payload/*.app/embedded.mobileprovision`.

Correction: keep the unsigned IPA outside `BITRISE_DEPLOY_DIR`, wrap it with its manifest in a generic ZIP artifact, and deploy that ZIP. The inner file remains a real `.ipa` for Sideloadly/AltStore to re-sign.

## Build #142 — M03.0 CI device-bootstrap GREEN (2026-12-11)

Exact commit: `d6c725876d8d0e915fbaebf4f827dddbfd5070c6`.

Verified:
- LoopLabCore test step passed.
- Xcode project generation passed.
- Unsigned generic `iphoneos` build passed.
- App bundle inspection passed.
- Bundle identifier: `com.looplab.ios`.
- Minimum iOS: `17.0`.
- Executable architecture: `arm64`.
- App is intentionally unsigned.
- Inner IPA archive validation passed.
- Generic delivery ZIP validation passed.
- IPA SHA-256: `b883374771c2c8604d60cbe377d1eba6937001eaa6c7312b9924ff093570d60c`.
- Private Bitrise artifact: `LoopLab-M03-DeviceBootstrap-unsigned-IPA.zip`.
- Manifest artifact: `LoopLab-M03-DeviceBootstrap-manifest.txt`.
- Bitrise status SUCCESS; cost 0 credits.

M03.0 CI/package acceptance is complete. Remaining M03.0 evidence must come from a physical iPhone after re-signing/sideloading the inner IPA: install, cold launch, basic navigation, background/resume and crash/no-crash result.

## Build #142 — VPS delivery verified

The verified unsigned IPA was transferred from Bitrise to the LivePersona production VPS through Termalin.

- Server path: `/srv/livepersona-downloads/LoopLab-iOS-Build142-unsigned.ipa`
- Public URL: `https://livepersona.app/downloads/LoopLab-iOS-Build142-unsigned.ipa`
- Public response: HTTP 200, attachment filename set correctly.
- Public-download SHA-256: `b883374771c2c8604d60cbe377d1eba6937001eaa6c7312b9924ff093570d60c`
- CI IPA SHA-256: same value.
- nginx now has a generic immutable route for future `LoopLab-iOS-Build[0-9]+-unsigned.ipa` files.

Future device-bootstrap builds must use the same VPS delivery flow after verification.

## M03.1 — linked SDK boundary (implementation started)

Pinned dependency:
- SmartSpectra unified latest stable: **v3.5.0** (2026-11-10).
- v3.6.0-rc.1 is a prerelease and is not used.
- Swift package: `https://github.com/Presage-Security/SmartSpectra-Swift/`, exact 3.5.0.
- Tag commit: `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d`.
- Binary checksum declared by Presage: `6ddbccaa3b4f30ec109b3f137f601ea6f5b056fce6026e72e70d0fddb7b1a451`.

First slice links the SDK, adds the camera usage description, adds one app-owned SmartSpectra lifecycle/translation service, keeps telemetry and preview output disabled, requests only breathing + pulse + expressions, and keeps `start(apiKey:)` disconnected from production UI until physical device-bootstrap smoke is confirmed. Credentials remain out of Git. CI captures the generated SwiftPM lockfile for commit after successful resolution.

## Build #146 — M03.1 full cross-device regression GREEN (2026-12-11)

Exact app/test commit: `6ed7772ddce598b2ae999a9a1ea0be0966bb5bb6`.

- SmartSpectra resolved from the official Swift package at exact version **3.5.0**, revision `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d`.
- LoopLabCore: **14/14**.
- Standard iPhone 13: app unit **30/30**, UI **22/22**.
- Compact iPhone 13 mini: app unit **30/30**, UI **22/22**.
- Total: **118/118 successful test executions, 0 failures**.
- The three new `SmartSpectraSensingServiceTests` passed on both simulator sizes.
- Both Xcode test steps, dual-device screenshot export and artifact deployment passed.
- SwiftPM lock artifact was generated from Xcode and matches the exact 3.5.0 revision above.
- Bitrise workflow SUCCESS; cost 0 credits.
- Production truth is unchanged: the SDK is linked/configured, but the app does not call `start(apiKey:)`, does not request camera permission on launch/readiness, embeds no API key, and does not claim live sensing.

The generated `Package.resolved` is now committed so later builds reproduce the same SmartSpectra binary dependency.

## Build #147 — locked ARM64 device IPA + VPS delivery GREEN (2026-12-11)

Exact commit: `3b51778a2de9f5881913d2007940f952d8c8529b`.

This commit changes only the Xcode-generated SwiftPM lockfile and documentation from Build #146's fully tested app/test source.

Verified:
- committed `LoopLabApp/Package.resolved` resolves SmartSpectra 3.5.0 revision `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d`;
- LoopLabCore step passed;
- generic `iphoneos` build passed;
- bundle ID `com.looplab.ios`;
- minimum iOS 17.0;
- architecture arm64;
- unsigned IPA and delivery ZIP validation passed;
- Bitrise Build #147 SUCCESS; 0 credits;
- IPA SHA-256: `77b9980c61557de5011437cae67a2dcf1ffd816736ff929bf2cf807c098d520d`.

VPS delivery:
- server path: `/srv/livepersona-downloads/LoopLab-iOS-Build147-unsigned.ipa`;
- public URL: `https://livepersona.app/downloads/LoopLab-iOS-Build147-unsigned.ipa`;
- public response HTTP 200;
- CI, server and public-download SHA-256 are identical.

This is the current M03.1 sideload artifact. It still intentionally contains no API key and does not auto-start camera or SmartSpectra capture.


## Build #161 — unsigned package compiled; release metadata audit blocked publication (2026-12-11)

- Exact commit: 2ebe78a42633658d9e133c16d25fb36a783be73f.
- LoopLabCore, XcodeGen, unsigned ARM64 iphoneos compilation, IPA packaging and archive validation all passed.
- Bundle ID com.looplab.ios, minimum iOS 17.0, ARM64, intentionally unsigned.
- Independent inspection of Payload/LoopLab.app/Info.plist found that CFBundleShortVersionString and CFBundleVersion were absent.
- The artifact was downloaded to a private VPS staging directory for inspection only. It was not published to the public downloads directory and must not be used as the release/sideload handoff.
- Correction: set marketing version 0.1.0, stamp CURRENT_PROJECT_VERSION from the Bitrise build number, and make the packaging script assert both values and include them in the manifest.

## Build #162 — compact simulator launch instability (2026-12-11)

- Exact app/test commit: 2ebe78a42633658d9e133c16d25fb36a783be73f.
- Standard iPhone 13: LoopLabCore 14/14, app unit 37/37 and UI 22/22 passed.
- Compact iPhone 13 mini: app unit 37/37 passed; two early UI tests failed to launch because XCUITest could not obtain a process/background assertion. Remaining UI tests completed.
- The exported diagnostics contained no Loop Lab crash report; the test-manager/simulator session showed launch/authorization instability.
- This run was not accepted as a green cross-device gate. No app source was changed in response.

## Build #163 — exact-head cross-device regression GREEN (2026-12-11)

- Exact commit: 2ebe78a42633658d9e133c16d25fb36a783be73f (same app/test source as Build #162).
- LoopLabCore: 14/14.
- Standard iPhone 13: app unit 37/37; UI 22/22.
- Compact iPhone 13 mini: app unit 37/37; UI 22/22.
- Total: **132/132 test executions, 0 failures**.
- Both strict accessibility suites passed, including Home, Sound Kit, Readiness and Your Loop in light/dark appearances.
- Build #163 reproduced none of Build #162's two compact simulator launch failures. No application/test code change was needed to obtain the green result.
- Bitrise workflow m02_ios_test: SUCCESS, 0 credits.
- This is simulator regression evidence only. It does not prove camera capture, real SmartSpectra signals, audio playback or physical-iPhone behaviour.
- Next: rebuild the unsigned ARM64 IPA with the version metadata assertions, then re-sign/sideload and complete the physical-device smoke gate.


## Build #173 — build passed but stale Bitrise configuration skipped the new version gate (2026-12-11)

- Build #173 completed the unsigned ARM64 compilation and IPA packaging steps successfully.
- Independent inspection showed CFBundleShortVersionString=0.1.0 but CFBundleVersion=1, not the Bitrise build number 173.
- The IPA manifest also lacked the marketing/build version fields and the build log did not show the new version assertions.
- Root cause: the GitHub repository's bitrise.yml had the new override/assertions, but the Bitrise app was using a separately stored, older YAML configuration. The successful build therefore did not run the new checks.
- The Build #173 IPA was inspected in private staging only and was not published.
- Corrective action: validate the repository YAML (no errors or warnings) and synchronize it into the Bitrise app's stored configuration. The stored configuration was re-read and confirmed to contain the build-number override, Info.plist assertions and manifest fields.
- Build #179 is the first retry against the corrected stored configuration. Its result remains pending; do not publish until CFBundleVersion equals the actual Bitrise build number and the manifest agrees.


## Build #179 — version-stamped unsigned ARM64 IPA verified and public (2026-12-11)

- Exact source commit: ba5a07fea6e03225b36e19ac755fc07fe4ba33ef.
- Bitrise workflow m03_device_bootstrap: SUCCESS.
- The Bitrise app's separately stored YAML was synchronized with the validated repository bitrise.yml before this run. The build's captured workflow contains the version override, Info.plist assertions and manifest fields.
- Marketing version: 0.1.0.
- CFBundleVersion: 179, matching the Bitrise build number.
- Bundle ID: com.looplab.ios.
- Minimum iOS: 17.0.
- Architecture: arm64.
- Signing: unsigned; no embedded.mobileprovision and no _CodeSignature directory.
- Independent VPS inspection confirmed the manifest, Info.plist, archive integrity and Mach-O ARM64 executable.
- IPA SHA-256: 59117e9bbf8332350c0a0e05a774890509575433f8e1c997d1df688f0cb4c832.
- Public URL: https://livepersona.app/downloads/LoopLab-iOS-Build179-unsigned.ipa.
- Public response: HTTP 200. Downloaded public file SHA-256 exactly matches CI and VPS.
- This is an unsigned Debug device-bootstrap build, not a signed production release. It contains the linked SmartSpectra SDK but capture remains dormant and no live-signal proof is claimed.
- Remaining M03.0 acceptance: re-sign/sideload on a physical iPhone, cold launch, basic navigation, background/resume and crash/no-crash evidence.


## Physical-device report — Build #179 opened (2026-12-11)

- The product owner reports that the Build #179 app opened successfully on a physical iPhone.
- This is user-confirmed app-open evidence; it is not an independently observed device session.
- This confirms the first real-device bootstrap objective is materially progressed.
- Still outstanding: basic navigation through available production routes, background/resume, repeated launch stability, device model/iOS version record and all live SmartSpectra signal proof.
- The M03 production camera/SmartSpectra capture path remains deliberately dormant until the remaining bootstrap and consent/lifecycle gates are satisfied.


## Release-build guard — 2026-12-12

- The first M03 device-bootstrap workflow (Build #260) compiled and packaged the current M04.2 source, but its Xcode log explicitly shows Debug-iphoneos and -O0. It is a debug artifact and is not suitable as the release sideload candidate.
- The m03_device_bootstrap workflow is being corrected to use Xcode Release configuration and Release-iphoneos output. The manifest must record configuration=Release.
- Do not upload or distribute Build #260 as a release. Only a verified Release build from the corrected workflow can be promoted to the public downloads area.


## Build #270 — current Release bootstrap candidate (2026-12-12)

- Source commit: `4d5954501596e6b3e9c0810ad93827d7bfb7315d`, already green in full Build #269 simulator regression.
- Xcode configuration: **Release**.
- Bundle: `com.looplab.ios`; minimum iOS 17.0; ARM64; version 0.1.0; build 270.
- Unsigned by design; Sideloadly or equivalent must re-sign before installation.
- SHA-256: `91e0356b30fc67236dc86760e006865c3971b9e4bef452cedb88a7cf79ef5ca4`.
- Public device artifact: https://livepersona.app/downloads/LoopLab-iOS-Build270-unsigned.ipa
- The device-bootstrap workflow no longer auto-runs on every branch push; invoke it explicitly after a green source regression to avoid duplicate device builds.


## Build #288 / #290 — current Release physical candidate (2026-12-12)

- Build #288 compiles the current M04.4 app source in Xcode Release configuration and packages Release-iphoneos/LoopLab.app.
- Manifest: unsigned-release-device-bootstrap; bundle com.looplab.ios; iOS 17.0 minimum; version 0.1.0; build 288; arm64; signing unsigned-requires-resign-before-install.
- SHA-256: e0e54a9ce1ac4d3717a5c9242139dff54085834136126879f146c0aabec5c2b0.
- Public artifact: https://livepersona.app/downloads/LoopLab-iOS-Build288-unsigned.ipa.
- Server copy and public re-download hashes match the Bitrise manifest exactly.
- Build #290 passes both standard iPhone 13 and compact iPhone 13 mini full Xcode test steps on branch head 5ba3b2fd. That commit changes only LoopAudioEngineOwnerTests.swift from Build #288's app-source commit, so the Release app binary remains the tested candidate.
- Build #270 stays public as the previous known-good fallback.
- Next M03 evidence remains physical: basic route navigation, background/resume, repeated cold launch, then explicit consented SmartSpectra start/stop and real pulse/breathing/expression proof.
