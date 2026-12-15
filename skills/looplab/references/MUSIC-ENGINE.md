# Loop Lab — music engine specification

> Current five-channel SDK inventory, live-use audit and proposed personalised musical mapping: [SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md](SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md).

Status: **M04 offline PCM/AVAudioEngine playback, M04.3 sample-time transport and M05 authored Drums/Keys live arrangements are implemented and cross-device CI-verified. Physical-iPhone sound-quality and genuine SmartSpectra listening remain open.**
Last reviewed: 2026-12-14.

## 1. Principle: constrained composition, not random generation

The engine creates coherent music from authored musical material. Signals influence a bounded set of choices; they do not generate arbitrary pitches, rhythms or chord changes.

The music must sound intentional before any sensor modulation. Live inputs should make meaningful audible changes without destroying musical coherence.

## 2. First prototype arrangement

Provisional technical target:
- 4/4 time.
- 8 bars.
- Approximately 20 seconds.
- 96 BPM starting tempo (prototype value only).
- One authored chord progression.
- One selected key/scale vocabulary.
- Three tracks: percussion, bass, keys/melody.

The exact key, progression, voicings, groove and sound assets require listening tests. Do not lock them based only on theory.

## 3. Instrument roles

### Drums / percussion
- Kick, clap/snare, shaker/hat and one or two hand-percussion voices.
- Authored base groove and a small number of compatible variations/fills.
- Pulse-rate mapping can select or weight groove-density variations.
- SPARK can trigger an authored fill if expression control is validated.

### Bass
- Notes selected from the chord tones or scale.
- Rhythm aligned with the kick and groove.
- Pulse influence may select between pre-authored bass rhythm variations, not arbitrary pitch changes.

### Keys / melody
- Sustained pad/keys and a small melodic motif.
- Notes restricted to the selected scale/chord vocabulary.
- Fresh, stable breathing-rate samples select one authored Keys arrangement: Soft / Open / Lifted.
- Soft is a sparser, longer-note phrase; Open is the normal four-note phrase; Lifted adds a denser, higher contour.
- Chest/abdominal breathing traces may shape filter/envelope/sustain slowly only after a separate physical-device experiment; they are not a substitute for the authored breathing-rate states.
- LIFT can introduce an authored melodic variation if expression control is validated.

## 4. Musical grammar

The composition engine owns:
- tempo and meter;
- key and scale;
- chord progression;
- bar/beat/step grid;
- base patterns for each track;
- variation patterns;
- fills and transitions;
- note vocabulary and voicings;
- dynamics and mix balance;
- deterministic session seed.

Rules:
- Every bass note must fit the current chord or an explicitly authored passing-note rule.
- Every melody note must fit the selected scale/chord vocabulary.
- Percussion variations must remain rhythmically compatible.
- Discrete changes happen on bar/beat boundaries.
- No unbounded tempo jumps.
- No unconstrained random notes.
- Randomness, if used for variation, is seeded and selects only from authored alternatives.
- Saved compositions preserve the exact arrangement/event data and seed.

## 5. Signal modulation

Initial hypotheses:
- Pulse rate: map to a small number of authored groove-density/variation states after confidence and freshness checks. Do not set song BPM equal to heart rate.
- Arterial-pressure trace: test subtle accent/timbre modulation only if the signal's quality and relationship to the sound are demonstrably useful. The trace is uncalibrated and unitless.
- Breathing rate: select one of the authored Soft / Open / Lifted Keys phrases after freshness, stability, confidence and SDK-validation checks. Apply the discrete state on a bar boundary.
- Chest/abdominal breathing trace: a separate future option for slow filter/envelope modulation after signal-quality and audibility testing. Smooth and normalize it; never map raw frame samples directly to audio.
- LIFT: pre-authored melody variation.
- SPARK: pre-authored percussion fill.

A/B test each mapping independently. Remove any mapping that cannot be heard, explained or measured reliably.

## 6. Local audio implementation

Preferred stack:
- AVFAudio / AVAudioEngine.
- AVAudioUnitSampler or an appropriate local sampler/synth implementation.
- Original recorded samples and/or original synthesis.
- Native audio export/share APIs.

No external music-generation API is required. Do not add Suno, Udio, cloud LLM music, or an external composition API to V1.

If using third-party sample libraries:
- verify the exact licence;
- confirm commercial use and redistribution inside an app are permitted;
- preserve attribution and licence notices;
- do not assume “free download” means redistribution rights.

Do not copy Akai MPC sounds, firmware, UI assets or proprietary sample libraries.

## 7. Audio architecture

Separate:
1. Signal adapter — parses SDK payloads into timestamped app-domain inputs.
2. Signal interpreter — confidence/freshness filtering and command recognition.
3. Composition model — musical grammar, tracks, patterns and events.
4. Sequencer/clock — schedules events against audio time.
5. Audio renderer — plays samples/synths and handles mixing/effects.
6. UI projection — displays track state and playhead without owning the audio clock.

The audio render thread must not perform camera work, network calls, SwiftUI updates, heavy allocations or blocking locks.

The UI must not receive every raw sensor frame. Publish coalesced, meaningful state changes.

## 8. Determinism and replay

A saved loop must retain enough information to reproduce it exactly:
- sound-kit version;
- tempo/meter/key/progression identifiers;
- pattern and variation choices;
- user edits;
- signal-derived musical decisions (not necessarily raw physiological streams);
- deterministic seed;
- composition version.

Do not persist raw physiological samples by default. Store only the minimal musical decisions needed to replay the user's chosen creation, subject to a privacy review.

## 9. Audio quality gate

Before calling the engine successful:
- make at least 10 loops from different test inputs;
- listen on iPhone speaker and headphones;
- compare against manually authored reference loops;
- ask at least five people unfamiliar with the project which results they would replay/share;
- check that signal changes are audible but not chaotic;
- check transitions, loop seams, clipping, loudness and mix balance;
- verify the base groove is enjoyable without live inputs;
- verify the same saved composition replays identically.

Reject sounds that are harsh, random, repetitive, muddy or obviously unfinished.


## 10. M04.1 implementation note — 2026-12-12

- Composition now carries an explicit bar count as well as tempo and meter.
- The app renderer creates deterministic offline PCM for percussion, bass and keys. It uses original procedural synthesis for the initial proof and emits one mono buffer per track.
- A single LoopAudioEngine owns AVAudioEngine and three AVAudioPlayerNode instances. The renderer runs before playback, outside the real-time render callback.
- This is a first playback architecture experiment, not an approved final sound palette. The original timbres must be listened to on a physical iPhone and may be replaced or supplemented with properly licensed samples.
- At the time of this M04.1 snapshot, the player looped complete prepared track buffers; the bar-accurate transport and live authored pattern changes were not yet implemented. Those gaps were closed by the later M04.3 and M05 slices below.
- This historical implementation note must not be read as the current playback state. Physical listening remains a separate acceptance gate.


## 11. M04.2 — one-bar instrument auditions (2026-12-12)

- Sound Kit audition uses the existing authored AfroGrooveComposer, fixed seed 0, one bar, 96 BPM and steady density. It does not generate arbitrary pitches or use live sensor data.
- The same deterministic one-bar composition is prepared once; LoopAudioEngine plays only the selected percussion, bass or keys AVAudioPlayerNode. The other players are stopped.
- Audition is a one-shot buffer, not a looping groove. The controller ends it after one bar (2.5 seconds), and the engine also stops on route exit, replacement, explicit cancel, Continue or interruption.
- SoundKitPreviewController is app-coordinator-owned, lazily creates the engine only on user action, generation-guards asynchronous preparation and exposes idle/preparing/playing/retryable-failure states.
- This is an instrument audition, not the Live Jam transport or a bar-accurate playhead. Full-loop playback and M05 live signal scheduling remain separate.
- The first procedural sounds must be auditioned on a physical iPhone speaker and headphones before the sound palette is accepted.


## M04.2 completion and lifecycle hardening

- Preview duration is no longer represented by a fixed sleep timer. The audio engine owns the end-of-preview signal through AVAudioPlayerNode's data-played-back callback.
- Completion is marshalled to the main actor before stopping nodes and deactivating the audio session, avoiding player stop calls from the audio callback.
- One playback generation prevents late completion from a replaced or interrupted preview from mutating the new preview state.
- ScenePhase backgrounding and route exit both stop preview; interruptions and output-route removal never auto-resume.


## 12. M04.3–M04.6 — transport and track controls

- `LoopAudioEngine` owns AVAudioEngine and the AVAudioPlayerNode instances; `LoopAudioEngineOwner` is the shared lazy owner used by Sound Kit and Live Jam.
- The transport position is projected from the audio player's sample time/frame position, not a wall-clock timer or camera timestamp.
- Live Jam exposes the real current bar/step and authored per-track event positions.
- Mute and Solo control actual track audibility while preserving the underlying composition and independent mute/solo state.
- Pause, Resume, backgrounding, route exit and interruption remain explicit lifecycle states; audio never silently auto-resumes after an interruption.

## 13. M05.1/M05.2 — synchronized authored signal variations (2026-12-14)

Exact cross-device source gate: `eae121da5329063f204aa206737be9661900ea18`; CircleCI run `775af0cc-7599-48e7-9186-91ee5a877b80`; Core 21/21, iPhone 13 171 app unit + 39 UI, iPhone 13 mini 171 app unit + 39 UI, **441/441 with zero failures**.

### Pulse → Drums

- The single Drums lane has authored Light / Steady / Full states. Exactly one is audible at a time.
- Fresh, stable, validated pulse selects a bounded density. The controller queues the new state and applies it on the next bar.
- Touch can choose the same state. Mute/Solo remains authoritative.

### Breathing rate → Keys

- `KeysArrangement` has Soft / Open / Lifted states. The composer emits distinct deterministic note events for each: three sparse/long notes, four normal phrase notes, or six notes with a higher contour.
- All states remain inside the authored scale vocabulary and preserve Drums/Bass events, tempo, meter, seed and harmonic context.
- The audio engine pre-renders the alternate Keys PCM buffers before playback. All variant player nodes are scheduled from the same transport start; a state switch only selects the prepared player/buffer and does not render on the real-time callback.
- Fresh breathing changes are queued and switched on the next bar. Deliberate touch selection uses the same authored state vocabulary and applies immediately.
- The active Composition and visible Keys steps are updated to match the selected phrase so the result/save path does not describe a different arrangement from the one played.

### Quality and physical gate

- Deterministic tests prove that Soft/Open/Lifted produce different Keys events while Drums/Bass remain unchanged. Controller tests cover bar-boundary sensing, immediate touch selection, invalid/stale rejection and Mute authority.
- AX3 light/dark and full unit/UI suites pass on standard iPhone 13 and compact iPhone 13 mini.
- This does not prove audible quality. Physical listening must confirm clean transitions, no clicks/gaps/double notes, a stable loop seam, coherent mix, and actual SmartSpectra causality on the device speaker and headphones.
