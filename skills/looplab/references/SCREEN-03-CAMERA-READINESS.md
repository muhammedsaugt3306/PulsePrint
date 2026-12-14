# Screen 03 — Camera Consent / Position & Readiness

## Post-physical-feedback setup contract — 2026-12-14

This section supersedes older presentation wording below while preserving the same consent/privacy truth boundary.

- Initial production state is deliberately simple: one concise explanation, `Pulse → Drums`, `Breath → Keys`, **Enable camera sensing**, **How camera data is used**, and **Play without camera**.
- Do **not** show a disabled sensing-only `Start Live Jam` action before readiness. The sensing primary action appears only after real camera framing/validation is ready; touch-only fallback stays available throughout.
- Setup is staged instead of presenting every instruction at once: choose sensing → bounded connection/retry → positioning → ready.
- Connection status must follow `SMARTSPECTRA-RELIABILITY-CONTRACT.md`: three bounded startup attempts, visible attempt number, fatal-vs-transient classification, finite recovery, no endless spinner.
- Valid camera framing and biometric-rate warm-up are separate. The user may enter the sensing jam after real framing validation; pulse/breath may continue warming without blocking audio or touch controls.
- Backgrounding during start/retry/running invalidates sensing ownership and stops the SDK path. Returning to foreground must not silently restart the camera.
- Large Dynamic Type uses a real vertical layout, not fixed-height cards or a footer overlay. The scroll viewport must end above the fixed fallback/action footer.
- Default visual direction remains light blue-and-white; dark appearance stays explicitly testable and selectable, not silently forced by the phone.


### Build #302 — convergence accepted

The concise Camera Setup presentation passed the full standard + compact regression at exact commit 3524227099facdf67bfea94b707a6a839d34086c. Production truth remains Not started / Not connected and the real touch-only path remains available. AX3 light/dark audits passed on both simulator sizes.

## M06 Impeccable convergence update — 2026-12-12

This presentation pass supersedes the exact M02 shell wording below while preserving its truth boundary and state ownership.

- Native navigation title is shortened to **Camera Setup**.
- The page heading is **Set up camera sensing** with the concise explanation **Position your phone before sensing. Nothing starts automatically.**
- Camera purpose is kept in plain language, followed by the explicit real state **Camera is off** and **Permission hasn’t been requested.**
- Positioning guidance keeps three concise icon-led instructions — face/upper chest in frame, keep the phone steady, use even light — without secondary explanatory lines or separator rules. The detailed teaching belongs in Control Guide, not the setup gate.
- Camera and sensing status remain separate and truthful. Production remains **Not started / Not connected**; the sensing Continue action remains disabled until genuine readiness exists.
- The fixed footer no longer uses a decorative top divider. The primary Continue treatment is a restrained 14-pt rounded rectangle; **Play without camera** remains the clear secondary path.
- No callback, route, JamSession identity, ReadinessStore rule, camera lifecycle or SmartSpectra behavior changes in this pass.
- The production-pending screenshot remains a required normal-size visual artifact on standard and compact iPhones; AX3 light/dark audits remain unchanged.

### Preflight record

- Loop Lab: UI-DESIGN-STANDARD.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, M06-SCREEN-BY-SCREEN-PLAN.md, TWXSTARS-UIUX-RULES.md, this screen contract and the current SwiftUI/XCUITest implementation.
- TWXstars: custom_bottom_nav_bar.dart, explore_filter_header_test.dart and flutter-functional-ux-phase4.md; applied only the transferable rules of explicit state, comfortable hit regions, narrow/large-text layout checks, preserved callbacks and deterministic fixtures.
- Apple HIG Buttons was rechecked on 2026-12-12: keep the preferred action visually prominent, preserve at least 44 × 44 pt hit regions, use clear labels and rely on style rather than oversized geometry to establish hierarchy.


## Current M04.4 route addition — 2026-12-12

The M02 history below remains the camera/sensing truth baseline, but Readiness now has one additional **audio-only** path.

- Production camera access remains **Not started** and sensing remains **Not connected**.
- The existing sensing Continue action remains disabled until M03 supplies genuine readiness.
- A separate **Play without camera** action is allowed because M04 local audio is real. It enters `LiveJamMode.touchOnly` without requesting camera permission or starting SmartSpectra.
- The touch-only action does not mutate `ReadinessStore`; it cannot turn integration-pending into ready.
- Touch-only Live Jam must label camera sensing **Off — touch only**.
- The real base groove can play independently of camera readiness. This is not a workaround that weakens M03; it is a separate product mode and physical-audio test path.
- Both bottom actions remain native Buttons with at least 44 pt accessible hit regions. Large Dynamic Type must leave the scroll content reachable above the combined footer.
- Build #279 is the current hardened M04.4 regression gate.


Status: **Build #130 passes Readiness on standard iPhone 13 and compact iPhone 13 mini under the durable one-audit-per-screen contract. The full workflow is 112/112 green. Production remains truthful: camera access Not started, sensing Not connected, Continue disabled outside the DEBUG navigation fixture. Manual screenshot approval, actual VoiceOver and physical-iPhone review remain open.**
Date: 2026-12-11.  
Milestone: M02 — Native iOS foundation.

## User goal

Understand why Loop Lab needs the front camera, know how to position face and upper chest, and see an honest readiness state before Live Jam.

## M02 truth boundary

This screen does **not** implement camera capture or SmartSpectra.

- Production camera state is **Not started**.
- Production sensing state is **Not connected**.
- Production Continue is disabled.
- There is no AVFoundation camera request, preview, scan animation, invented quality score, physiological metric or SmartSpectra initialization in M02.
- NSCameraUsageDescription is not added merely to make a shell appear functional.
- Real permission, camera ownership, SDK authentication, validation and physical-device proof are M03 work.
- A DEBUG-only XCUITest fixture may inject readiness for route testing. The UI must visibly label that state as a test fixture and explicitly state that no camera or SmartSpectra session is running.

## Layout contract

1. Native navigation title: **Camera Consent & Positioning**.
2. Page heading: **Before camera sensing starts**.
3. Plain-language explanation of why the front camera will be used.
4. Explicit statement: **Camera access has not started.**
5. Selected Sound Kit remains visible from the same JamSession.
6. Position guidance:
   - Face and upper chest in frame.
   - Keep the phone steady.
   - Use even light when possible.
7. Current status:
   - Camera access.
   - Sensing readiness.
8. Full-width safe-area-aware Continue action.
9. Content scrolls under large Dynamic Type while the primary action remains in a fixed bottom safe-area inset.
10. Every entry starts at the **Before camera sensing starts** introduction; the Readiness scroll position must not inherit the previous Sound Kit screen's offset.
11. The introduction heading must be fully inside the scroll viewport at AX3 before the accessibility audit runs.

## State ownership

- JamSessionStore remains the only owner of current jam identity and selected kit.
- ReadinessStore owns only the M02 presentation readiness state; it does not own a camera or SDK.
- AppCoordinator owns navigation and accepts Continue only for the current session, while the readiness route is topmost and readiness is eligible.
- Production initializes ReadinessStore with integration-pending.
- The only ready-fixture injection path is DEBUG UITestDependencies.
- Repeated Continue cannot append duplicate Live Jam routes.
- A stale readiness route cannot advance another session.

## Production state

Camera access: **Not started**.  
Sensing readiness: **Not connected**.

The screen explains that sensing is not connected in this build. Continue is disabled. This is intentionally incomplete rather than simulated.

## DEBUG test-only state

LOOPLAB_UI_TEST_MODE=readiness-ready injects the explicit ready fixture.

The screen must display:

**UI TEST FIXTURE — readiness is injected only for navigation testing. No camera or SmartSpectra session is running.**

Continue becomes enabled only so XCUITest can prove the same-session route into the Live Jam shell. The destination remains a truthful M02 placeholder and must not show fake audio, signals or playhead activity.

## Accessibility

- System text styles and Dynamic Type.
- Semantic system foreground/background colours; the inner scroll-content stack, ScrollView, root container and fixed footer use explicit system-background surfaces. The introduction heading, explanatory paragraph (`readiness.introductionExplanation`) and section labels also use local system-background surfaces matching the page; these are not cards or decorative panels.
- Native Button for Continue with at least a 44 × 44 pt accessible region.
- Fixed bottom action must not obscure scroll content.
- Headings expose header traits.
- Apple accessibility audit must pass on standard iPhone 13 and compact iPhone 13 mini, including AX3. Keep the audit and contrast thresholds unchanged.

## Acceptance tests

### Unit

- Production readiness cannot advance to Live Jam.
- Explicit DEBUG-ready state can advance the current session once.
- Repeated or stale route actions are rejected by route/session guards.
- Normal UI-test mode maps to integration-pending.
- readiness-ready maps only to the explicit ready fixture.

### UI

- Sound Kit Continue opens Camera Consent & Positioning with the same selected kit.
- Production screen shows camera not started, sensing not connected and disabled Continue.
- Production screen never displays the UI-test fixture notice.
- DEBUG ready fixture is visibly labeled and can navigate to the truthful Live Jam shell.
- AX3 layout keeps the bottom action measurable and content scrollable.
- The introduction heading is fully inside the scroll viewport on entry at AX3. The explanation remains reachable through normal scrolling and receives its own light/dark accessibility audit when visible.
- Apple accessibility audit passes on standard and compact simulators.
- Screenshots are exported for production pending and AX3 states.

## Explicitly out of scope

- iOS camera permission prompt.
- AVFoundation session ownership.
- SmartSpectra authentication, validation or live measurements.
- Camera preview.
- Real ready/not-ready detection.
- Lighting/face/chest validation.
- Permission-denied Settings recovery.
- Background/interruption camera teardown.
- Live audio, signals, playhead or musical output.

Those are introduced only when their real owners exist in M03/M04.


## Build #54 — automated acceptance (2026-12-10)

- [x] Production remains integration-pending: no camera permission request, AVFoundation session or SmartSpectra initialization.
- [x] Production Continue remains disabled; only the visibly labelled DEBUG fixture can enter the Live Jam shell.
- [x] Same-session selected-kit continuity and duplicate/stale route guards pass.
- [x] Standard iPhone 13: 20/20 app unit tests and 13/13 UI tests passed.
- [x] Compact iPhone 13 mini: 20/20 app unit tests and 13/13 UI tests passed.
- [x] Apple accessibility audit at AX3 passed on both simulators.
- [x] Production-pending and AX3 screenshots were exported; artifact deployment succeeded.
- [ ] User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/87189d1b-d78a-4cdd-9a62-bf2bc357c397.


## Build #57 — Live Jam contrast fix and Readiness follow-up

- [x] All 21 app unit tests passed on the standard iPhone simulator.
- [x] The new Live Jam AX3 accessibility audit passed after its integration-pending explanation was switched to semantic primary text.
- [x] The standard iPhone run then identified a separate AX3 contrast issue on the small-caps “WHY THE CAMERA” section heading.
- [x] The Readiness section headings now use full semantic primary text colour and an explicit vertical sizing policy; the audit remains enabled.
- [ ] Rerun the full standard and compact suites. The compact run was skipped after the standard failure.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/72f93284-88c3-4d6a-8928-b1143502eef8.


## Build #58 — standard simulator follow-up

- [x] All 21 native app unit tests passed.
- [x] Readiness production-pending and ready-fixture navigation tests passed.
- [x] Readiness AX3 accessibility audit passed on standard iPhone 13 after section-label contrast correction.
- [x] Sound Kit accessibility audit and navigation tests passed on standard iPhone 13.
- [ ] Compact iPhone 13 mini verification was skipped because the overall standard suite stopped on the separate Live Jam AX3 paragraph contrast failure.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/477fdc9e-f5de-4015-9a11-5cb5fb0ccfc7.


## Build #59 — repeated AX3 contrast finding

- [x] 21/21 native app unit tests passed.
- [x] Live Jam AX3 audit passed on standard iPhone 13 after the paragraph switched to explicit dynamic Color(uiColor: .label).
- [x] Home and populated-library checks passed.
- [ ] The Readiness AX3 audit again flagged the “WHY THE CAMERA” section heading; the prior hierarchical .primary treatment was not sufficiently stable across runs.
- [x] Aborted the remaining standard UI cases after the known failure to conserve CI time; compact verification did not run.
- [x] Updated Readiness section labels to explicit dynamic Color(uiColor: .label), matching the successful Live Jam treatment.
- [ ] Full standard and compact verification pending.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/9ba545cd-dc90-46b3-a131-761fd153c0f6.


## Build #60 — Readiness verification status

- [x] All 21 native app unit tests passed.
- [x] The standard run was stopped at the earlier Live Jam AX3 failure, before the Readiness AX3 case ran.
- [ ] The explicit semantic label colour on Readiness section headings remains unverified in this build; the next complete standard + compact run must cover it.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/f412d79a-d9e1-4d06-bb51-d0bd9b53bbda.

## Build #61 — Readiness regression passed

- [x] Production remains integration-pending; no camera permission, AVFoundation session or SmartSpectra initialization occurs in M02.
- [x] Production Continue remains disabled; only the visibly labelled DEBUG fixture exercises the route.
- [x] Same-session kit continuity and Live Jam route guards passed.
- [x] Readiness AX3 audit and Dynamic Type checks passed on both simulator sizes.
- [x] Production-pending, fixture and AX3 screenshots were exported.
- [ ] User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

Build report: [Bitrise Build #61](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).


## Build #83 — Live Jam passes; Readiness heading regression remains

- [x] LoopLabCore: 14/14 passed.
- [x] Native app unit tests: 27/27 passed.
- [x] Live Jam AX3 audit passed in 26.412 seconds after the explicit semantic title foreground was added.
- [ ] Readiness AX3 audit failed on the “WHY THE CAMERA” section heading at frame (24.0, 740.7, 209.3, 102.3).
- [x] Standard iPhone 13 UI suite: 13/14 passed; the Readiness contrast finding was the only reported failure.
- [ ] Compact iPhone 13 mini suite was skipped after the standard failure.
- [x] Screenshot export, XCUITest result bundle, diagnostics and artifact deployment succeeded; Bitrise credit cost was 0.
- [x] Source comparison found the Readiness inner scroll-content VStack lacked the explicit system-background surface now present in Live Jam. Commit `ffe4e7c` added that surface without changing text, spacing, footer geometry or test thresholds; Build #85 confirmed the Readiness AX3 audit passes.
- [ ] Rerun the full standard and compact suites before closing Screen 03 or M02.


## Build #85 — Readiness AX3 audit passes

- [x] LoopLabCore: 14/14 passed.
- [x] Native app unit tests: 27/27 passed.
- [x] Readiness AX3 audit passed after the inner content stack received its own semantic system-background surface.
- [x] Readiness production-state and DEBUG-fixture navigation tests passed; footer geometry assertion remains enabled.
- [ ] The standard UI suite's only failure was the separate Live Jam title contrast audit; compact iPhone 13 mini was skipped.
- [x] Screenshot export, diagnostics and XCUITest result-bundle deployment succeeded; Bitrise credit cost was 0.
- [ ] Screen 03 still needs compact-device verification after the Live Jam standard gate is closed.


## Build #86 — Readiness AX3 reconfirmed

- [x] LoopLabCore 14/14 and native app unit tests 27/27 passed.
- [x] Readiness AX3 passed again on standard iPhone 13.
- [x] Readiness production-state and DEBUG-fixture navigation tests passed.
- [ ] The standard UI suite's only failure was the separate Live Jam title contrast audit; compact iPhone 13 mini did not run.
- [ ] Xcode test worker stopped emitting output after UI results and was aborted; no Build #86 screenshot/result bundle deployment was completed.
- [ ] Screen 03 still needs compact-device verification after the full M02 standard/compact workflow is green.


## Build #87 — Readiness AX3 passed again

- [x] LoopLabCore 14/14 and native app unit tests 27/27 passed.
- [x] Readiness AX3 passed on standard iPhone 13.
- [x] Readiness production-state and DEBUG-fixture navigation checks passed.
- [ ] The standard UI suite's only failure was the Live Jam title contrast audit; compact iPhone 13 mini did not run.
- [ ] All 14 UI test methods emitted results, but the Xcode worker did not finalize; it was aborted. No final artifact deployment was completed.
- [ ] Screen 03 still needs compact-device verification as part of the full M02 gate.


## Build #97 — Readiness cross-device verification

- [x] AX3 accessibility audit passed in light appearance on standard iPhone 13 and compact iPhone 13 mini.
- [x] AX3 accessibility audit passed in dark appearance on standard iPhone 13 and compact iPhone 13 mini.
- [x] Initial, camera-explanation, positioning-guidance and current-status viewports were explicitly audited.
- [x] Production state remains honest: no camera/SmartSpectra integration is claimed and Continue remains disabled.
- [ ] Full M02 remains blocked by Live Jam and Your Loop compact heading contrast findings.
- [ ] Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.


## Build #99 — compact Readiness viewport finding

- Standard iPhone 13 Readiness AX3 light/dark: passed.
- Compact iPhone 13 mini Readiness AX3 light/dark: failed on the first heading, “Before camera sensing starts”.
- Both failures report the same frame: (24, -141, 217.33, 281.67). This is a viewport-position issue, not an appearance-specific colour difference.
- The UI test first scrolls Sound Kit to bring the kit option above the fixed Continue footer, then navigates to Readiness. The identical negative heading frame suggests the destination scroll view is not being reset to its own top position.
- Build #100: wrap Readiness in ScrollViewReader, assign a named introduction anchor, reset to that anchor on appearance, use an explicit semantic label foreground and assert that the heading is fully inside the viewport before auditing.
- Preserve the production truth boundary: camera/sensing remains not started, and Continue remains disabled.



## Build #101 — compact positioning-viewport finding (2026-12-11)

- LoopLabCore: 14/14; native app unit tests: 27/27 on both simulator sizes.
- Standard iPhone 13 UI suite: 22/22. Readiness AX3 light/dark passed.
- Compact iPhone 13 mini UI suite: 20/22. The only failures are Readiness AX3 light/dark after scrolling to the positioning section.
- The entry test proves the introduction heading is fully visible when Readiness opens. The later audit reports the same heading partly clipped at (24, -141, 217.33, 281.67). This is no longer explained by the previous Sound Kit scroll offset alone.
- Your Loop and Live Jam AX3 light/dark audits pass on both simulator sizes. Production Readiness remains camera Not started, sensing Not connected and Continue disabled.
- Next: apply the local semantic system-background surface to the introduction heading and section labels, capture the positioning viewport and rerun the complete workflow. Keep the audit strict.

## Build #102 — exact-head verification (2026-12-11)

- LoopLabCore 14/14; native app unit tests 27/27.
- Standard iPhone 13 UI suite 21/22. The single failure was an XCUITest app-termination error during fresh launch, not a Readiness contrast finding.
- Compact iPhone 13 mini was skipped. Bitrise cost: 0 credits.
- The source remained unchanged for this exact-head rerun.

## Build #103 — introduction explanation contrast finding (2026-12-11)

- LoopLabCore 14/14.
- Standard iPhone 13 UI suite 21/22. Readiness light AX3 passed; Readiness dark AX3 failed contrast on the introduction explanation: “Understand what the camera is for, then position yourself for a stable jam.”
- The other 21 UI test methods passed. Compact iPhone 13 mini was skipped after the standard failure.
- The Xcode log compiled the app unit-test target but did not show its tests executing; no app-unit pass is claimed for this run. Bitrise cost: 0 credits.
- Source review: the explanation uses the dynamic semantic label colour but lacks its own local system-background surface, unlike the adjacent heading and section labels. Next patch adds the matching dynamic background plus `readiness.introductionExplanation`, and the AX3 light/dark tests assert the paragraph is fully visible before auditing. No audit finding is suppressed.

## Build #105 — AX3 viewport test finding (2026-12-11)

- Candidate commit `33f26862a115922e6ab0e9ceca14afc904adae08` passed LoopLabCore 14/14 and app unit tests 27/27.
- Standard iPhone 13 UI was 20/22. The only two failures were the new explanation full-viewport assertions in Readiness AX3 light/dark; both occurred before the Apple accessibility audit.
- This does not establish a contrast failure. The assertion was stronger than the screen contract: at AX3, the introduction heading must be visible on entry, while explanatory content is allowed to extend below the initial viewport and be reached through scrolling.
- Keep the semantic system-background surface and identifier on the explanation. Correct the tests to verify the heading at entry, then scroll until the explanation is visible and run a separate strict audit. Do not weaken or skip Apple's audit.
- Compact iPhone 13 mini was skipped. Bitrise cost: 0 credits.

## Build #108 — standard Readiness verification (2026-12-11)

- The exact-node AX3 viewport correction is verified on standard iPhone 13.
- `testReadinessPassesAccessibilityAuditAtAX3`: passed.
- `testReadinessPassesAccessibilityAuditAtAX3InDarkAppearance`: passed.
- Core 14/14 and app unit 27/27 passed.
- Compact Readiness verification did not run because the standard suite later failed in Your Loop; cross-device acceptance remains open.

## Build #114 — dark sequential-audit isolation finding (2026-12-11)

- Core 14/14 and app unit 27/27 passed.
- Light Readiness AX3 passed.
- In dark appearance, the introduction explanation passed the dedicated audit at line 652, then was reported again at the later Camera audit (line 663) while still hittable at frame `(24, 184.67, 302.33, 373.33)`.
- No contrast threshold is changed. Next test correction moves Camera into an isolated viewport where the already-verified introduction explanation is no longer hittable before the Camera audit.
- Compact simulator was skipped after the standard suite failed elsewhere. Build cost: 0 credits.

## Build #117 — prior-content isolation finding (2026-12-11)

- Exact commit: `425c0261924d6edefd8252c36c26a74599e27e5e`.
- LoopLabCore 14/14 and native app unit tests 27/27 passed.
- Readiness light/dark both re-report the introduction heading during the dedicated explanation audit because the heading is partially clipped at y=-109 rather than fully outside the viewport.
- Light Readiness later re-reports `SELECTED KIT` while Camera is being audited.
- Next test contract: intro explanation must be fully visible while the intro heading is fully outside the viewport; Camera must be audited only after intro heading, intro explanation, selected-kit heading and selected-kit value are fully outside the viewport.
- Add a stable identifier to the selected-kit heading. Keep all Apple audits and production truth boundaries unchanged.

## Build #120 — restore the proven Readiness audit sequence (2026-12-11)

- Exact commit `94375baf7c4a1fad5534b0b9b19b920b128096f5`.
- The newer whole-section helper requires the intro heading and explanation to fit together; their combined geometry exceeds the AX3 Readiness content viewport, so the assertion is impossible by design.
- Dark Camera isolation also overshoots the Camera heading to y=-241.
- Build #108 already passed both standard Readiness AX3 light/dark using the same production screen with a simpler strict audit sequence.
- Next: restore only `testReadinessPassesAccessibilityAuditAtAX3` and its dark counterpart from Build #108. Keep `performAccessibilityAudit`, entry-heading verification and all production truth boundaries unchanged.

## Build #123 — one remaining dark Readiness contrast node (2026-12-11)

- Exact commit: `5a28cb24f3087548e6f73ba0c008c204795c12c6`.
- LoopLabCore 14/14 passed.
- Standard iPhone 13 Xcode step reports one failure: `testReadinessPassesAccessibilityAuditAtAX3InDarkAppearance` on `readiness.introductionExplanation`.
- Failing frame: `(24, 184.67, 302.33, 373.33)`. The node is visible and has its own explicit system-background surface.
- Restored Your Loop light/dark screenshots were produced and no Your Loop failure appears in the Xcode step error; the rollback removed the recent Your Loop regressions.
- Proven analogue: commit `e0c7c68` changed only `liveJam.title` from the UIKit semantic-label bridge to SwiftUI `.primary`; subsequent Live Jam AX3 verification passed.
- Next: change only the Readiness explanation foreground to `.primary`; keep copy, font, background, identifier, layout and Apple audit unchanged.

## Build #126 — `.primary` did not resolve dark Readiness (2026-12-11)

- Exact commit `9fa2468122d15c6fc032648084fb9daac82319de`.
- LoopLabCore 14/14; native app unit tests 27/27.
- Standard UI: 20/22.
- Dark Readiness still fails on `readiness.introductionExplanation` at `(24, 184.67, 302.33, 373.33)` even after native SwiftUI `.primary`.
- Therefore `.primary` is not accepted as a proven Readiness fix by this build alone.
- The same run also reports dark Your Loop `ARRANGEMENT`, even though that screen source and shared color helper are identical to the known-green Build #99 checkpoint.
- Next: exact-head rerun before another production style change; keep the audit strict.

## Build #127 — repeated-audit nondeterminism confirmed (2026-12-11)

- Exact commit `6db15f38f66c7cb7795aec940e6e16c71f093831`; app/test source is identical to Build #126.
- Core 14/14; app unit 27/27; standard UI 21/22.
- Build #126 failures (`readiness.introductionExplanation`, `yourLoop.arrangementHeading`) both disappeared without source changes.
- Your Loop light/dark both passed.
- The only failure moved to `readiness.selectedKitHeading` (“SELECTED KIT”) at line 648, the final repeated Readiness audit after several earlier audits in the same launch.
- This is sufficient evidence to stop production color patching. Use one strict audit per screen/appearance and keep later scroll sections as geometry/reachability assertions unless a fresh-launch audit specifically targets them.
- Revert the unproven Readiness `.primary` experiment to the prior semantic label style.

## Build #130 — Readiness automated gate green

- [x] Standard + compact Readiness coverage passes.
- [x] Strict screen-level Apple accessibility audits pass in light/dark; later AX3 sections remain covered by scroll/reachability/layout assertions.
- [x] The moving-node repeated-audit failures from #126–127 are eliminated without suppressing a visible audit issue.
- [ ] Production camera/SmartSpectra remains M03 work.
- [ ] Manual screenshot, VoiceOver and physical-iPhone review remain open.


## M04.4 Readiness layout adjustment — Build #280 follow-up

Adding **Play without camera** correctly preserved the sensing gate, but it made the fixed footer taller. At AX3, the previous `largeTitle` introduction consumed too much of the remaining scroll viewport and left the explanation partly intersecting the footer boundary during Apple's screen audit.

The production correction is intentionally small:

- introduction heading uses native `title2` instead of an oversized `largeTitle`;
- top-level content spacing is 24 pt instead of 30 pt;
- heading-to-explanation spacing is 8 pt instead of 12 pt;
- **Play without camera** keeps a robust 48 pt minimum hit height.

Copy, navigation, camera truth, disabled sensing Continue behavior and Apple audit thresholds remain unchanged.
