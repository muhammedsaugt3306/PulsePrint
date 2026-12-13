# CircleCI — Loop Lab iOS validation

Status: **Reactivated at the user's explicit request on 2026-12-12.** This is the fallback iOS simulator-validation provider while the Bitrise workspace is at its plan resource limit.

## Scope

CircleCI is used for Loop Lab's iOS validation only. Android and desktop workflows remain on the VPS. This pipeline does not sign, archive, package or publish an IPA.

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

The VPS has CircleCI CLI 1.22.0 installed, but no local CircleCI CLI token configuration and no CIRCLE_TOKEN environment variable were present at setup time. The config is therefore validated locally and pushed to GitHub to test whether the existing CircleCI GitHub push trigger is still connected.

If no CircleCI pipeline appears after the config commit:
1. Open the CircleCI web app.
2. Select the GitHub project muhammedsaugt3306/PulsePrint and enable/setup its pipeline using .circleci/config.yml.
3. Enable a GitHub push trigger for the current development branch.
4. Alternatively, provide a CircleCI personal API token through a secure environment/secret channel; never commit it to the repository or place it in source files.

## Acceptance

- CircleCI must show a pipeline for the exact current branch head.
- LoopLabCore tests must pass.
- The complete LoopLab scheme must pass on both iPhone 13 and iPhone 13 mini.
- Both .xcresult artifacts must be present.
- A Linux-only pass or portable Swift harness pass does not count as iOS simulator acceptance.
- Only after the exact-head two-device run passes may M07.0/M07.1 be considered through their respective acceptance gates.
