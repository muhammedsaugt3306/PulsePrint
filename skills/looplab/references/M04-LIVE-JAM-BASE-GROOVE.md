# M04.4 — Touch-only Live Jam base groove

Status: **AUTOMATED GATE GREEN — Build #290 passes the hardened M04.4 source on standard iPhone 13 and compact iPhone 13 mini. Release Build #288 is public. Physical-iPhone listening remains required before M04 completion.**
Date: 2026-12-12.

## Objective

Make the complete authored Afro Groove playable through the real Live Jam path before SmartSpectra capture is approved, without weakening or fabricating the M03 camera/sensing gate.

This separates two independent truths:

1. **Local music can be ready now.**
2. **Camera sensing is not ready until M03 proves it.**

The user can therefore test the actual musical product on an iPhone while SmartSpectra integration remains honest.

## Route contract

After selecting Afro Groove, Readiness keeps the existing sensing Continue action disabled whenever `ReadinessPresentationState` is integration-pending.

A second action, **Play without camera**, may push:

`AppRoute.liveJam(sessionID:, mode: .touchOnly)`

Requirements:

- current JamSession must exist;
- the session ID must match the top Readiness route;
- a sound kit must be selected;
- no camera permission is requested;
- no SmartSpectra capture is started;
- repeated activation cannot append a duplicate Live Jam route.

The existing sensing route remains:

`AppRoute.liveJam(sessionID:, mode: .sensing)`

and still requires real readiness.

## Audio ownership

`AppCoordinator` owns one `LiveJamAudioController`.

The controller owns intent/state, but the native audio resource remains inside `LoopAudioEngine`.

On start:

- build one deterministic eight-bar Afro Groove;
- 96 BPM, 4/4;
- seed derived deterministically from the current JamSession ID;
- steady base groove and neutral breathing expression;
- prepare outside the audio render callback;
- start all three real tracks through the shared audio engine.

SwiftUI never allocates, schedules or owns AVAudioEngine/AVAudioPlayerNode.

## Transport truth

The controller samples `LoopAudioEngine.currentTransportPosition()` only to project UI state at a modest rate.

That projection task **does not create musical time**.

The authoritative position remains M04.3:

AVAudioPlayerNode sample time → LoopTransportProjector → loop/bar/beat.

If the engine has no transport position, the UI shows no invented bar value.

## Playback lifecycle

- Start: prepare then play.
- Pause: capture real transport, pause players, stop projection.
- Resume: explicitly resume prepared players; do not rebuild the composition.
- Back/route exit: stop.
- App inactive/background: pause.
- Foreground: do not auto-resume.
- Audio interruption/headphone route loss: stop, expose interrupted state, require explicit Restart groove.
- Failed prepare/play/resume: show concise retryable failure, never claim Playing.
- A generation token rejects late async preparation from a cancelled/replaced session.

## UI truth

Touch-only mode may show:

- selected kit;
- actual local Audio state;
- actual bar N of 8;
- Pause/Resume/Restart;
- Camera sensing — **Off — touch only**.

It must not show:

- pulse/breath values;
- expression detections;
- LIFT/SPARK success;
- a fake waveform;
- fake per-track meters or step activity;
- camera-ready wording;
- Finish/save success before M07 owns the result flow.

## Automated gate

Unit coverage must prove:

- eight-bar/96 BPM composition preparation;
- playback starts once;
- real transport projection is used;
- pause/resume uses the playback owner;
- stop during asynchronous preparation rejects late playback;
- interruption stops and requires explicit recovery;
- playback failures are truthful.

UI coverage must prove:

- sensing Continue remains blocked in production integration-pending state;
- Play without camera is available and has a 44 pt minimum target;
- touch-only Live Jam reaches real Playing state;
- Camera status is Off — touch only;
- a real bar-position element appears;
- Pause/Resume actions work;
- existing AX3 accessibility audits remain enabled.

## Still not accepted by simulator CI

Even a green Build #277 cannot prove:

- that the timbres sound good;
- audible loop seam quality;
- real speaker/headphone balance;
- audio route-change feel;
- call/Siri interruption behavior;
- thermal/battery performance;
- physical synchronization perception.

Those require the next verified Release IPA on an iPhone.


## Lifecycle hardening before acceptance — commit 3b31a03d

Two issues were found during source review before the first M04.4 run could be accepted:

1. If the app left the foreground while the eight-bar composition was still preparing, the old `pause()` path did nothing because playback had not started yet. Late preparation could therefore begin audio after backgrounding.
2. Sound Kit and Live Jam each had a lazy path that could retain a different `LoopAudioEngine` instance. They were not simultaneously playing, but that violated the one-native-audio-owner architecture.

Corrections:

- `suspendForBackground()` now distinguishes Playing from Preparing.
  - Playing → pause the real owner and require explicit Resume.
  - Preparing → invalidate the generation, stop the owner, enter an interrupted/restartable state, and reject late completion.
- `LoopAudioEngineOwner` is now the app-lifetime, lazy shared owner. Creating AppCoordinator does **not** allocate AVAudioEngine. The first explicit preview/jam audio request creates exactly one concrete engine.
- SoundKitPreviewController and LiveJamAudioController share that owner in production.
- Active playback surfaces install their interruption callback when they start, so the current surface—not whichever controller happened to initialize last—receives interruption state.
- Injected/shared playback dependencies are stopped but not destroyed by child-controller `shutdown()`; only the owner may destroy the engine.
- New tests cover lazy allocation, shared composition-root ownership, preparing-background cancellation, playing-background pause/no auto-resume, and non-destruction of injected shared playback.

Build #277 was intentionally aborted when these issues were found. Build #278 is the hardened M04.4 gate.


## Final pre-gate state-machine review — 2026-12-12

The first hardened runs were deliberately stopped when further source-level lifecycle defects were found; they are not failed product evidence.

- Build #278 was superseded because an injected shared playback owner was stopped but its child controller dropped the reference during `shutdown()`, allowing a later reuse to create a private engine.
- Build #279 was superseded because a scene-phase pause can be followed by an iOS audio-session interruption. The engine could become interrupted while the controller still appeared paused, and the old `resume()` contract silently no-op'd.
- Injected/shared dependencies are now retained by child controllers; only self-owned fallback engines are destroyed.
- `LoopAudioEngine.resume()` now throws when the engine is not actually paused/resumable.
- `LiveJamAudioController` treats interruption from Playing, Preparing **or Paused** as an explicit Interrupted/Restart state.
- Resume reactivates the playback audio session before restarting the engine/players; failure is surfaced instead of claiming Playing.
- Headphone/output removal is handled while Playing or Paused and clears cached paused transport before requiring restart.
- Unit coverage now includes background-during-preparation, background-during-playing, interruption-after-pause, resume failure, lazy shared-engine creation, and shared-owner retention after child shutdown.

Build #280 on source commit `ae16341a8794a579993d944390e9380a15c02d33` is the full replacement gate.


## Build #280 accessibility follow-up — 2026-12-12

The final M04.4 audio/state-machine source reached the standard simulator gate, but Build #280 did not close the milestone. Its three failures were accessibility/UI-gate findings rather than playback-state failures.

- The new two-action Readiness footer reduced the AX3 scroll viewport enough that the old oversized `largeTitle` introduction caused the explanation node to extend into the footer boundary. The production screen now uses the more appropriate native `title2` role and tighter 24/8 pt section rhythm; no audit is suppressed.
- Live Jam's fresh-launch dark AX3 audit passed. A second audit after scrolling in the same launch produced an unassociated text finding. Following the already-established Build #127/#130 audit contract, each screen/appearance keeps one strict fresh-launch Apple audit; later scroll sections use explicit reachability/geometry assertions.
- The M04.4 audio controller, single-engine ownership, interruption/restart rules and touch-only truth boundaries are unchanged by this correction.
- A replacement complete standard + compact regression is mandatory.


## Automated acceptance — Build #290 / Release #288

- Standard iPhone 13 Xcode test step: SUCCESS.
- Compact iPhone 13 mini Xcode test step: SUCCESS.
- Result-bundle capture, screenshots/diagnostics export and artifact deployment: SUCCESS.
- Build #289's only failure was Swift 6-incompatible test harness code; commit 5ba3b2fd is test-only and Build #290 passes it.
- Release Build #288 is the same app source, compiled in Release for arm64 and published at https://livepersona.app/downloads/LoopLab-iOS-Build288-unsigned.ipa.
- The public IPA re-download SHA-256 matches CI: e0e54a9ce1ac4d3717a5c9242139dff54085834136126879f146c0aabec5c2b0.
- Simulator acceptance does not close physical sound quality, loop seam, phone speaker/headphone, Siri/call/route interruption or thermal/long-run gates.
