# Loop Lab — Finish and transient result flow

Status: Design contract prepared; production implementation must not begin until the M04.6 Solo automated gate is green.
Date: 2026-12-12.

## Objective

Give Live Jam a real ending. Finish must stop the active jam, preserve the exact deterministic composition that actually played, leave camera/audio resources inactive, and move to a truthful result screen without pretending the loop has already been persisted to the library.

This is the bridge into M07, not the full M07 persistence/replay/share implementation.

## User goal

The user taps Finish because they are satisfied with the current loop. They should immediately understand that the jam has ended, see the real loop they just made, and have a clear path back Home. No fake saving, fake replay, fake export or fake sensor summary is allowed.

## Truth boundary

The first Finish/result slice may expose only information the app genuinely owns at Finish time:
- the current JamSession ID;
- selected Sound Kit;
- actual active Composition from LiveJamAudioController;
- real bars, BPM, meter and deterministic duration derived from the Composition;
- jam mode (touch-only or sensing);
- created/finished timestamps when app-owned;
- real accepted signal-change summaries only after M05 owns and records them.

The first result slice must explicitly remain transient. It is not a saved library item until M07 persistence writes the versioned composition successfully.

Do not expose Save, Replay, Remix, Edit, Share or Export as enabled actions before their owners exist.

## State ownership

Introduce an app-owned transient FinishedJamSnapshot (name may change during implementation) whose identity is independent from the library LoopSummary.

Required data:
- id: UUID for the result route;
- sessionID: UUID;
- selectedKit: SoundKit;
- composition: Composition;
- mode: LiveJamMode;
- sessionCreatedAt: Date;
- finishedAt: Date.

JamResultStore owns the current transient snapshot or a small ID-keyed set sufficient for NavigationStack restoration during the active app session. It must not imply disk persistence.

AppCoordinator owns the transition:
1. Validate that the current JamSession matches sessionID.
2. Validate that the top route is exactly liveJam(sessionID:mode:).
3. Validate that LiveJamAudioController belongs to that same active session and owns a non-nil Composition.
4. Capture the snapshot before stopping playback.
5. Stop the audio owner and end/clear the JamSession.
6. Replace the New Jam stack with a lightweight jamResult(resultID:) route.
7. Reject duplicate/stale Finish calls.

LiveJamView does not create or persist result models. It receives an onFinish action from AppRootView / AppCoordinator.

## Navigation contract

Finish is not a push on top of Live Jam.

The New Jam stack should be replaced by the result route so Back cannot reveal an old Live Jam screen and accidentally restart playback. The result screen's Done action returns Home and releases the transient result when appropriate.

Saved-loop routes remain separate. A transient result is not passed into SavedLoopDestinationView.

## Audio and sensing lifecycle

- Capture the exact active Composition before audioController.stop().
- Finish stops playback immediately.
- Finish cannot auto-resume after foregrounding.
- Result presentation starts no AVAudioEngine, camera session or SmartSpectra measurement.
- When sensing mode is real, Finish must stop/release the sensing lifecycle through its single owner before result presentation.
- No raw camera frames or raw physiological time series are copied into the result snapshot.

## Result presentation

Working title: Your Loop.

First slice hierarchy:
1. Success/identity heading: concise, not celebratory marketing copy.
2. Kit name.
3. Real arrangement facts: duration, bars, tempo and meter.
4. A three-lane authored arrangement summary derived from Composition events.
5. Status copy: Not saved yet, until M07 persistence exists.
6. One real primary action: Done / Back to Home.

Keep the blue-and-white Loop Lab system. Use spacing before cards/borders. No generated cover art, fake waveform, fake completion confetti or dashboard telemetry in this bridge slice.

## Duration

Derive duration from Composition rather than a hard-coded 20 seconds. For the current 4/4 engine, duration is bars × meterNumerator × 60 / tempoBPM. If meter support broadens, duration calculation must account for beat-unit semantics rather than assuming every denominator is 4.

## Accessibility

- System Dynamic Type.
- Semantic light/dark colors.
- At least 44 × 44 pt action targets where practical.
- Result facts use labels in addition to values.
- No state communicated only through color.
- Scroll at accessibility sizes.
- Apple accessibility audit on standard iPhone 13 and compact iPhone 13 mini, light and dark where applicable.
- Finish itself must have a clear accessibility label and cannot be visually confused with Pause/Resume.

## Unit acceptance

- Finish succeeds only for the current exact liveJam route/session/mode.
- Stale session ID is rejected.
- Wrong mode/top route is rejected.
- Missing active Composition is rejected.
- Duplicate Finish is rejected.
- Captured Composition equals the exact active Composition.
- Audio is stopped.
- JamSession is cleared.
- Route is replaced with jamResult(resultID:) rather than appended over Live Jam.
- Result lookup by unknown/stale result ID is unavailable, never fabricated.
- Done clears route/result as defined and returns Home.

## UI acceptance

- Touch-only Live Jam exposes Finish only after the owner/transition above exists.
- Finish is at least a 44 pt target and is enabled only when an active Composition is genuinely available.
- Tapping Finish leaves Live Jam and does not leave music playing.
- Result shows the exact kit and composition-derived duration/bars/BPM/meter.
- No Save/Replay/Edit/Remix/Share control is exposed as working.
- Result states that persistence is not connected yet.
- Back cannot reveal an active/restarting Live Jam.
- AX3 and accessibility audits pass on standard and compact simulator sizes.

## M07 upgrade path

M07 replaces the transient-only boundary by:
- versioned local persistence of Composition and minimal metadata;
- saved-library identity and reload after relaunch;
- deterministic replay;
- edit/remix;
- local audio export;
- native share sheet;
- delete/migration/error handling.

The Finish transition should therefore carry the real Composition in an app-owned domain model now, rather than inventing a summary that M07 would later have to reverse-engineer.

## Preflight references inspected

Loop Lab: AGENTS.md, SKILL.md, SCREEN-04-LIVE-JAM.md, SCREEN-05-YOUR-LOOP.md, MILESTONE-04.md, MILESTONE-07.md, M06-SCREEN-BY-SCREEN-PLAN.md, UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md and current coordinator/session/audio source/tests.

TWXstars transferable rules: explicit resource ownership, stale-request protection, route continuity, deterministic fixtures, no fake success state and preservation of accessible hit areas.

Apple: current HIG guidance for navigation, buttons, accessibility and truthful system conventions. Native SwiftUI NavigationStack remains the route owner.
