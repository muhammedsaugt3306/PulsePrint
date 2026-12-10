# Loop Lab — CircleCI build and test strategy

Status: CircleCI project connection, LoopLabCore CI and the managed macOS/Xcode executor are verified. Pipeline 56 passed the six functional Home UI tests. Pipeline 57 passed core job #82 but iOS job #81 failed three accessibility-audit tests; the result bundle identified eleven contrast findings and one undersized Retry target. The current patch addresses those findings, adds a dark-appearance audit and runs the Smarter Testing doctor on macOS before the full UI suite.

## Decision

CircleCI is the primary CI platform for Loop Lab application builds and tests. The GitHub repository is connected: GitHub reports a successful `ci/circleci: looplab-core` status for the `circleci-project-setup` branch. The M02 branch now requests a managed macOS/Xcode job; its availability and first result must be verified from the hosted run.

The current GitHub Actions workflow for LoopLabCore is a lightweight interim core-test check. Once CircleCI is connected and its equivalent test job is green, decide whether to remove the duplicate GitHub Actions workflow so the repository has one clear source of CI status.

## Important runner distinction

CircleCI jobs execute on a specific operating system:
- iOS / Swift app builds that use Xcode require macOS with Xcode. Use CircleCI's managed macOS executor, or a self-hosted CircleCI runner installed on an actual supported macOS machine.
- Android / Kotlin builds use Linux with JDK and Android SDK. They can run on a CircleCI Android/Linux image or a suitable Linux self-hosted VPS runner.
- A normal Linux VPS self-hosted runner cannot run Xcode or produce an iOS app build merely because CircleCI is installed on it.

CircleCI documents both macOS executors for iOS and Linux/Android machine images for Android. Verify the user's actual VPS operating system, runner type, resource class, available RAM/disk, Android SDK/JDK and network access before assigning jobs. Do not assume a macOS build environment exists on the VPS.

Official references:
- CircleCI macOS execution environment: https://circleci.com/docs/guides/execute/using-macos/
- CircleCI self-hosted runner overview: https://circleci.com/docs/runner/runner-overview/
- CircleCI Android machine image: https://circleci.com/docs/guides/execute/android-machine-image/
- CircleCI configuration reference: https://circleci.com/docs/reference/configuration-reference/

## Planned pipeline shape

### iOS (Swift / SwiftUI)
1. Checkout.
2. Print and validate Xcode and Swift versions.
3. Resolve the pinned Swift Package Manager dependencies; commit Package.resolved.
4. Run Swift formatting/lint and static checks.
5. Run LoopLabCore unit tests.
6. Run app unit tests.
7. Build and run supported iOS Simulator tests using the selected Xcode/macOS image.
8. Produce an unsigned development artifact for review when appropriate.
9. Store test results, .xcresult bundles and build artifacts with clear build/commit metadata.

A successful Simulator build does not prove live SmartSpectra camera behaviour. Physical iPhone validation remains a separate gate.

### Android (only if separately approved)
1. Checkout and validate pinned JDK/Gradle/Android SDK versions.
2. Run formatting/lint and static analysis.
3. Run unit tests.
4. Run instrumented UI tests on a supported emulator where the executor supports nested virtualization.
5. Build an unsigned debug/release artifact as appropriate.
6. Store test reports and artifacts.

Do not start an Android port or add a second platform architecture without an explicit product decision. The approved current implementation target remains native iOS.

## Branch and release policy

- Pull requests: run required lint, unit tests and platform build/test jobs relevant to changed paths.
- Main branch: run the full non-release verification suite.
- Release tags / manually approved release workflow: create signed release artifacts only after all gates pass.
- No automatic App Store, TestFlight or Play Store publishing by default.
- No production deployment, signing or publishing from a normal pull-request workflow.
- Signing keys, certificates, provisioning profiles, keystores and passwords belong only in CircleCI protected contexts/secrets. Never store them in Git or print them in logs.
- Do not enable release signing until the user explicitly approves the signing and distribution setup.

## Resource and cost discipline

- Run iOS jobs only on macOS executors; do not waste Linux runner capacity attempting Xcode builds.
- Run Android jobs only when Android is in scope.
- Cache SwiftPM and Gradle dependencies with keys derived from lockfiles and toolchain versions.
- Avoid broad, unbounded caches and unnecessary full emulator matrices on every commit.
- Start with the smallest useful simulator/device matrix and expand based on supported devices and actual defects.
- Preserve logs and test artifacts needed to diagnose failures.
- Verify CircleCI account credits, macOS resource availability and VPS capacity before enabling expensive parallel jobs.

## Activation checklist (do not mark complete until verified)

- [x] User-connected Loop Lab GitHub repository to CircleCI; GitHub commit status confirms the project integration.
- [x] Verify the `circleci-project-setup` LoopLabCore hosted job returned `ci/circleci: looplab-core = success`.
- [x] Confirm the VPS is Ubuntu 24.04/Linux; it cannot execute Xcode.
- [x] Confirm the account can run CircleCI's managed macOS `m4pro.medium` executor; the M02 iOS job started on that executor.
- [x] Add the LoopLabCore starter `.circleci/config.yml` and Smarter Testing suite; local config validation and doctor passed.
- [x] Add the native iOS/Xcode 27.1.0 job and Home UI Smarter Testing suite on `m02-native-ios-foundation`.
- [x] Run the macOS job and inspect the Xcode build, simulator tests and uploaded `.xcresult` artifact; the six-test Home suite completed with 3 passing and 3 fixture-dependent failures.
- [x] Re-run the Home suite with accessibility audits and inspect the .xcresult bundle; pipeline 57 executed ten tests, seven passed and three accessibility audits failed with eleven contrast findings and one Retry hit-region finding.
- [ ] Run `circleci testsuite doctor "LoopLab Home UI tests"` on the managed macOS executor and require the corrected eleven-test suite to pass.
- [ ] Verify all required checks are green before making them branch-protection gates.
- [ ] Decide whether the interim GitHub Actions core-test workflow should be retired.

## Starter pipeline implemented on `circleci-project-setup`

The initial CircleCI starter configuration and Swift test suite have been committed to the `circleci-project-setup` branch. The main branch is unchanged.

### Repository discovery

The repository has two build/test targets: the existing `LoopLabCore/` Swift package and the native `LoopLab.xcodeproj` iOS application. The Xcode app target and Home UI tests were added on `m02-native-ios-foundation`; the managed macOS/Xcode job has now built the app and executed the six Home tests, with three fixture-dependent failures awaiting the configuration fix.

- Language: Swift.
- Package manager: Swift Package Manager.
- Toolchain: Swift 6.2.1, matching `.github/workflows/looplab-core.yml`.
- Manifest: `LoopLabCore/Package.swift`, tools version 6.0.
- External dependencies: none.
- Lockfile: no `Package.resolved` because there are no external package dependencies.
- Install step: not needed.
- Build: `swift build --package-path LoopLabCore`.
- Test: `cd LoopLabCore && circleci testsuite run "LoopLabCore tests"`.
- Lint: no linter or lint command is configured; no artificial lint job was added.

### Image and function choice

The live published CircleCI function catalogue contained no Swift setup function, and CircleCI's convenience-image catalogue does not list a Swift language image. Therefore the starter uses the official `swift:6.2.1` Docker image instead of inventing a `cimg/swift` tag or trying to install Swift with apt. This is the smallest reliable Linux environment for the existing cross-platform Swift package. A future iOS app/Xcode job still needs a macOS executor.

No CircleCI functions or orbs are used. The job needs no Docker, AWS CLI, GitHub CLI, browser, database or other service setup. There are no secrets or environment variables to configure.

### Smarter Testing

The repository defines two custom Smarter Testing suites. `LoopLabCore tests` discovers SwiftPM XCTest files; `.circleci/run-swift-tests.sh` runs each discovered file's XCTestCase classes, requests xUnit output and adds the source-file attribute. `LoopLab Home UI tests` discovers XCUITest source files; `.circleci/run-ios-ui-tests.sh` runs each selected test class on an available iPhone Simulator, exports test nodes with `xcresulttool`, and `.circleci/xcresult-to-junit.py` converts them into file-attributed JUnit XML. The macOS suite requires the CircleCI CLI and Xcode.

The suite intentionally has no `options` block. The job uses the documented alternative `store_test_results` step, pointing at `LoopLabCore/test-results`. Test impact analysis, dynamic splitting, dynamic parallelism and automatic reruns remain disabled.

### Local validation evidence

Validated on the user's Ubuntu 24.04 VPS with CircleCI CLI 1.22.0 and the official Swift 6.2.1 image:

- `circleci config validate .circleci/config.yml`: passed.
- `circleci testsuite doctor "LoopLabCore tests"`: all required checks passed; the file-mapper and analysis checks were skipped because paid test-impact analysis is disabled; no action items remained.
- `circleci testsuite run "LoopLabCore tests" --local`: passed, 1 test-file atom and 14 XCTest cases.
- JUnit output was generated with the required `file`, `name` and `classname` testcase attributes.
- `swift build --package-path LoopLabCore`: passed.
- No lint command exists and none was invented.

The VPS CircleCI CLI has no API token, so the CLI's detailed failure-report command cannot be used from that host. CircleCI project connectivity and hosted execution are nevertheless verified through GitHub commit statuses, the CircleCI v2 job API and uploaded artifacts. Pipeline 55 ran both the Linux core job and the managed macOS/Xcode job; see the hosted evidence below.


## Native iOS job added on m02-native-ios-foundation

The Xcode project uses a managed CircleCI macOS executor with Xcode 27.1.0 and resource class m4pro.medium. This combination is listed in CircleCI's current macOS executor documentation. It runs the Home XCUITest suite on an available iPhone Simulator and stores JUnit plus the original .xcresult bundle. The existing Linux Swift 6.2.1 core job remains unchanged.

Official macOS executor and supported Xcode/resource-class reference: https://circleci.com/docs/guides/execute/using-macos/

### Hosted M02 run evidence — 2026-12-10

- The earlier iOS attempt exposed an arm64/x86_64 simulator module mismatch. The simulator destination was corrected to arm64 and the Xcode build settings pin `ARCHS=arm64` and `ONLY_ACTIVE_ARCH=YES`.
- CircleCI pipeline 55 / commit 4c478eb: LoopLabCore job #77 passed. Managed macOS/Xcode job #78 ran on m4pro-medium, built the app and completed all six Home UI tests on an arm64 iPhone 17 Pro simulator (iOS 26.5). Three passed: first-launch empty state, New Jam route and Settings/Control Guide navigation. Three failed: retry after initial library read failure, populated saved-loop route and return-state continuity.
- The uploaded `.xcresult` bundle contained 1,546 artifacts. Its SQLite test database and accessibility snapshots showed the failing scenarios had the empty-library UI (only Settings, New Jam and Control Guide buttons). The test-only `DebugLoopLibraryRepository` and launch-argument selection live inside `#if DEBUG`, but the Xcode project Debug configuration did not explicitly define the `DEBUG` Swift compilation condition. Therefore the fixture code was excluded and all scenarios used `EmptyLoopLibraryRepository`. The failure was not a no-output timeout.
- Corrective change: define `SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)"` in the project Debug configuration only; leave Release unchanged. Mark `HomeScreenUITests` as `@MainActor` to resolve XCTest actor-isolation warnings. The next pipeline must confirm 6/6 tests and a clean result bundle before Home is accepted.
- Do not mark Home or M02 complete until the hosted UI suite is green and the result bundle has been inspected. A green core job does not imply a green iOS acceptance suite.

CircleCI's configuration reference documents the `no_output_timeout` run-step setting and its 10-minute default: https://circleci.com/docs/reference/configuration-reference/

Hosted iOS verification is still pending the corrected rerun.


### Hosted M02 accessibility run evidence — 2026-12-10

- Pipeline 57 / commit `a1a2bd9`: LoopLabCore job #82 passed; managed macOS/Xcode job #81 failed after executing ten Home UI tests on the arm64 iPhone 17 Pro simulator (iOS 26.5).
- Seven tests passed: first-launch empty state, largest Dynamic Type interaction, library retry recovery, New Jam navigation, Home return-state continuity, saved-loop navigation without camera, and Settings/Control Guide navigation.
- Three tests failed only because `performAccessibilityAudit()` found issues in the empty, error and populated library states. The result bundle recorded eleven low-contrast text elements and one undersized Retry hit region. The created-date metadata was the only contrast issue classified as a full failure; other text findings were near the threshold.
- The issue screenshots showed the affected elements were secondary/tertiary grayscale text (Home subtitle, YOUR LOOPS label, empty/error copy, loop metadata and created date) and the text-only Retry control. No route, repository, camera or state-continuity regression was reported.
- Apple HIG guidance: text up to 17 pt requires at least 4.5:1 contrast; iOS buttons should have 44×44 pt hit regions. References: https://developer.apple.com/design/human-interface-guidelines/accessibility and https://developer.apple.com/design/human-interface-guidelines/buttons
- Corrective change: replace system secondary/tertiary text styles in Home with dynamic `Color.primary.opacity(0.68)` and `Color.primary.opacity(0.58)` semantic grayscale levels. This preserves the existing monochrome hierarchy and adapts to light/dark appearance; it is not a final brand palette. Both Retry actions receive a minimum 44×44 pt label hit region and a descriptive accessibility hint. Add a dark-appearance accessibility audit and explicit Retry frame assertions.
- `circleci testsuite doctor "LoopLab Home UI tests"` was attempted on the Ubuntu VPS and reported `xcrun: command not found`. This is an executor mismatch, not a missing package: the suite requires Xcode and must be checked on macOS. The current config runs doctor on the managed macOS executor before the suite.
- The new pipeline must pass all eleven UI tests with zero audit issues. Do not accept Home or begin Sound Kit until the result bundle is inspected and the user reviews the Simulator layout/safe areas.
