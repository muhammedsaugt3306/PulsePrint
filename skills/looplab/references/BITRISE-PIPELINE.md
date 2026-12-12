# Loop Lab — Bitrise iOS build and test pipeline

Status: **GREEN automated M02 checkpoint. Build #130 on exact commit `3b4d429b` passed LoopLabCore 14/14, standard iPhone 13 app unit 27/27 + UI 22/22, compact iPhone 13 mini app unit 27/27 + UI 22/22: 112/112 executions, 0 failures. Both Xcode test steps, diagnostics/screenshots and artifact deployment succeeded; cost 0 credits. M02 remains open only for screenshot approval, VoiceOver and physical-iPhone review.**

## Provider and app

- CI provider: Bitrise.
- Existing Bitrise app: PulsePrint, connected to the GitHub repository.
- Default branch: main.
- Project type: iOS.
- Build stack: osx-xcode-27.2.x (stable Xcode 27.2 stack).
- Workflow: m02_ios_test.
- Configuration: repository-root bitrise.yml and matching Bitrise app configuration.
- Build mode: iOS Simulator build/tests only. No release certificate, provisioning profile, IPA export, TestFlight, App Store upload or production deployment.

The GitHub repository remains named PulsePrint until the owner renames it manually. The product is Loop Lab.

## Workflow

1. Clone the selected branch commit from GitHub.
2. Run the platform-independent LoopLabCore Swift package tests with swift test.
3. Install XcodeGen with Homebrew if it is not already available.
4. Generate LoopLabApp/LoopLab.xcodeproj from LoopLabApp/project.yml.
5. Run the LoopLab Xcode scheme on Bitrise's prewarmed iOS Simulator. This includes app unit tests and XCUITest UI tests.
6. Even when Xcode tests fail, export screenshots and diagnostic text from BITRISE_TEST_DEPLOY_DIR.
7. Publish the Xcode result bundle, test log, screenshots and diagnostics to Bitrise.

Simulator code signing performed by Xcode is local to the test runtime. No release signing credentials are used.

## Triggers and cost controls

- GitHub webhook is registered.
- Pushes to codex/m02-native-ios-foundation-20261210 trigger m02_ios_test automatically.
- The workflow intentionally has no pull_request trigger: this Bitrise app holds PR-triggered builds for manual approval. The push trigger provides automatic validation for the dedicated PR branch without a duplicate held build.
- Do not build on every main-branch push, use a simulator matrix or add scheduled runs without a clear need.
- Batch related repository changes into one commit because each push starts a build.
- First successful build reported credit_cost 0.

## Verification record — 2026-12-10

### Build #1 — baseline

- [x] Bitrise app setup and Xcode 27.2 stack.
- [x] XcodeGen generated the project.
- [x] LoopLabCore tests: 14 passed.
- [x] Native iOS app compiled.
- [x] App unit tests: 8 passed.
- [x] Home/navigation UI tests: 2 passed.
- [x] Build completed successfully; credit_cost 0.
- [x] xcodebuild_test.log and Test-LoopLab.xcresult.zip uploaded.

### Build #15 — Home hardening

- [x] XcodeGen generation and app compilation succeeded.
- [x] App unit tests: 9 passed, including initial-load retry and stale-response rejection.
- [ ] UI test suite fully green.
- [ ] Populated-library UI test reliably selects its Debug-only fixture and opens the matching LoopID.
- [ ] Retry UI test completes without brittle assertions about an element disappearing from the accessibility tree.
- [x] XCUITest screenshots and diagnostics were attached to the Xcode result bundle and uploaded with the failed build.
- [x] Build completed with credit_cost 0.

The two UI-test issues are being fixed. They do not invalidate the earlier baseline build, but Screen 01 remains open until the expanded tests pass.

## Workspace-plan limitation

The workspace plan does not expose Bitrise's separate Test Reports API (403). The Xcode result bundle, xcodebuild log and diagnostics artifacts are still uploaded and remain the source of truth. The workflow now exports screenshots and diagnostic text as ordinary build artifacts even when the test step fails.

## Remaining verification

- [x] Build #61 complete workflow passed: 14 core tests + 21 app unit and 14 UI tests on each simulator (84 successful executions; 0 credits).
- [x] Home, Sound Kit, Readiness and Live Jam Apple accessibility audits passed on both simulator sizes.
- [x] Compact iPhone 13 mini (375 pt) and AX3 Dynamic Type checks passed.
- [x] Screenshot export, screenshot manifest, Xcode result bundle, test log and artifact deployment succeeded.
- [ ] User inspects and approves the grayscale screenshots for all implemented M02 screens.
- [ ] Actual VoiceOver spoken-navigation and focus-order review on an iPhone.
- [ ] Physical-iPhone M02 launch/smoke review and observations.

Do not mark M02 complete until the manual screenshot, VoiceOver and physical-iPhone reviews and any remaining page gates are recorded. A green Simulator run does not prove SmartSpectra camera functionality; M03 still requires a physical iPhone.


### Build #23 — fixture diagnosis and accessibility follow-up

- [x] LoopLabCore tests: 14 passed.
- [x] Native app unit tests: 12 passed.
- [x] All four Home UI test methods executed.
- [ ] Home UI suite fully green: the run ended with seven assertions failing.
- [x] DEBUG-only diagnostics confirmed empty, populated and retry fixture modes were active in the app.
- [x] Populated fixture loaded one loop; retry fixture loaded one loop after Retry.
- [x] Root cause narrowed from fixture injection to saved-loop row accessibility discovery as a Button.
- [x] Removed the unnecessary `.accessibilityElement(children: .ignore)` override and temporary DEBUG diagnostics.
- [x] Replaced stale diagnostic-string assertions with direct screen-state and hittable-button assertions.
- [x] Build completed with credit_cost 0.
- [ ] Follow-up run passes all UI tests and saved-loop navigation.


### Build #24 — all automated tests green; exporter-only CI error

- [x] LoopLabCore: 14/14.
- [x] Native app unit tests: 12/12.
- [x] Home UI tests: 4/4.
- [x] Empty/New Jam, populated saved-loop open, retry recovery, Settings and Control Guide tests all passed.
- [x] Xcode Test step succeeded and exported the .xcresult/test log.
- [x] Build cost: 0 Bitrise credits.
- [ ] Overall build status: currently error only because the diagnostics script's `find -exec` command was malformed. The next commit replaces `-exec` with NUL-safe Bash read loops and makes attachment export best-effort so diagnostics cannot turn a successful test run into a failed build.


### Build #25 — complete CI success

- [x] LoopLabCore: 14/14.
- [x] Native app unit tests: 12/12.
- [x] Home UI tests: 4/4.
- [x] Saved-loop open, retry recovery, Settings and Control Guide routes passed.
- [x] Diagnostics exporter succeeded and produced four named screenshot files in the deploy workspace.
- [x] Bitrise artifact/test-report deployment succeeded; complete workflow status success.
- [x] Credit cost: 0.
- [ ] Copy the four named PNGs into the deploy root so they appear as individual downloadable artifacts, then complete visual review.


### Build #26 — standalone screenshots and full CI success

- [x] LoopLabCore: 14/14.
- [x] Native app unit tests: 12/12.
- [x] Home UI tests: 4/4.
- [x] Diagnostics export and Bitrise artifact/test-report deployment succeeded.
- [x] Four named PNGs published individually: empty, error, recovered and populated Home.
- [x] .xcresult bundle, screenshot manifest and xcodebuild log uploaded.
- [x] Complete workflow status success; credit cost: 0.
- [x] Build #29 passes AX3 Dynamic Type and all tested 44-point target checks after the Retry fix.
- [ ] Screenshot visual review, VoiceOver, narrow-layout and physical-device review.


### Build #27 / #28 — AX3 and touch-target verification

- Build #27 ran the new accessibility test suite and exposed a real failure: empty-library `Try again` hit region was 34.3 pt high, below the 44 pt minimum.
- Kept the assertion. Both Retry variants now share a helper that enforces a 44 pt minimum height and rectangular content shape.
- Build #28 was aborted before Xcode tests as a duplicate run of the same failing commit; 0 credits.
- [ ] Build #29 passes all tests, including AX3 and Retry hit target.


### Build #29 — full workflow success

- [x] LoopLabCore: 14/14.
- [x] Native app unit tests: 12/12.
- [x] Home UI tests: 5/5, including AX3 Dynamic Type.
- [x] Empty-state Retry button corrected from 34.3 pt to a 44 pt minimum; test assertion retained and passed.
- [x] Settings, New Jam, Retry, saved-loop row and Control Guide hit targets passed the 44 pt minimum checks in tested states.
- [x] Five named Home screenshots published as standalone private artifacts, including AX3.
- [x] Xcode result bundle and test log deployed.
- [x] Complete Bitrise workflow success; credit cost: 0.
- [ ] Visual screenshot review, compact-width simulator test, actual VoiceOver review and physical-device review.


### Accessibility semantics follow-up

- Added explicit labels/hints for Settings, New Jam, Retry and Control Guide; decorative symbols hidden.
- UI tests assert exact New Jam/Control Guide labels and return-to-Home navigation.
- Next push-triggered build verifies the additional assertions. Actual VoiceOver review remains manual.


### Build #33 — accessibility semantics and full workflow success

- [x] LoopLabCore: 14/14.
- [x] Native app unit tests: 12/12.
- [x] Home UI tests: 5/5.
- [x] AX3 Dynamic Type test.
- [x] Retry 44 pt hit target and recovery.
- [x] Exact New Jam and Control Guide labels; Settings/Control Guide return-to-Home routes.
- [x] Five private PNG screenshot artifacts, .xcresult and test log deployed.
- [x] Complete workflow success; 0 credits.
- [ ] Compact-width Simulator, user screenshot review, actual VoiceOver and physical-iPhone review.
- Builds #31 and #32 were aborted before the full suite completed; Build #33 reran and passed the complete suite.


### Compact-width CI extension — verified by Build #37

- [x] Standard iPhone 13 simulator run passed: 12 app unit + 5 Home UI tests.
- [x] Compact iPhone 13 mini (375 pt logical width) run passed: 12 app unit + 5 Home UI tests.
- [x] Core suite passed 14/14; total 48 successful test executions.
- [x] Five compact screenshots, .xcresult, test log and manifest published.
- [ ] Review screenshots for clipping/wrapping/hit targets; actual VoiceOver and physical-iPhone review remain manual.


### Build #35 — compact simulator result and follow-up

- Standard iPhone 13: core 14/14, app unit 12/12, Home UI 5/5; all 31 tests passed.
- iPhone 13 mini: app unit 12/12 and first 3 Home UI tests passed; no result was emitted for the next populated saved-loop UI test. The run was aborted without a captured assertion failure; 0 credits.
- Removed eager app.debugDescription from all Home UI-test assertion messages.
- Build #37 reran the full compact suite (not filtered) and passed all five Home UI tests, including the populated saved-loop test. Build #35 was an early abort, not a confirmed test failure.


### Build #37 — complete workflow success

- [x] LoopLabCore 14/14.
- [x] Standard iPhone 13: 12/12 app unit + 5/5 Home UI.
- [x] Compact iPhone 13 mini: 12/12 app unit + 5/5 Home UI.
- [x] 48 total successful test executions across both simulators.
- [x] Screenshot export, XCUITest report upload and artifact deployment succeeded.
- [x] Full Bitrise workflow success; 0 credits.
- [ ] User screenshot approval, actual VoiceOver and physical-iPhone review.


### Apple accessibility audit — queued for Build #39

- Added two XCUITest calls to Apple's XCUIApplication.performAccessibilityAudit(): empty Home and populated Home, including a second audit after scrolling.
- Both tests run on standard iPhone 13 and compact iPhone 13 mini in the same workflow.
- The audit checks system accessibility heuristics but cannot validate actual VoiceOver reading order; manual device review remains required.


### Build #39 — audit diagnostic result

- Core 14/14 and app unit 12/12 passed.
- Normal Home UI tests passed; new audit tests found 2 empty-state and 6 populated-state contrast-nearly-passed issues.
- Compact Xcode Test was skipped because standard test step failed. Artifact export and deployment succeeded; 0 credits.
- Build #40 captures detailed issue metadata (type, element label, identifier, frame and detailedDescription) to identify the exact color tokens needing correction.


### Build #39 — accessibility audit diagnostics pending

The built-in Apple audits ran successfully as test code but detected eight contrast issues on standard iPhone 13: two empty Home and six populated Home initial/scrolled states. Existing navigation, Dynamic Type and recovery UI tests plus all unit tests passed. The compact step was skipped after the standard Xcode Test step failed. The next test commit adds issue-level logs (audit category, compact/detailed description, element label, identifier and element debug description) so fixes target actual UI elements rather than guessing. No issues are ignored.


### Build #40 — audit output investigation

- 14 core + 12 app unit passed; all five non-audit Home UI tests passed.
- Apple audit failed on three contrast findings (empty Home once; populated Home initial and scrolled). Multiline assertion detail was truncated by xcbeautify; compact step skipped; 0 credits.
- Build #41 emits single-line issue diagnostics with full descriptions and element metadata to stdout.


### Build #40 diagnostics and contrast remediation — Build #44 pending

Build #40's detailed Apple audit output identified the Home subtitle, empty-library message, saved-loop metadata and saved-loop date as insufficient-contrast elements. All used .secondary. Source now uses a shared dynamic semantic label colour at 72% opacity for all seven secondary Home text locations, including loading and error states. The audit remains strict with no ignored findings. Build #44 passed both standard and compact simulator audit suites; screenshot/test-report export and artifact deployment also succeeded.


### Build #44 — automated Home gate passed (2026-12-10)

- Bitrise full workflow: SUCCESS; 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/76068382-4a7e-46ba-81b2-28a867a4416e).
- LoopLabCore: 14/14 passed.
- App unit tests: 12/12 passed on standard iPhone 13 and 12/12 on compact iPhone 13 mini.
- Home UI tests: 7/7 passed on iPhone 13 and 7/7 on iPhone 13 mini.
- Apple accessibility audits passed for empty Home and populated Home (initial and scrolled) on both simulators. Dynamic Type, New Jam, retry/recovery, saved-loop selection and Settings/Control Guide navigation all passed.
- XCUITest screenshot export, test reports and artifact deployment succeeded.
- The automated Home gate is green. M02 remains active until the user approves the screenshots and manual VoiceOver/physical-iPhone review is completed. Do not start Sound Kit or mark M02 complete before that review.

### Build #61 — complete automated M02 cross-screen verification (2026-12-10)

- [x] Bitrise full workflow: **SUCCESS**, 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).
- [x] LoopLabCore: 14/14 tests passed.
- [x] Standard iPhone 13: 21/21 native app unit tests and 14/14 UI tests passed.
- [x] Compact iPhone 13 mini (375 pt): 21/21 native app unit tests and 14/14 UI tests passed.
- [x] Total: **84 successful test executions** (14 core + 42 app unit + 28 UI), with no failed tests.
- [x] Home empty/populated/error/recovery and saved-loop navigation; Settings and Control Guide navigation passed.
- [x] Sound Kit selection, selected-state propagation, Continue/Back continuity, Dynamic Type and minimum touch-target checks passed.
- [x] Readiness production-pending state, DEBUG-only route fixture and AX3 accessibility audit passed; no camera permission or capture session was started.
- [x] Live Jam same-session kit continuity, truthful disconnected audio/camera state, no fake transport controls and AX3 accessibility audit passed.
- [x] Apple accessibility audits passed for the implemented Home, Sound Kit, Readiness and Live Jam states on both simulator sizes.
- [x] Screenshot export, screenshot manifest, Xcode result bundle, test log and artifact deployment succeeded.
- [ ] User review/approval of the grayscale screenshots remains open.
- [ ] Actual VoiceOver spoken-navigation/focus-order review on an iPhone remains open.
- [ ] Physical-iPhone M02 smoke review remains open; simulator results do not substitute for device evidence.

Build #61 verifies the current M02 code. It does not prove real SmartSpectra sensing, camera permission/lifecycle, AVAudioEngine playback or physical-device behaviour. Keep production readiness and audio states disconnected until M03/M04 implement their real owners.

### Build #62 — documentation-only trigger

- [x] The documentation commit `05e9986e20de61cdc3a27cf9df6b92f0d6f7a175` triggered the push workflow automatically.
- [x] Aborted before Xcode tests because it changed documentation only and Build #61 had already validated the unchanged application source on both simulators.
- [x] 0 Bitrise credits charged. Build #61 remains the source-code verification record for this documentation-only follow-up.

### Build #63 — documentation-only status correction

- [x] Commit `8f0a86cc72e69d6af3afc319fea0ecaa4995358e` corrected the M02 status formatting and recorded Build #62.
- [x] The push webhook started a duplicate simulator workflow; it was aborted before Xcode tests because Build #61 validates the unchanged application source.
- [x] 0 Bitrise credits charged.


### Build #80 — Live Jam title contrast follow-up

- The standard iPhone UI suite identified one remaining AX3 contrast issue on the Live Jam title after the redundant selected-kit sentence was removed.
- Build #80 was stopped to let the next commit verify an explicit semantic system-background surface behind the scroll content.
- No complete standard/compact result was produced.

### Build #81 — semantic background candidate (aborted)

- Commit `1fa4285` adds `AccessibleSemanticColors.background(for:)` behind the Live Jam scroll-content container.
- Build #81 was aborted before a complete result after code review found a stale functional UI assertion for `liveJam.kitSelected`, which commit `2dc752f` had intentionally removed.
- Credit cost reported by Bitrise: 0.
- Next: correct the test and Screen 04 contract, then run the full strict standard + compact workflow. Do not weaken or skip Apple's accessibility audit.


### Build #82 — Live Jam title contrast still failing

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. The corrected selected-kit/navigation test passed; `testLiveJamPassesAccessibilityAuditAtAX3` still failed on `liveJam.title`.
- Compact iPhone 13 mini suite was skipped after the standard failure.
- Screenshot export, diagnostics and XCUITest result-bundle artifact deployment succeeded; Bitrise credit cost: 0.
- The parent system-background surface did not resolve the title. Commit `060c9b4` added the explicit semantic label foreground; Build #83 confirms the Live Jam title audit now passes. The next blocker is the separate Readiness heading contrast finding.


### Build #83 — Live Jam passes; Readiness AX3 fails

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. Live Jam AX3 passed; Readiness AX3 failed on `WHY THE CAMERA`.
- Compact iPhone 13 mini suite was skipped after the standard failure.
- Screenshot export, diagnostics and XCUITest result-bundle artifact deployment succeeded; Bitrise credit cost: 0.
- Commit `ffe4e7c` added `AccessibleSemanticColors.background(for: colorScheme)` to the inner Readiness scroll-content VStack; Build #85 confirms the Readiness AX3 audit passes. The next source change gives the Live Jam title Text its own explicit system-background fill. Keep the audit strict and rerun both simulator sizes.


### Build #84 — SwiftPM worker stall

- The LoopLabCore test/install script remained in SwiftPM “Planning deferred tasks” without log progress and never reached Xcode tests.
- The worker was aborted via API; no test result was produced. The exact commit was retried as Build #85.

### Build #85 — Readiness passes; Live Jam title contrast still fails

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14 passed. Readiness AX3 passed; Live Jam title AX3 failed again on `liveJam.title`.
- Compact iPhone 13 mini suite was skipped after the standard failure.
- Screenshot export, diagnostics and XCUITest result-bundle artifact deployment succeeded; Bitrise credit cost: 0.
- The next targeted source change adds a direct system-background fill to the Live Jam title Text, then reruns both simulator sizes without weakening Apple's audit.


### Build #86 — Live Jam title contrast persists

- LoopLabCore: 14/14 passed.
- Native app unit tests: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14. Readiness AX3 passed; Live Jam AX3 failed on `liveJam.title` despite a direct system-background fill on the title Text.
- The Xcode test step stopped emitting output after standard UI test results; the worker was aborted. Compact iPhone 13 mini did not run. Bitrise credit cost: 0.
- No Build #86 screenshot/result-bundle artifact deployment completed. The test log retained the failure detail.
- Next: give Live Jam the same full-height root `VStack`/semantic background structure used by Readiness and rerun the strict standard and compact suites.


### Build #87 — Live Jam contrast remains unresolved

- LoopLabCore: 14/14 passed; native app unit: 27/27 passed.
- Standard iPhone 13 UI suite: 13/14. Readiness AX3 passed; Live Jam AX3 failed on `liveJam.title` after the full-height root surface alignment.
- All 14 UI test methods emitted results; Xcode test step did not finalize and was aborted. Compact iPhone 13 mini did not run. Bitrise cost: 0 credits.
- No final screenshot/result-bundle artifact deployment completed for Build #87.
- Next: switch only the large Live Jam title from the UIKit semantic label bridge to SwiftUI `.primary`, then rerun strict standard + compact suites.

### Build #102 — exact-head rerun (2026-12-11)

- Commit: `d7c9d33c7e7a0fa240e70b2628194eb60df1365b`; no source changes from the previous run.
- LoopLabCore: 14/14.
- Native app unit tests: 27/27.
- Standard iPhone 13 UI: 21/22. The one failure was `Failed to terminate com.looplab.ios:5432` during XCUITest fresh launch.
- Compact iPhone 13 mini was skipped after the standard failure.
- Screenshot export, simulator diagnostics and XCUITest result-bundle deployment succeeded.
- Credit cost: 0.

### Build #103 — exact-head rerun (2026-12-11)

- Commit: `d7c9d33c7e7a0fa240e70b2628194eb60df1365b`; no source changes.
- LoopLabCore: 14/14.
- Standard iPhone 13 UI: 21/22. The only failure was dark-mode AX3 contrast on the Readiness introduction explanation; light Readiness and the other 21 UI tests passed.
- Compact iPhone 13 mini was skipped after the standard failure.
- The Xcode log compiled the native app unit-test target but contained no app-unit test execution results; no pass is claimed for that target in Build #103.
- Screenshot export, simulator diagnostics and XCUITest result-bundle deployment succeeded.
- Credit cost: 0.
- The Build #102 launch/termination error did not reproduce. Keep it as a separate intermittent runner finding; do not bundle a launch-helper change into the Readiness contrast correction.
- Next: add a local semantic system-background surface and stable identifier to the Readiness introduction explanation, keep the Apple audit strict, and rerun standard + compact.

### Build #104 — aborted before test results (2026-12-11)

- Candidate commit `33f26862`; aborted before test completion. No test result is attributed to this run. Operator error; 0 credits.

### Build #105 — standard iPhone 13 (2026-12-11)

- Exact commit `33f26862a115922e6ab0e9ceca14afc904adae08`.
- LoopLabCore 14/14; native app unit tests 27/27.
- Standard iPhone 13 UI 20/22. Two Readiness AX3 failures: the explanation was required to fit entirely in the initial viewport. Both failures occurred before Apple's audit.
- Compact iPhone 13 mini skipped after standard failure. Bitrise cost: 0 credits.
- Next: keep the first heading fully visible on entry, scroll to the explanation, audit it in its own viewport, and rerun standard + compact. No accessibility audit or contrast threshold is to be weakened.

### Build #108 — standard iPhone 13 (2026-12-11)

- Exact commit `56b37b4c92e206bb86293313b81c5383d24f452c`.
- LoopLabCore 14/14; native app unit tests 27/27.
- Readiness AX3 light/dark passed.
- Standard Your Loop reported contrast on `yourLoop.arrangementUnavailable` during later section audits. Compact iPhone 13 mini skipped.
- Screenshots, xcodebuild log, result bundle and diagnostics deployed. Cost: 0 credits.
- Next run keeps Apple's audit unchanged and tests exact Your Loop explanatory nodes in fully visible viewports with local semantic background surfaces.

### Build #111 — standard iPhone 13 (2026-12-11)

- Exact commit `7f116a81e3c1b81a62fd207a36400f4bdcdc9826`.
- Source compiled; standard Your Loop AX3 tests failed on overscroll geometry before the intended paragraph audits.
- Arrangement heading/explanation were moved to negative Y coordinates; Playback heading was also above the viewport.
- Compact step skipped after standard failure. Artifacts/diagnostics exported. Cost: 0 credits.
- Next: small bidirectional coordinate drags instead of full-page swipes; semantic paragraph surfaces and Apple audit thresholds remain unchanged.

### Build #114 — standard iPhone 13 (2026-12-11)

- Exact commit `915ce64582d7c8d8776990e29c49edcd35fce4f5`.
- Core 14/14; app unit 27/27.
- Standard UI executed 22 methods; five assertion failures in three AX3 methods.
- Readiness light passed. Readiness dark re-reported the already dedicated-audited intro during the later Camera audit.
- Your Loop kit was visibly flagged in light/dark; Arrangement was re-reported during the later Playback audit.
- Compact iPhone 13 mini skipped. Artifacts/diagnostics deployed; cost 0.
- Next: explicit kit surface, initial top viewport audit, and sequential section isolation with bounded drags. Apple audits remain strict.

### Build #117 — standard iPhone 13 (2026-12-11)

- Exact commit `425c0261924d6edefd8252c36c26a74599e27e5e`.
- LoopLabCore 14/14; app unit 27/27.
- Your Loop kit contrast fails light/dark; Arrangement contrast no longer appears.
- Readiness intro heading is partially clipped during explanation audit; `SELECTED KIT` remains visible during later Camera audit.
- Playback heading and Camera section assertions expose body-only/isHittable-based positioning weaknesses.
- Compact skipped after standard failure. Cost 0 credits.
- Next: targeted kit `.primary`, frame-based prior-content isolation and heading+body section positioning.

### Build #120 — standard iPhone 13 (2026-12-11)

- Exact commit `94375baf7c4a1fad5534b0b9b19b920b128096f5`.
- Standard failed on overfitted AX3 geometry plus persistent Your Loop kit audit; compact skipped.
- Readiness intro heading + explanation cannot fit simultaneously in the 721.67 pt content viewport; dark Camera isolation overshot.
- Your Loop kit still failed after `.primary` + direct background; Playback/Camera whole-section assertions also failed.
- Next: restore known-green Your Loop Build #99 and Readiness Build #108 AX3 sequences, then rerun both simulators. No audit suppression.

### Build #123 — standard iPhone 13 (2026-12-11)

- Exact commit `5a28cb24f3087548e6f73ba0c008c204795c12c6`.
- LoopLabCore 14/14.
- Standard Xcode step: one reported UI failure, dark Readiness introduction explanation contrast.
- Failure frame `(24, 184.67, 302.33, 373.33)`; the paragraph already has a direct semantic background.
- Your Loop light/dark screenshots were deployed and no Your Loop assertion appears in the step failure.
- Compact iPhone 13 mini skipped. Artifacts/result bundle/diagnostics deployed. Cost: 0 credits.
- Next: one-line foreground isolation to SwiftUI `.primary`, then full standard + compact rerun.

### Build #126 — standard iPhone 13 (2026-12-11)

- Exact commit `9fa2468122d15c6fc032648084fb9daac82319de`.
- LoopLabCore 14/14; native app unit 27/27.
- Standard UI 20/22.
- Dark failures: `readiness.introductionExplanation`; `yourLoop.arrangementHeading`.
- Readiness `.primary` did not fix the audit.
- Your Loop and shared semantic colors are byte-identical to Build #99's known-green implementation.
- Compact skipped after standard failure. Artifacts/diagnostics deployed; cost 0.
- Next: exact-head rerun, no source/test changes.

### Build #127 — exact-head reproducibility (2026-12-11)

- Exact commit `6db15f38f66c7cb7795aec940e6e16c71f093831`; only docs changed from #126.
- LoopLabCore 14/14; app unit 27/27; standard UI 21/22.
- #126's Readiness explanation + Your Loop Arrangement failures did not reproduce.
- Your Loop light/dark passed.
- Sole failure: `readiness.selectedKitHeading` during the final repeated Readiness audit.
- Compact skipped after standard failure; cost 0.
- Next: one strict screen audit per fresh appearance; no repeated audits after scrolling.

### Build #130 — complete standard + compact pass (2026-12-11)

- Exact commit `3b4d429b341c0f57ce4733c907dd08ea9428b2d0`.
- LoopLabCore 14/14.
- Standard iPhone 13: app unit 27/27; UI 22/22.
- Compact iPhone 13 mini: app unit 27/27; UI 22/22.
- Total 112/112 passed.
- Xcode standard step SUCCESS; compact step SUCCESS; artifact export/deploy SUCCESS.
- Bitrise workflow SUCCESS; credit cost 0.
- This is now the latest complete automated M02 checkpoint, superseding Build #61.
- Remaining gates are manual only: screenshot approval, VoiceOver and physical-iPhone smoke review.

### Dual-device screenshot preservation requirement (2026-12-11)

Build #130 proved both Xcode suites green, but the final screenshot export reads only the most recent `BITRISE_XCRESULT_PATH`. Because compact runs second, the deploy-root named PNGs represent only the final result bundle.

Before product-owner screenshot approval:
- save the standard Xcode result-bundle path immediately after the standard step;
- save the compact result-bundle path immediately after the compact step;
- export attachments from both paths;
- prefix named PNG and manifest artifacts with the device label;
- keep artifacts private;
- do not change app source, UI tests or audit behavior for this artifact-only hardening.

### Build #136 — dual-device artifact workflow GREEN (2026-12-11)

- Exact commit `762653748ba85509281b6ae6170c8c3bcf9ed57b`.
- Stored Bitrise app YAML was synced to the repository workflow before this run.
- Standard result bundle captured successfully after the standard Xcode step.
- Compact result bundle captured successfully after the compact Xcode step.
- Export produced separate device-prefixed private PNGs and separate manifests:
  - `standard-iphone13--...`
  - `compact-iphone13mini--...`
  - `XCUITest-screenshot-manifest--standard-iphone13.json`
  - `XCUITest-screenshot-manifest--compact-iphone13mini.json`
- Full tests also passed: core 14/14; standard 27/27 + 22/22; compact 27/27 + 22/22.
- Build #135 had one transient compact app-termination failure; exact-head Build #136 passed without a launch-helper change.
- Bitrise SUCCESS; cost 0 credits.

### Build #146 — SmartSpectra 3.5 linked regression GREEN (2026-12-11)

- Exact commit `6ed7772ddce598b2ae999a9a1ea0be0966bb5bb6`.
- Stored Bitrise YAML was explicitly synced before the run.
- Package resolution succeeded: `Presage-Security/SmartSpectra-Swift` @ 3.5.0, revision `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d`.
- LoopLabCore 14/14.
- Standard iPhone 13: app unit 30/30; UI 22/22.
- Compact iPhone 13 mini: app unit 30/30; UI 22/22.
- Total 118/118; both Xcode steps SUCCESS.
- Dual-device screenshot export and deploy SUCCESS.
- `LoopLab-Package.resolved` exported as an artifact.
- Cost 0 credits.

The next build uses the committed Xcode-generated lockfile. Since that commit changes only dependency lock/docs and preserves the exact resolved 3.5.0 revision already tested in #146, a device bootstrap build is sufficient before VPS publication; no app/test-source delta is introduced.

### Build #147 — locked device package GREEN (2026-12-11)

- Exact commit `3b51778a2de9f5881913d2007940f952d8c8529b`.
- Uses committed Xcode-generated `LoopLabApp/Package.resolved`.
- SmartSpectra 3.5.0 / revision `92f76ecd9e49ade81d09ba8f5d2d2f2564511a1d` re-resolved successfully.
- ARM64 generic iPhone build, unsigned IPA inspection/package and deploy all succeeded.
- IPA SHA-256 `77b9980c61557de5011437cae67a2dcf1ffd816736ff929bf2cf807c098d520d`.
- Build SUCCESS; cost 0 credits.
- Published through the verified VPS convention as `LoopLab-iOS-Build147-unsigned.ipa`, with public SHA matching CI.


## Stored-config synchronization — 2026-12-12

The Bitrise app had drifted from repository `bitrise.yml`: its stored configuration still auto-triggered `m03_device_bootstrap` for every push on the active M03 branch even though the repository workflow is intended to be manual after a green regression.

- Repository YAML validated with zero errors and zero warnings.
- Stored Bitrise YAML was replaced with the validated repository YAML.
- Re-read verification confirms the stored M03 automatic push trigger is absent.
- Redundant queued device builds #275 and #276 were aborted.
- Release device packaging should now be invoked explicitly only after the source/test gate is green.
