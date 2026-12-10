# Loop Lab — Bitrise iOS build and test pipeline

Status: **Configured and validated; first macOS build/test run pending.**

## Provider and app

- CI provider: Bitrise.
- Existing Bitrise app: PulsePrint, already connected to the GitHub repository.
- Default branch: main.
- Project type: iOS.
- Build stack: osx-xcode-27.2.x (stable Xcode 27.2 stack).
- Workflow: m02_ios_test.
- Configuration: repository-root bitrise.yml.
- Build mode: unsigned Simulator build and tests only. No signing, IPA export, TestFlight, App Store upload or production deployment.

The GitHub repository remains named PulsePrint until the owner renames it manually. The product is Loop Lab.

## Workflow

1. Clone the selected branch/PR commit from GitHub.
2. Run the platform-independent LoopLabCore Swift package tests with swift test.
3. Install XcodeGen with Homebrew if it is not already available.
4. Generate LoopLabApp/LoopLab.xcodeproj from LoopLabApp/project.yml.
5. Run the LoopLab Xcode scheme on Bitrise's prewarmed iOS Simulator using the Xcode Test step. This includes the app unit-test and UI-test targets.
6. Publish the Xcode test results and diagnostic artifacts to Bitrise.

The workflow uses no signing credentials and creates no release artifact.

## Triggers and cost controls

- Pull requests from codex/m02-native-ios-foundation-20261210.
- Pushes to codex/m02-native-ios-foundation-20261210.
- No broad build matrix, parallel simulator matrix or release workflow.
- Keep the first verification run single-destination. Expand only when real device/layout coverage requires it.
- The workflow does not run automatically on every main-branch push.
- Confirm account build minutes/credits before adding repeated or scheduled jobs.

## Verification checklist

- [x] Existing Bitrise PulsePrint app discovered in the connected workspace.
- [x] App setup completed as an iOS project.
- [x] Bitrise default branch set to main.
- [x] Stable Xcode 27.2 macOS stack selected.
- [x] Repository bitrise.yml authored and validated with no errors or warnings.
- [x] Workflow includes LoopLabCore tests and native iOS unit/UI tests.
- [ ] Incoming GitHub webhook registered and verified.
- [ ] First build of the M02 PR completes.
- [ ] XcodeGen project generation confirmed in the build log.
- [ ] LoopLabCore tests pass on macOS.
- [ ] iOS Simulator build and app unit/UI tests pass.
- [ ] .xcresult and test reports inspected.
- [ ] Home screen screenshots and interactions reviewed.
- [ ] Physical iPhone launch recorded separately.

Do not mark M02 or Screen 01 complete until the relevant build, test and review evidence exists.

## Troubleshooting boundaries

- If Git checkout fails, inspect Bitrise's GitHub connection and repository permissions before changing source.
- If XcodeGen generation fails, inspect the XcodeGen manifest and generated-project log.
- If the scheme or simulator cannot be found, inspect the generated shared scheme and the stack's available Simulator runtime.
- If app compilation fails, fix the source and rerun the same workflow before expanding scope.
- A green Simulator build does not prove SmartSpectra camera functionality; M03 still requires a physical iPhone.
