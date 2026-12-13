# Screen 01 — Home / My Loops

## M07.4 local library ownership — accepted automated gate

When saved loops exist, the Your loops heading gains one native 44 pt Library options control using ellipsis.circle. It opens a native destructive confirmation dialog for **Delete all loops**; Cancel preserves the library, durable success refreshes the same HomeViewModel into the honest empty state, and failure keeps rows visible with retryable copy. No trash icon is repeated on each row and no permanent red Clear button competes with New Jam.

Detailed contract: [M07-4-DELETE-OWNERSHIP.md](M07-4-DELETE-OWNERSHIP.md).

Status: **Home functional/state gate remains green. The blue-and-white prototype is implemented. Build #216 found two remaining Home library-text contrast findings after the introductory-copy fix; the seven Home secondary-label uses have now been changed to semantic primary text. Full standard/compact retest is pending. Physical-device visual review remains open.**
Depends on: M02 app shell, navigation coordinator and local-library interface.
Working visual reference: [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](FACEBOOK-INSPIRED-VISUAL-DIRECTION.md). Screen plan: [M06-SCREEN-BY-SCREEN-PLAN.md](M06-SCREEN-BY-SCREEN-PLAN.md).

## User job

When the app opens, a person should immediately understand two things:
1. They can start making a new musical loop.
2. Any loops they have already created are here and can be reopened.

Home is a creative starting point, not a dashboard, health summary or marketing landing page.

## Historical M02 structural layout (visual styling superseded)

Portrait, one-column, scrollable content. No permanent bottom tab bar.

    ┌────────────────────────────────┐
    │ LOOP LAB                 [gear] │
    │                                │
    │ Make a new loop                │
    │ Start with a sound kit, then   │
    │ shape the groove as it plays.  │
    │                                │
    │ [ +  NEW JAM ]                 │
    │                                │
    │ YOUR LOOPS                     │
    │                                │
    │ [cover]  Loop title            │
    │          Afro Groove · 0:20    │
    │          Created date       ›  │
    │                                │
    │ [cover]  Another loop          │
    │          Afro Groove · 0:20    │
    │          Created date       ›  │
    │                                │
    │ Learn the controls             │
    └────────────────────────────────┘

The drawing above is a historical structural wireframe. Current colour, typography, spacing, surfaces, button and motion rules are defined in FACEBOOK-INSPIRED-VISUAL-DIRECTION.md.

## Content rules

- Product name: Loop Lab.
- Primary action label: New Jam.
- Supporting copy should explain the next step in plain language, not advertise AI.
- Section label: Your Loops.
- Each loop row may show only metadata actually stored: real cover, title, kit, duration and created date.
- Do not show fabricated demo loops, random cover art, fake play counts, fake popularity, health data, signal graphs or a decorative waveform.
- A saved loop should be recognisable as a playable creation, not a media-feed post.
- A small Learn the controls link opens Control Guide. Settings is a quiet top-bar action.

## States

### First launch / empty library

Keep New Jam available. Replace the loop rows with a short empty message such as:

"Your first loop will live here."

Do not add an illustration until the visual reference is understood. Do not show an empty placeholder card pretending to be a saved loop.

### Populated library

Show recent real saved loops in newest-first order. Tapping a row opens that exact LoopID in Your Loop. The list is local-first and should render without Presage authentication or network access.

### Initial local load

If there is no immediately available local snapshot, show a restrained loading state in the Your Loops section only. Keep the New Jam action usable if dependencies are ready.

### Local read failure

Keep New Jam usable. Show a concise message and a Retry action for the library section. Do not erase any previously loaded snapshot because a refresh/read failed.

### Returning from another page

Preserve the Home scroll position and list state. Returning from Sound Kit, Control Guide or Settings must not recreate Home or issue an unnecessary reload.

## Interactions

| Element | Action | Result |
|---|---|---|
| New Jam | Tap | Create one new JamSessionID and push Sound Kit |
| Saved loop row | Tap | Push Your Loop with its LoopID; do not start camera |
| Settings | Tap | Open Settings & Privacy |
| Learn the controls | Tap | Open Control Guide |
| Retry | Tap | Retry only the local library read; preserve visible content |

No search, sort, remote refresh, profile, account, notification, or social actions are in scope for this screen.

## State and ownership

- Home view is presentation only.
- LoopLibraryRepository is the source of truth for saved-loop summaries.
- Home presentation model owns loading/error display state and the last rendered list snapshot.
- App navigation coordinator owns the route path.
- JamSessionStore creates the current session on New Jam; the view must not create a second session in a separate callback.
- Saved loop navigation carries a lightweight LoopID, not the full mutable loop object.
- CaptureSessionOwner must not be started from Home or when a saved loop is opened.
- No network request is required to render the local library.

## M02 versus later work

**M02:**
- Build Home as the native root screen.
- Wire New Jam, Settings, Control Guide and saved-loop navigation.
- Support real empty/populated/error states through injected repository contracts.
- Keep local state and scroll position stable when navigating away and back.
- Add UI tests with controlled in-memory fixtures.

**M07:**
- Persist completed audio, cover artwork and versioned loop metadata.
- Populate the library with real saved creations.
- Add real replay, remix, delete and share behaviour.
- Test file corruption, missing audio, save failure and migration/recovery.

Do not claim a save or playback feature exists in M02 merely because the route can be tested with fixtures.

## Acceptance tests

- [ ] First launch shows the empty-library state and a working New Jam action.
- [ ] New Jam creates exactly one session and opens Sound Kit.
- [ ] Rapid repeated taps do not create duplicate sessions or duplicate route pushes.
- [ ] A real saved item opens the matching LoopID.
- [ ] Opening a saved loop does not request camera permission or start SmartSpectra.
- [ ] Settings opens and Back returns to the same Home state.
- [ ] Control Guide opens and closes without resetting Home.
- [ ] A library read failure preserves the last known content and exposes Retry.
- [ ] A retry affects only the library read and does not reset navigation/session state.
- [ ] Returning to Home preserves scroll position and does not trigger an unnecessary reload.
- [ ] VoiceOver announces the primary action, loop rows and settings action meaningfully.
- [ ] Dynamic Type and narrow iPhone layouts do not clip titles or hide the primary action.
- [ ] All actionable touch targets meet iOS accessibility expectations.
- [ ] No fake content, sensor state, audio playback or decorative data appears.

## Screen review record

To be completed after implementation:
- Loop Lab references inspected:
- TWXstars sources/docs/tests inspected:
- Apple HIG/SwiftUI references inspected:
- Existing behaviour preserved:
- Tests run and results:
- Simulator/iPhone review:
- Accessibility review:
- Performance observations:
- Remaining defects:
- Commit SHA:


## Implementation and review record — 2026-12-10

### References inspected before implementation

- Loop Lab project skill, M02 milestone, M02 UI shell plan, screen architecture, UI design standard, visual-reference protocol and UI/UX quality gate.
- TWXstars phases 1–5, including the Home screen, home-tab navigation helper, animated indexed stack, functional navigation tests, loading/recovery tests and discovery widget accessibility tests.
- Apple Human Interface Guidelines for layout, typography and buttons; SwiftUI NavigationStack and navigation-state guidance.

TWXstars was used for engineering lessons about navigation ownership, state continuity, stale work, error recovery and accessibility. No Flutter source or TWXstars visual styling was copied.

### Initial implementation

- Native SwiftUI Home view and HomeViewModel are in LoopLabApp/Sources/Features/Home/.
- The view reads from an injected LoopLibraryRepository; the current production implementation returns an empty list rather than invented sample loops.
- New Jam creates one JamSession and routes to Sound Kit. Repeated activation while that route is already active is ignored.
- Saved-loop navigation carries only a LoopID into SavedLoopDestinationView and does not create a jam session or start camera capture.
- Settings and Control Guide have temporary route shells so their Home actions can be exercised; they are not complete pages.
- Bitrise build #26 passed 14 core + 12 app unit + 4 Home UI tests (30/30). Populated saved-loop selection and retry recovery both pass. The full workflow and screenshot artifact publishing succeeded.

### Design constraints applied

- The M02 grayscale presentation is historical scaffolding; it is no longer the visual target.
- The current working visual direction is the Facebook-inspired blue-and-white system in FACEBOOK-INSPIRED-VISUAL-DIRECTION.md.
- Use native system typography, SF Symbols, semantic surfaces, and at least 44 × 44 pt hit targets.
- No fake saved loops, fabricated artwork, decorative waveforms, signal charts, gradients or floating dashboard cards.
- Final screen approval follows review of the real native prototype; the direction is not considered fully approved until the user reviews the build.

### Current gate

Build #37 verifies XcodeGen generation and compilation, 14/14 LoopLabCore tests, 12/12 app unit tests and 5/5 Home UI tests on both iPhone 13 and iPhone 13 mini (375 pt logical width). AX3, 44-point hit targets, exact accessibility labels, retry recovery, populated saved-loop navigation and Settings/Control Guide return navigation all pass on both simulators. The automated compact-width gate is closed. Screen 01 remains open for user screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review. Do not begin Sound Kit or final visual styling until those reviews are recorded.


## Build #23 diagnosis — Bitrise (2026-12-10)

- LoopLabCore: 14/14 tests passed.
- Native app unit tests: 12/12 passed.
- Four Home UI tests executed; the run ended with seven assertions failing.
- The DEBUG-only diagnostic marker proved the app received the intended `empty`, `populated` and `retry` fixture modes. The populated fixture repository contained one loop, and the retry repository moved from its intended first-read error to one loaded loop after Retry.
- The fixture-selection hypothesis is closed. The remaining failure is in the UI accessibility contract: the test could not discover the saved-loop row through `app.buttons`. Inspection found an unnecessary `.accessibilityElement(children: .ignore)` override on the SwiftUI Button. That override and temporary DEBUG diagnostics have now been removed so native Button semantics are preserved.
- The earlier fixture-mode assertion compared against an obsolete diagnostic string; it has been removed. UI tests now assert actual empty/error/populated states and that saved-loop rows are hittable native buttons.
- Build #23 cost: 0 Bitrise credits.

The Home gate remains open until the next run passes all focused UI tests and screenshots, Dynamic Type, VoiceOver, narrow-layout and physical-device checks are reviewed.


## Latest verification — Bitrise build #24 (2026-12-10)

- LoopLabCore: 14/14 passed.
- Native app unit tests: 12/12 passed.
- Home UI tests: 4/4 passed, including empty/New Jam, retry recovery, populated saved-loop opening and Settings/Control Guide navigation.
- Total: 30/30 automated tests passed.
- The saved-loop accessibility fix worked: the populated row was discovered as a native button, was hittable and opened the selected LoopID. Retry recovery also rendered the recovered row.
- Xcode Test step succeeded. The overall Bitrise workflow reported an error only because the follow-up diagnostics script used malformed `find -exec` quoting. That exporter is being repaired separately; the .xcresult and test log were still uploaded.
- Build cost: 0 Bitrise credits.

Screen 01 automated tests are green. Keep the screen gate open for visual screenshot inspection, Dynamic Type, VoiceOver, narrow-device layout and physical-iPhone review.


## Latest verification — Bitrise build #25 (2026-12-10)

- Complete workflow status: success.
- LoopLabCore: 14/14 passed; native app unit tests: 12/12 passed; Home UI tests: 4/4 passed (30/30 total).
- The populated fixture row was discovered as a native button, was hittable, and opened the exact selected LoopID. Retry recovery rendered the recovered saved-loop row. Settings and Control Guide navigation also passed.
- The diagnostics step exported four simulator screenshots: Home empty, library error, library recovered and populated library. The .xcresult and test log were uploaded to Bitrise. The next small CI change copies the named PNGs to the artifact root so each can be opened individually for visual review.
- Every Bitrise step succeeded; build cost: 0 credits.

Automated acceptance is green. Screen 01 remains open for visual screenshot inspection, narrow-layout, Dynamic Type, VoiceOver and physical-iPhone review before Sound Kit work starts.


## Build #26 — screenshot artifacts and reference audit (2026-12-10)

- Full Bitrise workflow succeeded: 14 core + 12 app unit + 4 Home UI tests (30/30); 0 credits.
- Four named PNGs are now standalone, private Bitrise artifacts. They are team-login-only:
  - [Home empty](https://app.bitrise.io/artifact/2e12b0a7317c42a1/download)
  - [Home library error](https://app.bitrise.io/artifact/d59aa0841c1a80b7/download)
  - [Home library recovered](https://app.bitrise.io/artifact/28f930cb7dd26877/download)
  - [Home populated](https://app.bitrise.io/artifact/c7d62a6692cc20ce/download)
- Apple HIG review: Layout guidance calls for adaptation to display size, safe areas and text-size changes; Typography uses system text styles and supports larger accessibility categories; Accessibility guidance recommends support for at least 200% text enlargement; Buttons guidance sets a minimum 44 × 44 pt hit region and recommends one or two prominent actions per view.
- The Home implementation uses system text styles, system colours, a single prominent New Jam action, a 44 × 44 pt Settings control, and scrollable one-column content. The UI tests now add explicit hit-target and AX3 checks.
- TWXstars engineering review confirmed the transferable pattern: preserve the same presentation model across navigation and avoid reloading when returning Home. Loop Lab's coordinator owns one HomeViewModel; loadIfNeeded is one-shot, and request-generation tests protect against stale results. No TWXstars visual styling was copied.
- The user has selected a Facebook-inspired blue-and-white working direction. The Home implementation is the first bounded visual prototype; the remaining screen-level approval gate is the user's review of the real build.

### Build #27 accessibility checks

- [ ] AX3 Dynamic Type keeps Home title within the screen and primary controls usable.
- [ ] Settings, New Jam, Retry, Control Guide and saved-loop rows expose hit regions at least 44 × 44 pt.
- [ ] The additional accessibility screenshot is exported as a standalone artifact.

The Home visual gate remains open until screenshots are reviewed, VoiceOver is checked, a narrow simulator/device is checked and a physical-iPhone review is recorded.


## Build #27 accessibility finding and fix — 2026-12-10

- Build #27 introduced the AX3 Dynamic Type UI test and minimum 44 × 44 pt hit-target assertions.
- The first real accessibility defect was found in the empty-library error state: the bordered `Try again` button exposed a 34.3 pt-high hit region, below the 44 pt minimum.
- The test was kept intact. Both empty-state and populated-library refresh Retry actions now use one shared SwiftUI helper that sets a minimum 44 pt height and a rectangular content hit shape, while preserving regular/compact control sizing.
- Build #28 was an intentionally aborted duplicate run of the same failing commit; it did not execute Xcode tests and cost 0 credits.
- Next: Build #29 must pass the AX3 test and every Retry/Settings/New Jam/loop-row/Control Guide hit-target assertion. The screen gate stays open until screenshot, VoiceOver, narrow-device and physical-iPhone review are complete.


## Build #29 — AX3 and touch-target checks passed (2026-12-10)

- Complete Bitrise workflow: success; 0 credits.
- LoopLabCore: 14 tests; native app unit tests: 12; Home UI tests: 5 (31 total).
- The new AX3 Dynamic Type UI test passed. It verified the enlarged Home heading remains within the window, Settings and New Jam remain hittable, the saved-loop row and Control Guide remain reachable after scrolling, and tested controls retain at least 44 × 44 pt hit regions.
- Build #27 had found the empty-library Retry button at 34.3 pt high. Both Retry variants now use a shared helper with a 44 pt minimum height and rectangular content hit shape. The original assertion was retained and passed in Build #29.
- Five screenshot attachments were exported and published as standalone private artifacts: empty Home, populated Home, library error, recovered library and AX3 Home.
- Screenshot files are private to the Bitrise workspace. The assistant cannot fetch the private image bytes through the workspace's current plan, so visual approval still requires the user to open the artifacts or provide the screenshots in chat.
- Build #28 was aborted before Xcode tests as a duplicate run of the same failing commit; no credits used.

### Build #29 screenshot artifacts

- [Home — empty library](https://app.bitrise.io/artifact/cd82bbe195d1013b/download)
- [Home — populated library](https://app.bitrise.io/artifact/dae5c9e794043b78/download)
- [Home — library error](https://app.bitrise.io/artifact/a57adf84a0c5d2e8/download)
- [Home — recovered library](https://app.bitrise.io/artifact/30aa936c993da93b/download)
- [Home — AX3 accessibility text size](https://app.bitrise.io/artifact/8878ec984242b04c/download)

The remaining Home gate is visual review, narrow-device layout, actual VoiceOver navigation and physical-iPhone review. Sound Kit implementation remains blocked until the user reviews the real Home screen and this gate is closed.


## VoiceOver semantics hardening — 2026-12-10

- Settings, New Jam, Retry and Control Guide now have explicit accessibility labels/hints; decorative arrow/chevron symbols are hidden from the accessibility tree.
- UI tests assert exact New Jam and Control Guide labels and verify Settings/Control Guide navigation returns to the Home screen.
- These checks validate accessibility metadata and route behaviour, not a complete VoiceOver spoken-navigation session. Actual VoiceOver focus order still requires review on an iPhone.


## Build #33 — Home accessibility semantics verified (2026-12-10)

- Complete Bitrise workflow: success; credit cost: 0.
- LoopLabCore: 14/14; native app unit tests: 12/12; Home UI tests: 5/5 (31/31 total).
- All five Home UI tests passed: empty/New Jam, AX3 Dynamic Type, Retry recovery, populated saved-loop opening, and Settings/Control Guide navigation with return to Home.
- Exact New Jam and Control Guide accessibility labels passed. Explicit hints were added for Settings, New Jam, Retry and Control Guide. Decorative arrow/chevron symbols are hidden from the accessibility tree.
- Retry button remains at least 44 pt high; the earlier 34.3 pt defect stays fixed.
- Five private screenshot artifacts were exported and published: empty, error, recovered, populated and AX3 Home.
- Builds #31 and #32 were aborted before their full suites completed; they are not test failures. Build #33 reran the complete suite successfully.

### Build #33 screenshot artifacts

- [Home — empty library](https://app.bitrise.io/artifact/65d311ce1ada766b/download)
- [Home — populated library](https://app.bitrise.io/artifact/e8ed380d5ccacdb2/download)
- [Home — library error](https://app.bitrise.io/artifact/3160ce8e94722ef3/download)
- [Home — recovered library](https://app.bitrise.io/artifact/463274439442a7bf/download)
- [Home — AX3 accessibility text size](https://app.bitrise.io/artifact/d76cab68d660e92c/download)

All links require membership in the Bitrise project. The assistant cannot retrieve the private PNG bytes through the current workspace plan, so visual approval remains pending user review. XCTest metadata and route assertions do not replace actual VoiceOver spoken-navigation testing.

### Remaining Screen 01 gate

1. User reviews the five simulator screenshots, especially AX3.
2. Verify compact-width layout on a small iPhone Simulator.
3. Verify actual VoiceOver focus and spoken order on iPhone.
4. Complete physical-iPhone review and record observations.
5. Review the blue-and-white Home prototype on a physical iPhone. Only then close Home and begin Sound Kit.


## Compact-width simulator verification — queued

The next CI workflow now runs the same 31-test Home suite twice: first on the standard Bitrise iPhone 13 simulator, then on the narrower iPhone 13 mini (375 pt logical width). The compact run is intended to catch wrapping, clipping, hidden actions and hit-target issues that AX3 alone cannot prove. The compact run must pass before the narrow-layout portion of Screen 01 can be closed. Physical-iPhone and actual VoiceOver review remain separate gates.


## Build #35 — compact iPhone 13 mini investigation (2026-12-10)

- Standard iPhone 13 Xcode Test step passed: 12/12 app unit tests and 5/5 Home UI tests. The LoopLabCore script step passed 14/14 tests. The standard simulator suite therefore passed 31/31.
- The iPhone 13 mini simulator was successfully created on iOS 27.2 (375 pt logical width). Its compact run passed 12/12 app unit tests and the first three Home UI tests: empty/New Jam, AX3 Dynamic Type, and Retry recovery.
- The compact run stopped emitting output before the populated saved-loop UI test reported a result. No assertion failure was captured. The step was manually aborted; Build #35 cost 0 credits. This is an incomplete compact run, not a test pass or confirmed app failure.
- The populated-row and retry assertions previously interpolated app.debugDescription eagerly. That can trigger a full accessibility-tree dump even on a passing assertion. The diagnostic dump has been removed from all three Home UI test failure messages to avoid unnecessary hierarchy inspection.
- Build #37 later reran the complete five-test compact suite without filtering and passed all five UI tests. The populated saved-loop test passed in 31.6 seconds; Settings/Control Guide navigation passed in 16.7 seconds. Build #35 was an early abort, not evidence of a product defect.

The compact-width gate was closed by Build #37. The current M06 visual gate is separate: review the blue-and-white Home prototype on a physical iPhone before starting the Sound Kit visual slice.


## Build #37 — full standard and compact Home verification (2026-12-10)

- Full workflow success: Bitrise Build #37; 0 credits.
- LoopLabCore: 14/14.
- Standard iPhone 13 / iOS 27.2: app unit tests 12/12; Home UI tests 5/5.
- Compact iPhone 13 mini / iOS 27.2 / 375 pt logical width: app unit tests 12/12; Home UI tests 5/5.
- Total: 48 successful test executions across the workflow (14 core + 17 standard simulator + 17 compact simulator).
- Both UI suites passed empty/New Jam, AX3 Dynamic Type, retry recovery, populated saved-loop opening and Settings/Control Guide navigation. On compact, the saved-loop test passed in 31.589 seconds and the navigation test passed in 16.725 seconds.
- Full workflow, screenshot export, test-report upload and artifact deployment succeeded; 0 credits.
- Build #35 had been aborted before the normal full compact UI-test duration elapsed. Build #37 proves the full compact suite passes; no product defect was found.

### Build #37 compact iPhone 13 mini screenshot artifacts

- [Home — empty library](https://app.bitrise.io/artifact/dc4c1dde657aff52/download)
- [Home — populated library](https://app.bitrise.io/artifact/29a3582e37e36e45/download)
- [Home — library error](https://app.bitrise.io/artifact/1431f473c0ff41fb/download)
- [Home — recovered library](https://app.bitrise.io/artifact/563938a6f4c07479/download)
- [Home — AX3 accessibility text size](https://app.bitrise.io/artifact/e1f6bc2ae87a9ad0/download)
- [XCUITest result bundle](https://app.bitrise.io/artifact/38e82744454ddac0/download)
- [XCUITest build log](https://app.bitrise.io/artifact/7baa605b1627c889/download)
- [Screenshot manifest](https://app.bitrise.io/artifact/f524443de1bc254d/download)

All links are private and require Bitrise project-team access. The standard iPhone 13 run also has five screenshot attachments in Build #37's test report; the standalone PNGs above are from the compact simulator. The current connector returns private artifact metadata and links, not PNG bytes for visual inspection.

### Remaining Screen 01 gate

1. User reviews the five compact screenshots and the standard-simulator attachments in the Build #37 test report.
2. Verify actual VoiceOver focus and spoken order on an iPhone; XCTest label and navigation assertions are not a substitute.
3. Complete physical-iPhone review and record observations.
4. Review the current blue-and-white Home prototype on the physical iPhone and close the M06 Home visual gate before starting Sound Kit.


## Apple XCTest accessibility-audit hardening — queued for Build #39

Two additional UI tests now run Apple's built-in XCUIApplication.performAccessibilityAudit() against the empty Home and populated Home states. The populated test audits the initial viewport and the scrolled library/Control Guide area. This adds automated checks for visible-element detection, contrast, hit regions, text clipping and related system accessibility heuristics on both simulator sizes. It does not verify VoiceOver's spoken reading order, so actual VoiceOver and physical-iPhone review remain required. Build #39 must pass before closing the automated accessibility gate.


## Build #39 — Apple accessibility audit findings

- Core and native app unit tests passed: 14/14 core and 12/12 app unit.
- Standard simulator Home UI behaviour tests passed for New Jam, AX3 layout, Retry recovery, populated saved-loop navigation and navigation destinations.
- The two new Apple accessibility-audit tests failed on contrast: 2 issues on empty Home and 6 issues across populated Home's initial/scrolled states. The generic audit output was only 'Contrast nearly passed'; the current test did not include the issue's detailed description or affected element.
- The compact simulator step was skipped because the standard Xcode Test step failed. Build #39 completed diagnostics/artifact deployment; 0 credits.
- The audit is not being suppressed. Build #40 changes the test handler to collect every issue's type, compact and detailed descriptions, element label, identifier and frame, so the exact text styles can be corrected rather than guessed.


## Build #39 — first native accessibility audit result (2026-12-10)

- LoopLabCore passed 14/14 and app unit tests passed 12/12.
- Existing Home navigation, Dynamic Type and recovery UI tests passed on the standard iPhone 13.
- The two new Apple accessibility audits failed with eight contrast findings: two on empty Home and six across populated Home's initial and scrolled states. No other audit category has been reported as failing so far.
- The compact simulator step was skipped because the standard Xcode Test step failed. Build #39 ended with error; Bitrise cost 0 credits.
- Do not suppress or ignore the contrast findings. The next diagnostic commit logs each audit issue's category, compact and detailed descriptions, affected element label, identifier and element debug description. Use that evidence to fix the actual low-contrast UI elements before rerunning both simulators.


## Build #40 — detailed audit handler compiled, findings still generic

- Core tests 14/14 and app unit tests 12/12 passed.
- All five non-audit Home UI tests passed, including New Jam, AX3, retry, populated saved-loop and Settings/Control Guide navigation.
- The two Apple audit tests failed with three contrast issues total: one in empty Home and two in populated Home (initial and scrolled audit calls). XCTest reported audit type raw value 1 (contrast), but xcbeautify reduced the assertion message to the first line despite collecting detailed descriptions.
- The compact simulator step was skipped after the standard audit failures. Build #40 cost 0 credits.
- Build #41 adds a single-line stdout diagnostic for every issue: audit type, compact description, detailed description, element label, identifier and frame. No visual color change is guessed before these element details are available.


## Build #40 — exact contrast findings and source fix (2026-12-10)

The exported Apple audit diagnostics identified the four visible text labels responsible for the contrast findings:

- Home introduction: “Start with a sound kit, then shape the groove as it plays.”
- Empty library: “Your first loop will live here.”
- Saved-loop metadata: kit name and duration (for example, “Afro Groove · 0:20”).
- Saved-loop date (for example, “Nov 30, 2026”).

Apple reported: “Contrast is not high enough for SwiftUI.AccessibilityNode unless font size is larger.” The affected elements all used SwiftUI's default .secondary text style. The source fix replaces all seven Home .secondary text uses (including loading/error copy) with a shared dynamic semantic label colour at 72% opacity. This preserves a quieter hierarchy while increasing contrast in both light and dark appearances. No audit findings are filtered or ignored.

Build #44 verified the fix on standard iPhone 13 and compact iPhone 13 mini. Both empty and populated/scrolled audits passed. Keep the Home gate open only for screenshot approval, real VoiceOver and physical-device review.


### Build #44 — automated Home gate passed (2026-12-10)

- Bitrise full workflow: SUCCESS; 0 credits. [Build report](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/76068382-4a7e-46ba-81b2-28a867a4416e).
- LoopLabCore: 14/14 passed.
- App unit tests: 12/12 passed on standard iPhone 13 and 12/12 on compact iPhone 13 mini.
- Home UI tests: 7/7 passed on iPhone 13 and 7/7 on iPhone 13 mini.
- Apple accessibility audits passed for empty Home and populated Home (initial and scrolled) on both simulators. Dynamic Type, New Jam, retry/recovery, saved-loop selection and Settings/Control Guide navigation all passed.
- XCUITest screenshot export, test reports and artifact deployment succeeded.
- The automated Home gate is green. M02 remains active until the user approves the screenshots and manual VoiceOver/physical-iPhone review is completed. Do not start Sound Kit or mark M02 complete before that review.


Compact-device screenshot links:

- Empty library (iPhone 13 mini): https://app.bitrise.io/artifact/0907a92534847f8b/download
- Populated library (iPhone 13 mini): https://app.bitrise.io/artifact/2b3a263c63a10965/download
- Error state (iPhone 13 mini): https://app.bitrise.io/artifact/45247d2cf5102260/download
- Recovered library (iPhone 13 mini): https://app.bitrise.io/artifact/5bbfbb68bef23ce2/download
- Accessibility XXXL (iPhone 13 mini): https://app.bitrise.io/artifact/c67cac9f16009307/download

### Build #61 — Home regression passed

- [x] Empty Home, populated Home, error/retry and recovered-library UI cases passed on iPhone 13 and iPhone 13 mini.
- [x] Home Apple accessibility audits passed on both simulators.
- [x] Saved-loop selection/navigation, retry recovery, Settings and Control Guide navigation passed in the complete 14-case UI suite.
- [x] Build #61 screenshot export and artifact deployment succeeded.
- [ ] User review/approval of the screenshots, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

Build report: [Bitrise Build #61](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).


## Build #97 — Home cross-device verification

- [x] Empty and populated Home audits passed in light/dark appearances.
- [x] New Jam navigation, library failure/retry recovery and populated saved-loop navigation passed on both simulator sizes.
- [x] Home accessibility text-size coverage passed.
- [x] Home has no reported Build #97 failure; the full M02 workflow remains blocked by Live Jam and Your Loop compact heading contrast findings.
- [ ] Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

## Build #130 — Home latest automated checkpoint

- [x] Full standard and compact workflow green.
- [x] Home regression/navigation/accessibility coverage included in UI 22/22 on each simulator.
- [ ] Product-owner screenshot approval, VoiceOver and physical-iPhone review remain open.


## M06 visual prototype direction — 2026-12-11

The user has requested a Facebook-inspired blue-and-white visual direction after rejecting the grayscale appearance on the physical iPhone.

For the first Home prototype:
- use the central LoopLabTheme tokens defined by the visual-direction plan;
- present the Loop Lab identity in restrained title styling;
- use a filled blue New Jam action with a centred label and aligned plus symbol;
- group real saved-loop metadata into clean rows with no decorative outline around every item;
- use only a small blue music glyph where an actual saved cover is not yet available;
- retain the truthful empty/loading/error/retry states;
- preserve all existing Home accessibility identifiers and callbacks.

Do not add fake cover artwork, demo loops, social feed content, reactions, profiles, notifications or remote refresh.

### Preflight inspected for this prototype

- Loop Lab: AGENTS.md, CONTRIBUTING.md, SKILL.md, MILESTONES.md, PROJECT-STATUS.md, M02-UI-SHELL-PLAN.md, SCREEN-ARCHITECTURE.md, this Home spec, UI-DESIGN-STANDARD.md, UI-UX-QUALITY-GATE.md, VISUAL-REFERENCE-PROTOCOL.md and MILESTONE-06.md.
- Impeccable: native iOS, typeset, layout, critique rubric, native audit and polish references.
- TWXstars: Home/navigation shell, For You continuity/cache, Search stale-request invalidation, media resource cache, UI phases 1–3, functional UX phase 4 and cache/performance notes. Transfer only continuity, state, accessibility, resource ownership and test discipline; no Flutter styling is copied.
- Apple HIG: Color, Materials and general native iOS guidance.
- Loop Lab implementation: HomeView.swift, HomeViewModel.swift, LoopSummary.swift, LoopLibraryRepository.swift, AppCoordinator.swift, AppRootView.swift, HomeNavigationUITests.swift, HomeViewModelTests.swift and AppCoordinatorTests.swift.

### Behaviour to preserve

- New Jam creates exactly one JamSession and opens Sound Kit.
- Saved-loop rows navigate by LoopID and never start the camera.
- Settings and Control Guide routes remain unchanged.
- HomeViewModel owns local loading/error/list state and preserves the last successful snapshot on refresh failure.
- Empty, populated, loading and retry states remain honest.
- Keep identifiers: home.settings, home.newJam, home.loop.<LoopID>, home.retryLibrary and home.controlGuide.
- Keep all existing VoiceOver labels/hints and 44 × 44 pt minimum hit targets.

### Review record

- Design implementation: pending.
- Focused tests after visual change: pending.
- Light/dark screenshots on standard and compact iPhones: pending.
- AX3 audits and Dynamic Type: pending.
- Physical-device review and user approval: pending.


## M06 blue-and-white Home prototype implementation — 2026-12-11

The first native SwiftUI prototype is now implemented on the active M03 branch.

### Source changes

- Added LoopLabApp/Sources/Shared/LoopLabTheme.swift as the single source for the working brand blue, pressed blue, dynamic interactive blue, dynamic selected tint and semantic iOS surfaces/text.
- Reworked LoopLabApp/Sources/Features/Home/HomeView.swift with:
  - compact branded header and Settings & Privacy action;
  - balanced Home title and concise supporting copy;
  - full-width, blue New Jam primary action;
  - clean Your loops section with real loading, empty, populated and error states;
  - quiet Control Guide link;
  - open saved-loop rows with restrained blue music marks instead of fabricated artwork;
  - shared spacing, native text styles, semantic backgrounds and hidden decorative symbols.
- No HomeViewModel, AppCoordinator, JamSessionStore, LoopLibraryRepository, route, camera or audio behaviour was intentionally changed.
- No fake library content, waveform, sensor metrics, social/feed features or decorative nested cards were added.

### CI verification

- Bitrise Build #201 was triggered on codex/m03-device-bootstrap-smartspectra-20261211 for commit da59aafd8a685875235d02c5473f822b585f2b1b.
- At the latest check, repository checkout, LoopLabCore test/install step and XcodeGen project generation had succeeded; the Xcode test step was still running.
- This is not yet a passing UI or accessibility gate. Await the completed workflow, inspect test failures and screenshots, and rerun after any correction.

### Still required

- Standard and compact simulator test suites pass on the new source.
- Apple accessibility audit passes in light and dark appearances.
- AX3 text-size and 44 × 44 pt hit-target checks pass.
- Inspect exported Home screenshots; do not infer visual quality from a green test alone.
- User reviews the new appearance on the physical iPhone.
- Actual VoiceOver focus/spoken order and background/resume remain separate manual checks.


### Build #201 — first blue-and-white Home verification

- Repository checkout, LoopLabCore test/install and XcodeGen generation succeeded.
- Standard iPhone 13 Xcode test step compiled and executed 22 UI tests.
- Navigation, saved-loop, Sound Kit, Readiness and Your Loop checks passed.
- Six contrast assertions failed across the empty/populated Home accessibility audits in light and dark appearance. All findings pointed to the supporting sentence “Start with a sound kit, then shape the groove as it plays.” using the system secondary-label colour.
- The standard test step therefore failed and the compact iPhone 13 mini suite was correctly skipped.
- Corrective source change: supporting body copy now uses the semantic primary label colour. The Home header also gained a restrained blue music mark; no extra card, border or decorative illustration was introduced.
- Retry wording is now consistently “Try again”.
- Accessibility tests were not weakened, skipped or removed.
- Workspace plan does not expose Bitrise test-report API data; the Xcode step log is the source of the failure diagnosis.
- Next: rerun the complete standard and compact workflow on the corrected source. The Home visual gate remains open until that run passes and the physical-device appearance is reviewed.


### Build #216 — Home library text contrast

- Build #216 reran the standard iPhone 13 suite after the introductory supporting sentence was changed to primary semantic text.
- The introductory sentence no longer appeared in the audit findings.
- The audit then exposed two remaining low-contrast Home nodes in light and dark appearance: the empty-library message ("Your first loop will live here.") and populated-loop metadata ("Afro Groove · 0:20").
- The standard test step failed and the compact iPhone 13 mini suite was skipped. Other emitted UI tests passed.
- Corrective source change: all Home uses of the secondary-label token were replaced with the semantic primary text token. Hierarchy remains expressed through native text roles, weight and spacing; text was not enlarged and no card/border was added.
- Apple HIG semantic colour guidance, Impeccable native iOS/typeset/layout/audit/polish references, and the documented TWXstars continuity/accessibility principles were reviewed. The private TWXstars source repository could not be reopened through the current GitHub connection; the existing project reference records the prior source/test inspection.
- The audit remains strict. Rerun standard and compact simulators in light/dark appearance before acceptance.
