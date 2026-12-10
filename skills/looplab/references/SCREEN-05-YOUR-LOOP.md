# Screen 05 — Your Loop

Status: **Build #99 passed the Your Loop AX3 audits in light and dark on both standard iPhone 13 and compact iPhone 13 mini. The full-width scroll-content VStack now has the same explicit semantic system-background surface as Live Jam. The compact ARRANGEMENT contrast finding is resolved; the remaining M02 automated blocker is Readiness's initial AX3 viewport position. Replay, editing, remix, sharing and camera remain intentionally unavailable in M02. Manual screenshot, VoiceOver and physical-device review remain open.**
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
8. Section headings use semantic label foreground and the same semantic system-background surface as the page. Stable accessibility identifiers support viewport-specific tests.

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
- [ ] Every section heading is explicitly brought into view and audited at AX3.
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
