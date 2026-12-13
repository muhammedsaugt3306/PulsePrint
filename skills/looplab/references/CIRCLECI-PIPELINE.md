# CircleCI — Loop Lab iOS validation

Status: **ACTIVE + GREEN.** Reactivated at the user's explicit request on 2026-12-12 as the iOS simulator-validation fallback while Bitrise is plan-capped. Exact acceptance head 45ad6fc93fe86cb24aada208435a202f008e1e3a passed the full two-device workflow.

## Scope

CircleCI is used for Loop Lab's iOS validation only. Android and desktop workflows remain on the VPS. This pipeline does not sign, archive, package or publish an IPA.

## Runner

- Managed macOS executor.
- Xcode 27.1.0.
- Resource class m4pro.medium (Apple silicon).
- Linux Swift 6.2.1 job for the platform-independent LoopLabCore package tests.

CircleCI's current macOS documentation lists Xcode 27.1.0 and m4pro.medium as a supported pairing.

## Pipeline

Configuration: .circleci/config.yml on the active development branch. Main carries this documentation record without merging M07 production source.

Jobs:
1. looplab-core — swift test --package-path LoopLabCore on the official Swift 6.2.1 Linux image.
2. looplab-ios — generate the Xcode project with XcodeGen, resolve the pinned SmartSpectra 3.5.0 Swift package, then run the complete LoopLab Xcode test scheme on:
   - iPhone 13, latest installed iOS runtime;
   - iPhone 13 mini, latest installed iOS runtime.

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

The workflow is limited to main and the current active development branch:
codex/m03-device-bootstrap-smartspectra-20261211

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
- Only after the exact-head two-device run passes may M07.0/M07.1 be considered through their respective acceptance gates.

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
