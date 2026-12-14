# CircleCI — Loop Lab iOS validation

Status: **ACTIVE + GREEN.** CircleCI is the current iOS simulator-validation path while Bitrise is plan-capped. The validation workflow and the explicit unsigned Release device-package workflow are separate; packaging runs only when `device_package=true` is requested.

## Scope

CircleCI handles Loop Lab's iOS simulator validation and, when explicitly triggered, builds an unsigned Release ARM64 device IPA. Android and desktop workflows remain on the VPS. The device-package workflow does not sign or publish the IPA; publication to the LivePersona downloads VPS is a separate verified delivery step.

## Runner

- Managed macOS executor.
- Xcode 27.1.0.
- Resource class m4pro.medium (Apple silicon).
- Linux Swift 6.2.1 job for the platform-independent LoopLabCore package tests.

CircleCI's current macOS documentation lists Xcode 27.1.0 and m4pro.medium as a supported pairing.

## Pipeline

Configuration: .circleci/config.yml

Jobs:
1. looplab-core — swift test --package-path LoopLabCore on the official Swift 6.2.1 Linux image.
2. looplab-ios — generate the Xcode project with XcodeGen, resolve the pinned SmartSpectra 3.5.0 Swift package, then run the complete LoopLab Xcode test scheme on:
   - iPhone 13, latest installed iOS runtime;
   - iPhone 13 mini, latest installed iOS runtime.

3. looplab-device-package — only when pipeline parameter `device_package=true` is supplied: build `Release-iphoneos` for generic iOS/ARM64, verify bundle/version/architecture/unsigned state, create the IPA and manifest, and store both as CircleCI artifacts. The manifest records whether a SmartSpectra key was embedded; the required default state is `not-embedded`. This workflow does not install, sign or publish the artifact.

Device packaging also requires an explicit positive integer `device_build_number` pipeline parameter. It is the app's global `CFBundleVersion`, not CircleCI's per-project job number. The default `0` intentionally fails closed; never let a lower CircleCI counter silently downgrade an app build. The most recent recorded project build sequence is #303, so the current candidate is #304. The manifest records both `build_version` and the independent `circleci_run_number` for traceability.

CircleCI's Xcode 27.1 image no longer pre-creates iPhone 13 / iPhone 13 mini, but the image still exposes those CoreSimulator device types. The pipeline creates the exact two acceptance simulators against the installed iOS 27.0 runtime when they are absent, records their UUIDs through BASH_ENV, and runs by UUID. Both simulator runs are sequential and use separate .xcresult bundles. The job preserves both result bundles as CircleCI artifacts.

## Apple Silicon build correction

The earlier CircleCI attempt exposed a simulator architecture mismatch. The iOS test command therefore explicitly uses:
- destination arch=arm64;
- ARCHS=arm64;
- ONLY_ACTIVE_ARCH=YES;
- CODE_SIGNING_ALLOWED=NO;
- -parallel-testing-enabled NO.

Do not remove these settings without reproducing and understanding the earlier failure.

## Branch scope

The workflows are limited to main and the active development branches:
- `codex/m03-device-bootstrap-smartspectra-20261211`
- `codex/m05-gameplay-audio-ux-20261214`

Update the branch filter when the active development branch changes.

## Authentication and activation

The VPS CircleCI CLI 1.22.0 is authenticated through the user's local CLI configuration at `~/.config/circleci/config.yml`; the token value is never committed to the repository. Failure reports, job steps and run status can therefore be inspected directly from the VPS.

The GitHub push integration is active. Two CircleCI project entries currently watch the repository; one redundant queued copy was cancelled during the acceptance run to avoid duplicate macOS usage. Keep only one active project integration when operational cleanup is performed.

## Acceptance

- CircleCI must show a pipeline for the exact current branch head.
- LoopLabCore tests must pass.
- The complete LoopLab scheme must pass on both iPhone 13 and iPhone 13 mini.
- Both .xcresult artifacts must be present.
- A Linux-only pass or portable Swift harness pass does not count as iOS simulator acceptance.
- Only after the exact-head two-device run passes may a source slice be considered through its own acceptance gate.
- A device package must come from the intended exact source head, pass Release/ARM64/Info.plist/unsigned/archive checks, and have its SHA-256 verified before any VPS publication.

## M07 acceptance evidence — GREEN

- Tested head: `45ad6fc93fe86cb24aada208435a202f008e1e3a`.
- CircleCI run: `18f89676-bf00-4d34-a67d-b1a79fb5a5ba`.
- `looplab-core`: 14/14, 0 failures.
- iPhone 13: 105/105 app tests + 27/27 UI tests.
- iPhone 13 mini: 105/105 app tests + 27/27 UI tests.
- Total: **278/278**, 0 failures.
- Both xcodebuild invocations ended `TEST SUCCEEDED`; both exit codes were 0.
- Simulator preparation, XcodeGen, pinned-package resolution and artifact upload all succeeded.
- Both xcresult bundles were uploaded.


## M05 authored Drums/Keys gate — GREEN (2026-12-14)

- Exact tested head: `eae121da5329063f204aa206737be9661900ea18`.
- CircleCI run: `775af0cc-7599-48e7-9186-91ee5a877b80`; workflow `looplab-ios-validation` succeeded.
- LoopLabCore: 21/21, zero failures.
- iPhone 13: 171/171 app unit + 39/39 UI.
- iPhone 13 mini: 171/171 app unit + 39/39 UI.
- Total: **441/441, zero failures**.
- Both Xcode runs ended `TEST SUCCEEDED`; standard and compact `.xcresult` bundles were stored as artifacts.
- This is automated evidence only. It does not replace physical-iPhone audio listening or genuine SmartSpectra signal verification.


## M05 exact-head device package — GREEN (2026-12-14)

- Source head: `eae121da5329063f204aa206737be9661900ea18` (same exact product source as the 441/441 two-device validation run).
- CircleCI device-package run: `03ff1e9f-c6ef-4117-9617-19cff8a31cae`; job `106590a3-5a6b-4057-9f07-c9a1e9e626bd`.
- Release ARM64 IPA: `LoopLab-iOS-Build172-unsigned.ipa`; bundle `com.looplab.ios`; iOS minimum 17.0; version 0.1.0 (172); unsigned.
- Manifest credential state: `not-embedded`. Do not claim live SmartSpectra sensing from this package.
- SHA-256: `da8c488513d34680e30f5908c4bdec5ed2056356fe816a4857af6eef4f7676d5`.
- Public URL: [https://livepersona.app/downloads/LoopLab-iOS-Build172-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build172-unsigned.ipa). The public file was downloaded back and matched the CI/VPS SHA-256 byte-for-byte.

## M08.1 latest exact-head validation — GREEN (2026-12-14)

- App-source head: `dc1bd4a10358dc9651b3fe1b416eefc1add7af6c`.
- CircleCI run: `d66a7e4e-e89b-4386-8a8f-200249d77e80`; workflow `c105b172-02e0-41b6-8532-c6ed46784177`.
- LoopLabCore: **21/21**.
- iPhone 13: **171 app unit + 39 UI**.
- iPhone 13 mini: **171 app unit + 39 UI**.
- Total: **441/441, zero failures**; both simulator exit codes were 0; both Xcode runs ended `TEST SUCCEEDED`.
- The corrected accessibility-size Live Jam header passes AX3 light/dark audits. Drums/Keys lane ownership, fixed-footer reachability and touch-only setup-copy removal are covered by the UI suite.

## Build 303 — exact-source public Release device package (2026-12-14)

- App-source validation head: `dc1bd4a10358dc9651b3fe1b416eefc1add7af6c`.
- Package pipeline commit: `0a6d0f9e1bda2f1be5fc8128ad1a9a9a54d84990` (CircleCI build-number parameter/docs only; app source unchanged).
- CircleCI device-package run: `97f4959b-f5d8-4c5b-8786-6f71b68b357c`; job `9564cb8a-dc88-46c1-bc17-2a3b8c706b58`.
- Release ARM64 IPA: `LoopLab-iOS-Build303-unsigned.ipa`; bundle `com.looplab.ios`; minimum iOS 17.0; version 0.1.0 (303); unsigned.
- SmartSpectra framework is present; reusable API key and provisioning profile are absent. Manifest says `smartspectra_credential=not-embedded`.
- SHA-256: `6bbf0dc7245b1167c82cc79c1796b6fcacfddf6a9859e5ebc94a8b28d0ba6e6b`.
- Public URL: [https://livepersona.app/downloads/LoopLab-iOS-Build303-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build303-unsigned.ipa). HTTP 200; public re-download matched the CI artifact byte-for-byte.
- This key-free IPA is for re-signed touch-only/audio physical review. It cannot be used as evidence of live SmartSpectra sensing until private credential provisioning or OAuth/App Attest is physically validated.

## M08.2 exact-head validation — GREEN (2026-12-14)

- Exact tested app-source head: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`.
- CircleCI run: `3806f3b6-3306-433d-b3fa-49f50ad14e75`; workflow `looplab-ios-validation` — **SUCCEEDED**.
- LoopLabCore: **21/21**.
- iPhone 13: **184 app unit + 39 UI**.
- iPhone 13 mini: **184 app unit + 39 UI**.
- Total: **467/467, zero failures**. Both Xcode runs ended `TEST SUCCEEDED`; standard and compact exits were 0.
- Sound Kit light/dark contrast, selection continuity, instrument previews, Dynamic Type/touch targets and the full Live Jam/Readiness/Your Loop regression passed.

## Build 304 — exact-head public Release device package (2026-12-14)

- Exact app-source head: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`.
- CircleCI device-package run: `a994722d-edcf-42a2-a7d3-82015d25f3b4`; job `9f20f57d-46e0-4478-ba69-75d40a24fcb6`.
- Release ARM64 IPA: `LoopLab-iOS-Build304-unsigned.ipa`; bundle `com.looplab.ios`; minimum iOS 17.0; version 0.1.0 (304); intentionally unsigned.
- Manifest: `smartspectra_credential=not-embedded`; `presage_oauth_configuration=not-embedded`; `app_attest_environment=development`.
- Independent inspection confirmed the API-key Info.plist field is empty, no Presage OAuth plist is present, no provisioning profile/code signature is present, and the IPA archive is valid.
- SHA-256: `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`.
- Public URL: [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa). HTTP 200; public re-download matched the CI artifact byte-for-byte.
- This package is for re-signed touch-only/audio physical review. It cannot prove live SmartSpectra sensing; OAuth testing requires a private locally signed build containing the registered app's Presage plist and App Attest capability.
