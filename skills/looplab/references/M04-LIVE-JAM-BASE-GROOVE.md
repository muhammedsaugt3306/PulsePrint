# M04.4 — Touch-only Live Jam base groove

Status: **IMPLEMENTED IN SOURCE; Build #277 full simulator regression is running. Physical-iPhone listening remains required.**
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
