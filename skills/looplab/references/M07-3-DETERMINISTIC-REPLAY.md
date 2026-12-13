# Loop Lab — M07.3 deterministic saved-loop replay

Status: **GREEN in automated iOS CI + normal-size screenshot review.** Exact accepted head: **71e1323513e4c8827a76e0f748a7a3ebdf446374**. CircleCI run: **c01b2a08-e353-4fae-98a5-1ce77c5b9296**.
Date: 2026-12-13.

## Objective

Allow a saved loop to replay the exact persisted Composition without rebuilding music from summary metadata, starting camera sensing, creating a JamSession, or exposing later editing/sharing features.

## Preflight

Rechecked before implementation:
- MILESTONE-07.md;
- SCREEN-05-YOUR-LOOP.md;
- LOCAL-PERSISTENCE-V1.md;
- M07-2-SAVE-LIBRARY.md;
- UI-DESIGN-STANDARD.md;
- IMPECCABLE-NATIVE-IOS-REFERENCE.md;
- TWXSTARS-UIUX-RULES.md;
- UI-UX-QUALITY-GATE.md;
- current LoopAudioEngine / LoopAudioEngineOwner lifecycle;
- current LiveJamAudioController interruption/background patterns.

TWXstars principles carried forward:
- only the current load/play request may publish state;
- loading, loaded, failure and retry remain distinct;
- stale work cannot overwrite current intent;
- useful content stays visible while a recoverable action changes state.

No Flutter components or visual styling are copied.

## Ownership

### SavedLoopViewModel

Loads the requested SavedLoopRecord through LoopLibraryRepository.loadSavedLoop(id:).

The full record, not LoopSummary, is the playback source of truth.

It keeps:
- request-generation protection;
- cancellation protection;
- loading;
- loaded;
- unavailable;
- recoverable load error.

LoopSummary is derived only for presentation convenience.

### SavedLoopReplayController

Dedicated saved-playback owner.

It receives the app-lifetime shared LoopFullAudioPlayback owner from AppCoordinator but does not create AVAudioEngine merely by existing.

States:
- idle;
- preparing;
- playing;
- paused;
- interrupted;
- failed.

It:
1. receives one SavedLoopRecord;
2. passes record.composition unchanged to prepare;
3. starts looping playback only after an explicit Play loop action;
4. pauses and resumes the already prepared playback;
5. stops on navigation away;
6. pauses when the app leaves the active scene while playing;
7. rejects stale preparation/play completion through a generation token;
8. clears the shared interruption handler when playback ownership ends.

It does not:
- create a JamSession;
- compose a new loop;
- start SmartSpectra;
- start camera sensing;
- mutate the saved record;
- expose track mute/solo/edit state.

### AppCoordinator

Owns one SavedLoopReplayController wired to the same lazy LoopAudioEngineOwner already shared by Sound Kit preview and Live Jam.

Opening a saved-loop route remains audio-dormant. The concrete engine is created only after explicit Play loop.

## Playback truth

LoopAudioEngine schedules the exact prepared Composition buffers using AVAudioPlayerNode buffer looping.

Therefore the UI may truthfully state that the saved loop repeats until paused or the user leaves the screen.

No fake progress bar, fake waveform or fabricated completion time is shown.

## UI contract

Saved Your Loop becomes a real replay screen rather than a metadata-only placeholder.

Hierarchy:
1. native navigation title **Your Loop**;
2. saved loop title;
3. kit identity in Loop Lab interactive blue;
4. **PLAYBACK** section;
5. **LOOP DETAILS**;
6. **EDITING & SHARING** truth boundary;
7. **CAMERA** truth boundary.

### Playback section

Uses one compact native SF Symbol state cue plus one primary action.

Idle:
- status **Ready to play**;
- copy **Replay the exact loop saved in your library.**;
- primary action **Play loop** with play.fill.

Preparing:
- status **Preparing…**;
- native ProgressView;
- disabled primary surface; no fake percentage.

Playing:
- status **Playing**;
- copy states that the saved loop repeats until pause/leave;
- primary action **Pause** with pause.fill.

Paused:
- status **Paused**;
- primary action **Resume** with play.fill.

Interrupted:
- status **Playback stopped**;
- Play loop restarts from a clean loop start.

Failed:
- status **Couldn’t play**;
- primary action **Try again** with arrow.clockwise.

### Loop details

Show only persisted/composition-derived facts:
- Duration;
- Created;
- Bars;
- Tempo;
- Meter.

Do not show a fake waveform or generated cover card in this slice.

### Editing / sharing

Truthful copy only:
- editing, remix and sharing are not connected yet.

No disabled fake buttons.

### Camera

Truthful copy:
- **Camera sensing stays off while you replay saved loops.**

Opening or replaying this screen must not create camera/SmartSpectra state.

## Impeccable / visual requirements

- One filled blue primary action at a time.
- Native SF Symbols only.
- No gradients, glow, glass, decorative status cards, metric tiles or dashboard chrome.
- Open vertical spacing instead of repeated dividers/borders.
- Dynamic Type semantic fonts.
- Minimum 44 x 44 pt interactive target.
- Button label and icon visually centered.
- Compact status cue supports text; icon never carries meaning alone.
- Standard and compact normal-size screenshots require visual review after CI.
- AX3 light/dark Apple accessibility audit remains required on both device classes.

## Lifecycle requirements

- Opening saved loop: no audio engine creation.
- Explicit Play: prepare exact persisted Composition then play.
- Pause: pause current prepared playback.
- Resume: resume without recomposing/repreparing.
- Back/navigation away: stop replay and release saved-loop playback ownership.
- Background while playing: pause.
- Background while preparing: cancel/stall ownership and expose interrupted state.
- Audio interruption: stop cleanly and expose recoverable interrupted state.

## Acceptance

Unit:
- view model requests full SavedLoopRecord for exact ID;
- stale load cannot overwrite newer retry;
- start prepares exact persisted Composition;
- pause/resume do not reprepare;
- failed preparation never claims Playing and retry can recover;
- interruption is recoverable;
- background pauses playing replay;
- stop clears active loop/composition and does not shut down the shared app audio owner;
- opening route creates neither JamSession nor AVAudioEngine.

UI:
- populated Home row opens the matching saved record;
- real Bars/Tempo/Meter are displayed;
- Play loop becomes Pause after real audio start;
- Pause becomes Resume;
- Resume returns to Pause;
- Back stops replay;
- reopening the same loop returns to Ready to play;
- camera sensing remains off;
- edit/remix/share remain absent;
- load failure Retry still recovers;
- AX3 light/dark passes on standard iPhone 13 and compact iPhone 13 mini.

Production acceptance:
- exact-head CircleCI passes LoopLabCore plus full iPhone 13 and iPhone 13 mini suites;
- both xcresult bundles upload;
- normal-size Ready and Playing screenshots are visually reviewed;
- physical-iPhone speaker/headphone listening remains a separate M04/M09 quality gate and is not inferred from simulator CI.

## Acceptance evidence

- LoopLabCore: **14/14**.
- iPhone 13: **117/117 app unit + 28/28 UI**.
- iPhone 13 mini: **117/117 app unit + 28/28 UI**.
- Total: **304/304, 0 failures**.
- Exact persisted Composition prepare/play passed.
- Play -> Pause -> Resume -> Back -> reopen-to-Ready passed on both devices.
- Opening saved-loop detail created neither JamSession nor AVAudioEngine.
- Background/interruption recovery tests passed.
- Your Loop AX3 light/dark audits passed on both devices.
- Both xcresult bundles uploaded successfully.
- Normal-size Ready and Playing screenshots were inspected on both standard and compact devices; hierarchy, spacing, native iconography, button alignment and visual restraint passed the Impeccable/TWXstars review.
- Physical-iPhone speaker/headphone listening remains a separate quality gate.
