# Loop Lab — CircleCI build and test strategy

Status: LoopLabCore starter config and Smarter Testing suite are committed to `circleci-project-setup` and locally validated. CircleCI project connection and the first hosted run remain pending. The native iOS/Xcode workflow remains pending until the SwiftUI app target exists and a macOS executor is verified.

## Decision

CircleCI is the planned primary CI platform for Loop Lab application builds and tests. The user will add the GitHub repository to their CircleCI account/project when ready. Do not assume the CircleCI project is already connected or trigger a build until its connection and executor configuration are verified.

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

- [ ] User adds the Loop Lab GitHub repository to CircleCI.
- [ ] Confirm repository connection and selected default branch.
- [ ] Confirm CircleCI config path and runner/executor access.
- [ ] Inspect VPS OS and identify whether the installed runner is Linux, macOS or a container runner.
- [ ] Confirm available CPU, RAM, disk and Android toolchain if Android jobs will run there.
- [ ] Confirm a managed macOS executor or supported self-hosted macOS machine is available for iOS.
- [x] Add the LoopLabCore starter `.circleci/config.yml` and `.circleci/test-suites.yml` on `circleci-project-setup`; local config validation and Smarter Testing doctor pass.
- [ ] Connect/verify the CircleCI project and confirm the first hosted starter pipeline passes.
- [ ] Add the native iOS app build/test job using macOS/Xcode after the Xcode app target exists.
- [ ] Run a harmless first pipeline and inspect logs/artifacts.
- [ ] Verify all required checks are green before making them branch-protection gates.
- [ ] Decide whether the interim GitHub Actions core-test workflow should be retired.

## Starter pipeline implemented on `circleci-project-setup`

The initial CircleCI starter configuration and Swift test suite have been committed to the `circleci-project-setup` branch. The main branch is unchanged.

### Repository discovery

Only one project currently qualifies as a separate CI project: `LoopLabCore/`, because the existing GitHub Actions workflow explicitly builds and tests that Swift package. The native iOS application target does not exist yet, so it is not a separate CI project at this stage.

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

The current tests are XCTest tests in `LoopLabCore/Tests/LoopLabCoreTests/LoopLabCoreTests.swift`. The CircleCI Smarter Testing runner catalogue does not include a native Swift runner, so the repository defines one custom suite. Its `discover` command lists Swift test files. The small `.circleci/run-swift-tests.sh` adapter runs each discovered file's XCTestCase classes with SwiftPM, requests xUnit output, and adds the source-file attribute required by Smarter Testing.

The suite intentionally has no `options` block. The job uses the documented alternative `store_test_results` step, pointing at `LoopLabCore/test-results`. Test impact analysis, dynamic splitting, dynamic parallelism and automatic reruns remain disabled.

### Local validation evidence

Validated on the user's Ubuntu 24.04 VPS with CircleCI CLI 1.22.0 and the official Swift 6.2.1 image:

- `circleci config validate .circleci/config.yml`: passed.
- `circleci testsuite doctor "LoopLabCore tests"`: all required checks passed; the file-mapper and analysis checks were skipped because paid test-impact analysis is disabled; no action items remained.
- `circleci testsuite run "LoopLabCore tests" --local`: passed, 1 test-file atom and 14 XCTest cases.
- JUnit output was generated with the required `file`, `name` and `classname` testcase attributes.
- `swift build --package-path LoopLabCore`: passed.
- No lint command exists and none was invented.

The local CLI on the VPS has no CircleCI API token, so project connection, cloud pipeline creation and the first hosted CircleCI run are not yet verified. The starter branch must be connected/enabled in CircleCI before hosted execution can be confirmed. This config currently validates and tests LoopLabCore only; it does not claim to build an iOS app or run Xcode/Simulator tests.
