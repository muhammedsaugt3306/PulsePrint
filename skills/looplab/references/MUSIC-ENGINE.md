# Loop Lab — music engine specification

Status: Prototype specification; M04.1 offline PCM renderer and AVAudioEngine playback owner are implemented but not yet CI-verified or physically auditioned.  
Last reviewed: 2026-12-10.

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
- Breathing trace may shape filter/envelope/sustain slowly.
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
- Breathing trace: smooth and map to a slow parameter on the sustained layer (e.g. filter openness or envelope/swell). Do not map raw frame samples directly to audio.
- Breathing rate: optional slow phrase/variation selector.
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
- The current player loops complete prepared track buffers. Note tails that cross the loop boundary wrap into the next buffer start. A bar-accurate transport clock/playhead and live signal-driven note changes or bar-boundary buffer replacement are not implemented yet; these remain M04/M05 work.
- The engine is not connected to production UI; no playback is claimed until device verification passes.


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
