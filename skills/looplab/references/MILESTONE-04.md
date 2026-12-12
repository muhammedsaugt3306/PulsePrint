# Milestone 04 — Local audio engine and first sound kit

Status: **ACTIVE — M04.2 passed Build #269; M04.3 transport passed Build #274; M04.4 touch-only base groove/lifecycle passed Build #290; M06 Live Jam stage passed Build #292. Release Build #293 packages that green stage and is public/integrity-verified. M04.5 real per-track mute passed Build #294. M04.6 real single-track Solo passed Build #297. Physical-iPhone listening remains the blocking sound-quality gate.**

## Objective
Turn the authored composition model into reliable, coherent, locally rendered music on iPhone, without requiring the camera or network.

## Scope
- Implement an AVFAudio / AVAudioEngine playback layer.
- Evaluate AVAudioUnitSampler or another native sampler/synth approach against latency, sample loading, polyphony and export needs.
- Create the first Afro Groove sound kit with percussion, bass and keys/melody.
- Use original recordings/synthesis or assets whose commercial app redistribution licence is verified.
- Implement a stable audio clock and sequencer that schedules events.
- Support the provisional eight-bar, approximately 20-second, 96 BPM prototype.
- Implement instrument gain, basic mix balance, note duration/voice release and safe filter automation.
- Handle audio session configuration, route changes, interruptions, headphone removal and engine restart.
- Keep audio rendering real-time safe: no blocking work, camera work, network, SwiftUI updates or large allocations on the render callback.
- Load/prepare samples before playback; never decode or load a large asset at the exact note trigger.
- Support deterministic playback from a Composition value.

## Music quality work
- Review the chord progression, bass notes, melody motif and drum patterns by listening, not only by theory.
- Ensure bass notes fit the current chord and melody notes fit the chosen scale vocabulary.
- Ensure fills and transitions remain rhythmically compatible.
- Check clipping, clicks, loop seams, silence gaps, harshness, mix balance and speaker/headphone translation.
- The base groove must be enjoyable without any SmartSpectra signal.

## Acceptance criteria
- [ ] The eight-bar composition plays locally on a physical iPhone.
- [ ] All three tracks are audible and independently controllable in test tooling.
- [ ] The loop repeats cleanly without a perceptible seam.
- [ ] The same saved composition plays back deterministically.
- [ ] No audio-thread blocking or UI hitches are observed.
- [ ] Audio interruptions and route changes recover or fail gracefully.
- [ ] All sample licences are recorded and compatible with app distribution.
- [ ] At least ten test loops have been listened to on speaker and headphones.
- [ ] No external music-generation service is used.

## Out of scope
Additional kits, public music feed, cloud generation and full DAW features.


## M04.1 — deterministic local-rendering foundation (2026-12-12)

The first vertical slice is implemented; it is not yet accepted as working audio.

- LoopLabCore Composition now preserves its explicit bar count, so the renderer does not have to infer loop length from the last event.
- CompositionAudioRenderer converts the authored composition into three deterministic mono PCM tracks at 44.1 kHz by default (bounded to 8–48 kHz and 60 seconds to limit memory use). It uses the existing 16-step-per-bar grid and preserves tempo, meter, seed and event positions.
- The first timbres are original procedural synthesis for kick, clap, closed/open hat, bass and electric-piano-like keys. This avoids shipping an unverified third-party soundbank or sample licence during the first proof.
- LoopAudioEngine is the single owner of AVAudioEngine, three AVAudioPlayerNode instances, the playback AVAudioSession configuration and track/master gain. It loops prepared buffers and does not auto-resume unexpectedly after interruptions or headphone removal.
- PCM is generated in a detached preparation task before playback. No synthesis, allocation, decoding, camera work, network work or SwiftUI publication is placed on the audio render callback.
- Renderer unit tests cover the eight-bar/20-second duration, all three tracks producing signal, deterministic PCM, finite/bounded samples, loop-boundary note-tail wrapping, supported sample rates and maximum loop duration.
- M04.2 now wires a bounded, explicit one-bar audition into the Sound Kit screen. This is real local playback of one selected instrument track; it is not the full Live Jam transport and is not yet physically auditioned.
- This first slice does not expose a bar-accurate transport clock, playhead or live note-level sequencer. AVAudioPlayerNode owns timing for the prepared loop buffer; a controllable musical clock and safe bar-boundary update strategy remain open M04/M05 work.

### Architecture evaluation

The first proof uses offline-rendered PCM buffers with one AVAudioPlayerNode per track rather than starting with AVAudioUnitSampler or a custom real-time AVAudioSourceNode. For the current fixed authored eight-bar loop, this keeps synthesis and memory allocation outside the render callback, gives deterministic replay and straightforward track gain, and avoids an unverified soundbank licence. The trade-off is that live note-level edits are not yet scheduled into an active loop; M05 must evaluate safe bar-boundary replacement/variation. AVAudioUnitSampler remains an option if listening tests show the original timbres or polyphony are insufficient.

### Verification still required

- M04.1 Bitrise compile and renderer tests: passed Build #254 (44 app unit + 22 UI tests on each simulator). M04.2 regression remains pending.
- Physical-iPhone playback of all three tracks; no simulator build is accepted as sound-quality proof.
- Listening and iteration on the iPhone speaker and headphones, including loop seam, clipping, balance and harshness.
- Route changes, interruptions, explicit stop and restart behaviour.
- Ten different loops and the full M04 quality review.


## M04.2 — Sound Kit instrument auditions (2026-12-12)

### User goal

Let the user hear each of the three actual Afro Groove instrument roles before choosing the kit, without starting camera sensing or entering Live Jam.

### Interaction contract

- Drums / percussion: one-bar percussion audition.
- Bass: one-bar progression-safe bass audition.
- Keys / melody: one-bar scale-safe motif audition.
- The preview is separate from the JamSessionStore kit-selection state.
- Only one instrument preview is active at a time. A second selection replaces the first; tapping the active action cancels it.
- The preview is a deterministic one-bar composition at the provisional 96 BPM, so its expected duration is 2.5 seconds.
- Preparation occurs before playback; stale asynchronous completion is rejected by a generation token.
- Preview stops after one bar, on Sound Kit route exit, Continue, explicit cancel, audio interruption or removal of the active output route.
- Preparation/playback failure produces a retryable message. No fake waveform, fabricated progress or success state is shown.

### Implementation

- Added LoopAudioPlayback protocol for deterministic injection in tests.
- Added SoundKitPreviewController, owned by AppCoordinator and lazy about AVAudioEngine creation.
- Extended LoopAudioEngine with one-track, one-shot buffer playback and interruption callbacks.
- Reused the existing shared blue-and-white LoopLabTheme tokens for selected and active audition states.
- Added seven controller unit tests and one UI test for accessible actions and hit targets.

### Verification still required

- Full Bitrise regression for M04.2 on standard and compact simulators: **passed Build #269** (55 app unit + 23 UI tests on each simulator; 14 LoopLabCore tests).
- Physical iPhone playback of each instrument through speaker and headphones.
- Confirm the one-bar audition ends cleanly and that changing instruments, leaving the route, interruptions and headphone removal stop it without surprise resume.
- Listen for harshness, clicks, clipping, mix level and timbre quality. The first procedural sounds remain prototypes.


## M04.2 audio-completion hardening — 2026-12-12

The initial audition implementation used a 2.5-second task delay. This has been replaced by the AVAudioPlayerNode data-played-back completion callback. The callback hops to the main actor before stopping the player/engine and clearing preview state. A generation token rejects stale completion after replacement or interruption. SoundKitView now stops preview when the app leaves the active scene phase as well as when the route disappears.

The interruption state is explicit and retryable; no preview auto-resumes. Physical-device listening, call interruption, headphone removal and app-background tests remain mandatory.


## Build #269 / #270 verification

Build #269 passed the complete standard + compact simulator gate on commit `4d5954501596e6b3e9c0810ad93827d7bfb7315d`. Build #270 then compiled that same source in Xcode Release configuration for generic iOS, verified ARM64, packaging integrity and the unsigned manifest, and was published to https://livepersona.app/downloads/LoopLab-iOS-Build270-unsigned.ipa.

This closes the automated M04.2 gate only. It does not close physical listening, loop-seam, speaker/headphone, interruption or thermal/performance acceptance.


## M04.3 — audio-clock transport verification

Build #274 is the accepted automated gate for commit `61c733221630761e1dc04c61ad9106000b59fcf9`.

- LoopLabCore 14/14.
- Standard iPhone 13: 62/62 app unit + 23/23 UI.
- Compact iPhone 13 mini: 62/62 app unit + 23/23 UI.
- Total 184/184, 0 failures.
- Build #273's same-commit failure was a simulator process/background-assertion failure and did not reproduce on the exact-head rerun.
- Musical position remains an internal read-only projection from the audio sample timeline. No user-facing playhead is claimed yet.

## M04.4 — touch-only Live Jam base groove

This slice makes the full authored groove testable without pretending M03 sensing is ready.

- Keep the existing sensing Continue gate unchanged; it still requires true readiness.
- Add a separate Play without camera route from Readiness.
- The route starts the real eight-bar, 96 BPM deterministic Afro Groove through the single LoopAudioEngine owner.
- Live Jam shows actual local playback state and bar position from the M04.3 transport.
- Pause/Resume are explicit. Route exit stops playback. Backgrounding pauses. Interruption stops and requires explicit restart.
- Camera state is truthfully Off — touch only. No sensor value or signal-driven musical effect is invented.
- The controller rejects stale asynchronous preparation and keeps SwiftUI out of AVAudioEngine ownership.
- Build #277 is the first complete M04.4 regression and is pending.


### M04.4 pre-gate hardening — 2026-12-12

Source review stopped Build #277 before acceptance. The hardened commit `3b31a03d` adds one lazy app-owned `LoopAudioEngineOwner` shared by Sound Kit and Live Jam, and prevents a composition still preparing when the app backgrounds from later starting audio. Build #278 is the replacement full regression. Do not count #277 as evidence.


## Build #288 / #290 — M04.4 automated gate GREEN (2026-12-12)

- Build #288 is the unsigned Release ARM64 device artifact for the final M04.4 app source.
- Build #289 exposed only Swift 6 compile errors in the new audio activation-race test harness.
- Test-only commit 5ba3b2fd replaced async assertions with pre-awaited values and NSLock lock/unlock calls with scoped withLock usage.
- Build #290 passes the complete standard iPhone 13 and compact iPhone 13 mini Xcode test steps, including current audio-owner, transport, Live Jam, Sound Kit, accessibility and route/lifecycle coverage.
- Build #288 and Build #290 differ only by LoopAudioEngineOwnerTests.swift, so the published Release app source is identical to the green app source.
- Public Release IPA: https://livepersona.app/downloads/LoopLab-iOS-Build288-unsigned.ipa.
- Public SHA-256 verified: e0e54a9ce1ac4d3717a5c9242139dff54085834136126879f146c0aabec5c2b0.
- Physical iPhone listening/lifecycle remains mandatory: previews, three-track groove, bar 8→1 seam, pause/resume, background, interruptions/routes and 10–20 minute stability.


## M04.5 — real per-track mute controls (2026-12-12)

- Live Jam now exposes separate Mute/Unmute actions for percussion, bass and keys.
- The control changes the real AVAudioPlayerNode gain through the shared LoopAudioEngineOwner; it does not alter the authored Composition or transport clock.
- Muting a track leaves its player scheduled, so the sample-time transport remains truthful and synchronized.
- Muted state is owned by LiveJamAudioController and is reset for a new/restarted session; stale mute state cannot leak into another jam.
- Mute is available only while the groove is playing or paused.
- The lane remains visually open: no new card or meter is introduced. Muted authored steps are visually subdued and VoiceOver reports the track mute state.
- Unit coverage verifies real gain changes and that mute is ignored while inactive. UI coverage verifies all three actions and 44-point minimum hit targets.
- Full standard/compact CI regression is required before this slice is accepted.


## Build #294 — M04.5 per-track mute automated gate GREEN (2026-12-12)

- LoopLabCore: 14/14.
- Standard iPhone 13: 84/84 app unit tests + 24/24 UI tests.
- Compact iPhone 13 mini: 84/84 app unit tests + 24/24 UI tests.
- Total: **230/230 test executions, 0 failures**.
- The real Mute/Unmute controls therefore clear the automated standard + compact gate.
- This does not replace physical-iPhone listening: speaker/headphone balance, loop seam, route/interruption behavior and longer stability still require device evidence.

## M04.6 — real single-track Solo (2026-12-12)

### Interaction contract

- Each Live Jam lane exposes a compact Solo/Unsolo action beside Mute/Unmute.
- Only one track can be soloed at a time.
- Solo changes the real track gains through the existing shared audio owner; it does not pause, reschedule or fake the transport.
- Existing mute state remains independent. A muted soloed track stays muted; unsolo restores the mix according to the stored mute states.
- Selecting another track for solo transfers solo to that track without changing any mute state.
- Solo state resets on a new/restarted/stopped jam and never leaks into another session.
- Solo is ignored while playback is inactive.
- Non-solo lanes remain visible but are visually subdued while a solo is active.
- A separate lane “focus” state is intentionally deferred until selecting a lane exposes a real editing/detail task. Do not add decorative selection state.

### Acceptance

- Unit tests prove real playback gains, solo transfer, mute preservation and inactive-state rejection.
- UI tests prove all three Solo controls exist with 44-point minimum hit regions and truthful Solo/Unsolo labels.
- Standard and compact iPhone regressions, including AX3 audits, must pass before M04.6 is accepted.


## Build #297 — M04.6 single-track Solo automated gate GREEN (2026-12-12)

- Exact app commit: b3985610f794d0e69cebbefa36a05d06a4b8c860.
- LoopLabCore: **14/14**.
- Standard iPhone 13: **89/89 app unit + 24/24 UI**.
- Compact iPhone 13 mini: **89/89 app unit + 24/24 UI**.
- Total: **240/240 test executions, 0 failures**.
- Both Xcode test steps, screenshot export and artifact deployment completed successfully.
- This closes the automated M04.6 Solo gate only. Physical speaker/headphone listening, loop-seam, interruption/route and longer stability evidence remain open.
