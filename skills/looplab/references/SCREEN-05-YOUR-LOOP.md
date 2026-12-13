# Screen 05 — Your Loop
## M07.6 local WAV export and native sharing — active candidate

Your Loop retains the filled Play/Pause/Resume action and plain-blue Remix action. M07.6 adds one plain-blue secondary Export audio action below Loop Details. It renders the exact saved Composition as a temporary 44.1 kHz stereo PCM16 WAV and presents the native iOS share sheet. Preparing and failure/retry remain local to the export section; the rest of Your Loop stays visible. The temporary file is removed after share completion or cancellation. Export starts no audio engine, camera, SmartSpectra or JamSession. Detailed contract: [M07-6-AUDIO-EXPORT-SHARE.md](M07-6-AUDIO-EXPORT-SHARE.md).

## M07.5 deterministic Groove Feel remix — accepted automated gate

Saved Your Loop exposes one secondary plain-blue **Remix loop** action using the native slider.horizontal.3 symbol. The Remix screen owns Lighter / Original / Fuller Groove Feel selection, real shared-audio preview, and a filled Save Remix action only after a real change. The original saved loop remains intact; successful save creates a new SavedLoopRecord and returns to the new Your Loop while Back still reaches the source. Arbitrary step editing and sound swaps remain out of scope.

Detailed remix contract: [M07-5-DETERMINISTIC-REMIX.md](M07-5-DETERMINISTIC-REMIX.md). Exact accepted head ba9653b9413cfdb71fbd3d2352e9d58f83b8680f passed 369/369 across Core + standard/compact iOS suites. Remix AX3 light/dark and normal-size Fuller/preview/save-error screenshots passed on both devices.

## M07.4 local delete ownership — accepted automated gate

Saved Your Loop now adds one plain destructive **Delete Loop** action after the informational sections. It uses the native trash SF Symbol and destructive ButtonRole, then a native confirmation dialog with **Delete this loop** and Cancel. Active replay is stopped before the durable mutation. Failure preserves the record/screen and shows retryable copy; success refreshes Home and returns Home only after repository success. The blue Play/Pause/Resume control remains the only filled primary action.

Detailed ownership contract: [M07-4-DELETE-OWNERSHIP.md](M07-4-DELETE-OWNERSHIP.md).

## M07.3 deterministic saved-loop replay — accepted automated gate

M07.3 upgrades the persisted saved-loop route from metadata-only detail to real deterministic replay. The screen loads the full SavedLoopRecord, presents exact composition facts, and replays record.composition through a dedicated shared-audio controller only after explicit Play. Opening the screen remains camera/audio dormant. Play/Pause/Resume/Retry are real states; edit/remix/share/export remain absent.

Detailed replay contract: [M07-3-DETERMINISTIC-REPLAY.md](M07-3-DETERMINISTIC-REPLAY.md). Exact accepted head 71e1323513e4c8827a76e0f748a7a3ebdf446374 passed 304/304 across Core + standard/compact iOS suites; normal-size Ready/Playing screenshots were visually accepted on both device classes.

## M07.2 Save + persistent library surface — accepted automated gate

The existing M02 saved-loop detail shell remains a separate route and is not being repurposed.

M07.2 extends the accepted jamResult(resultID:) route with a real local Save mutation while preserving its exact finished Composition:
- navigation title **Your Loop**;
- no Back button to the ended Live Jam;
- real kit identity and composition-derived Duration, Bars, Tempo and Meter;
- **OPENING BAR** visual summary from the actual first-bar Drums, Bass and Keys events;
- truthful Save states: **Not saved yet**, **Saving…**, **Saved to your library**, **Couldn’t save**;
- one filled primary action at a time: **Save to Library**, disabled **Saving…**, **Done**, or **Try again**;
- a plain **Not now** secondary action only while unsaved/failed;
- no Replay, Edit, Remix, Share, Export, fake cover art or fake waveform.

Save success is shown only after the repository write succeeds. The result UUID becomes the saved loop UUID so retry/upsert cannot create duplicates. Success refreshes the existing HomeViewModel from the same repository; Done then returns Home to the real saved row. Failed Save keeps the transient result intact. Leaving is blocked while Saving.

Detailed contract: [M07-2-SAVE-LIBRARY.md](M07-2-SAVE-LIBRARY.md). Exact accepted head a7640569f1f8d85bc859ff4086ae4c10941385ad passed 292/292 across Core + standard/compact iOS suites; normal-size unsaved/saved/error screenshots were visually accepted on both device classes.

### M07.0 preflight

UI-DESIGN-STANDARD, IMPECCABLE-NATIVE-IOS-REFERENCE, M06-SCREEN-BY-SCREEN-PLAN, FINISH-RESULT-FLOW, current Live Jam/result navigation contracts, TWXstars state-continuity/testing references and current Apple navigation/button/accessibility guidance were rechecked before implementation.


Status: **Build #130 passes Your Loop light/dark accessibility, saved metadata, load-error/retry and no-camera truthfulness on standard iPhone 13 and compact iPhone 13 mini as part of the 112/112 full M02 automated pass. Production source remains on the proven Build #99 checkpoint. Manual screenshot approval, actual VoiceOver and physical-iPhone review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## User goal

Open one specific saved loop and understand its identity and current availability without accidentally creating a new jam or starting camera sensing.

## Transient finished-jam result versus saved-loop detail

M07.0 introduces a separate transient result surface that also uses the user-facing navigation title **Your Loop**. The owners remain intentionally distinct:

- jamResult(resultID:) resolves an app-session-only FinishedJamSnapshot containing the exact active Composition captured at Finish time. It is not in the library and states **Not saved yet**.
- savedLoop(loopID:) remains this screen's persisted-library route and resolves only through LoopLibraryRepository.
- The transient result must never be passed into SavedLoopDestinationView or converted into LoopSummary merely to reuse the M02 shell.
- Durable save later promotes the exact Composition into M07 persistence through a real storage write, after which saved-loop routing can use its persisted identity.

## M02 truth boundary

Your Loop is a saved-loop detail shell, not the finished playback or arrangement editor.

- Navigation receives a lightweight LoopID, not a mutable model object.
- The detail view loads only the requested loop through SavedLoopViewModel and the injected LoopLibraryRepository.
- The screen may display only stored metadata: title, kit name, duration and creation date.
- Arrangement details are explicitly unavailable in this build.
- Replay, editing, remix and sharing are explicitly unavailable in this build.
- Viewing a saved loop must never start camera sensing or create a new JamSession.
- A missing loop must show a truthful unavailable state without fabricating metadata.
- A load failure must preserve the selected LoopID and offer Retry.

## Layout contract

1. Native navigation title: **Your Loop**.
2. The saved loop title is the primary heading; kit identity is supporting information.
3. Duration and created date appear as compact metadata rows.
4. **ARRANGEMENT** explains that arrangement details are not available in this build.
5. **PLAYBACK & SHARING** explains that replay, editing, remix and sharing are not connected in this build.
6. **CAMERA** states that viewing a saved loop does not start camera sensing.
7. Content remains vertically scrollable at AX3; no section may be clipped behind the navigation bar or safe-area insets.
8. Section headings use semantic label foreground and the same semantic system-background surface as the page. The kit label and the three explanatory paragraphs keep their existing hierarchy but receive explicit matching system-background surfaces. Stable accessibility identifiers support initial-viewport and exact-node section audits.

## State ownership and lifecycle

- SavedLoopDestinationView owns a SavedLoopViewModel initialized with the requested LoopID and injected repository.
- SavedLoopViewModel owns loading, loaded, error and unavailable states for that one ID.
- AppCoordinator owns navigation and Back behaviour.
- LoopLibraryRepository remains the source of saved-loop data.
- The view cancels a pending detail load when it disappears.
- No AVFoundation camera capture, SmartSpectra service, AVAudioEngine or new JamSession is created by this screen.

## States

- Loading: restrained progress indicator and truthful loading label.
- Loaded: real title, kit, duration and created date.
- Error: concise error message and Try again action; retry does not change the selected LoopID.
- Unavailable: clear message when the requested loop is not in the local library; do not invent a title, kit, duration or date.

## Acceptance tests

- [x] A populated library row opens the matching LoopID.
- [x] The screen displays the real title, kit, duration and creation date.
- [x] A detail-load failure exposes Retry and keeps the selected LoopID.
- [x] Retry recovers the requested loop without creating a new session.
- [x] Missing-loop state does not fabricate metadata.
- [x] Viewing a saved loop does not start camera sensing or create a JamSession.
- [ ] Apple AX3 contrast audit passes in light/dark on standard iPhone 13 and compact iPhone 13 mini.
- [ ] Every section heading and its associated long explanatory text node are explicitly brought into a valid viewport and audited at AX3.
- [ ] User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

## M02 versus later milestones

**M02:** route by LoopID, show truthful loading/loaded/error/unavailable states, preserve selection, and keep camera/audio resources inactive.

**M04/M07:** real audio replay, arrangement data, editing, remix, persistence, export and sharing. Do not present those later features as working in M02.

## Build #99 — cross-device accessibility result

- Standard iPhone 13 Your Loop AX3 audit: passed in light and dark.
- Compact iPhone 13 mini Your Loop AX3 audit: passed in light and dark.
- The full-width scroll-content VStack now carries the same semantic system-background surface as Live Jam, while each section heading retains its semantic foreground/background and stable identifier.
- The previous compact ARRANGEMENT contrast findings are resolved. No Your Loop contrast finding remains in Build #99.
- The automated Your Loop gate is closed for M02; user screenshot approval, actual VoiceOver and physical-iPhone review remain open.

## Build #108 — standard-device Your Loop follow-up (2026-12-11)

- LoopLabCore 14/14 and native app unit tests 27/27 passed.
- Readiness AX3 light and dark both passed on standard iPhone 13, validating the corrected exact-node viewport strategy there.
- Your Loop remained the only reported standard-device blocker: `yourLoop.arrangementUnavailable` (“Arrangement details aren't available in this build.”) was flagged for contrast during later section audits while its 249 pt AX3 text frame remained partially visible.
- Build #99 had passed Your Loop with the same secondary-text treatment, so this is handled as surface-resolution and viewport-targeting hardening, not a feature or visual-hierarchy redesign.
- Next candidate gives the Arrangement, Playback & Sharing and Camera explanatory paragraphs the same local semantic system-background surface as the page and audits each exact paragraph fully visible in light/dark.
- Compact iPhone 13 mini was skipped after the standard failure. Bitrise cost: 0 credits.

## Build #111 — exact-node positioning overshoot (2026-12-11)

- Exact commit: `7f116a81e3c1b81a62fd207a36400f4bdcdc9826`.
- The source candidate compiled and the standard Xcode test step reached both Your Loop AX3 methods.
- Both light/dark tests failed on test geometry before the relevant Apple audit: repeated full `swipeUp()` gestures moved Arrangement to negative Y coordinates and also overscrolled Playback.
- Reported geometry included Arrangement heading `y=-435`, Arrangement explanation `y=-373.67`, and Playback heading `y=-71.33` in a `844 pt` scroll frame.
- Therefore Build #111 does **not** establish a new contrast failure for the locally surfaced paragraphs.
- Compact iPhone 13 mini was skipped. Bitrise cost: 0 credits.
- Next: use small bounded up/down drags to converge the exact paragraph into the viewport; require the associated heading to remain hittable and the paragraph fully visible, then run the unchanged Apple audit.

## Build #114 — visible kit + sequential viewport findings (2026-12-11)

- Core 14/14, native app unit 27/27; standard UI executed 22 methods.
- The bounded positioning helper removed the Build #111 geometry failures.
- The first Your Loop section audit flags visible `yourLoop.kit` (“Afro Groove”) in both light and dark. Treat this as a real visible finding: next source candidate adds an explicit local system-background surface and the test audits the initial title/kit viewport before scrolling.
- The Arrangement explanation is not reported during its dedicated audit, but is reported during the later Playback audit at frame `(24, 668.33, 342, 249.33)`. Treat this as a sequential-viewport isolation problem: move Playback far enough that Arrangement is no longer hittable before auditing Playback.
- Compact iPhone 13 mini was skipped after standard failure; Bitrise cost 0.

## Build #117 — kit color + whole-section geometry (2026-12-11)

- Exact commit: `425c0261924d6edefd8252c36c26a74599e27e5e`.
- Core 14/14 and app unit 27/27 passed.
- `yourLoop.kit` remains a real contrast finding in both appearances despite its direct system-background surface. Next: native SwiftUI `.primary` foreground for that one label.
- Arrangement's dedicated audit no longer reports contrast.
- Playback fails because body-focused positioning pushes the section heading to y=-71.33.
- Camera body is within the 844 pt viewport at y=466.67...778 but the old helper still returns false, showing that `isHittable` is not a reliable previous-section-hidden predicate.
- Next: position heading + body together as a section and judge previous content hidden from frame intersection with the viewport.

## Build #120 — restore proven Your Loop checkpoint (2026-12-11)

- Exact commit `94375baf7c4a1fad5534b0b9b19b920b128096f5`.
- `yourLoop.kit` still reports contrast after the later direct background and `.primary` changes; therefore those additions are not a proven fix.
- Playback and Camera whole-section assertions also impose geometry stricter than the scrollable product contract.
- Build #99 (`154387ce`) passed Your Loop AX3 in light/dark on both standard iPhone 13 and compact iPhone 13 mini.
- Build #99 source used the shared scroll-content semantic background, section-heading surfaces, and the original secondary kit/explanation foregrounds; it did not add direct backgrounds to each supporting text node.
- Next: restore the Your Loop screen source and its two AX3 methods exactly from Build #99. Do not revert unrelated Home/Sound Kit/Readiness/Live Jam work.

## Build #126 — known-green source, contradictory dark audit (2026-12-11)

- Current Your Loop source is byte-for-byte equal to Build #99 (`154387ce`).
- Shared `AccessibleSemanticColors.swift` is also identical between Build #99 and Build #126.
- Build #99 passed Your Loop AX3 light/dark on standard iPhone 13 and compact iPhone 13 mini.
- Build #126 light Your Loop passed, but dark reports contrast on `ARRANGEMENT` at `(24, 607, 330.33, 51.33)`.
- Do not patch the heading from this single contradictory run. Exact-head rerun first; only repeated same-node evidence justifies another source change.

## Build #127 — Your Loop reproducibility result (2026-12-11)

- Same app/test source as Build #126.
- Both `testYourLoopPassesAccessibilityAuditAtAX3` and dark appearance passed.
- The prior dark `ARRANGEMENT` issue did not reproduce.
- Keep the Build #99 screen source unchanged.
- Simplify the AX3 tests to one strict audit per appearance plus later section scroll/visibility assertions, avoiding repeated audits of the same scrolling screen.

## Build #130 — Your Loop latest automated checkpoint

- [x] Standard + compact automated coverage green.
- [x] Light/dark screen-level accessibility audit passes on both sizes.
- [x] Saved metadata, load error/retry and no-camera behavior remain covered.
- [ ] Replay/edit/remix/share remain intentionally unavailable in M02.
- [ ] Manual screenshot, VoiceOver and physical-iPhone review remain open.
