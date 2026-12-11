# Screen 05 — Your Loop

Status: **Build #114 passed LoopLabCore 14/14 and app unit tests 27/27. Bounded positioning eliminated Build #111's overscroll assertion failures and reached the real Your Loop audits. Two issues remain on standard iPhone 13: the visible `yourLoop.kit` (“Afro Groove”) is flagged in light/dark, and the Arrangement explanation—already clean in its dedicated audit—is re-flagged during the later Playback audit while still hittable. Next: add a direct semantic system-background surface to the kit label, add an explicit initial top-viewport audit, and isolate each later section so the previously audited paragraph is non-hittable before the next audit. Compact iPhone 13 mini was skipped. Manual screenshot, VoiceOver and physical-device review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## User goal

Open one specific saved loop and understand its identity and current availability without accidentally creating a new jam or starting camera sensing.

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

