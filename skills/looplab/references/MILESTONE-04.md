# Milestone 04 — Local audio engine and first sound kit

Status: **ACTIVE — M04.1 implementation added; full regression Build #254 is on hold before worker start, so compile/test and physical playback verification are pending. Work remains isolated from M03 camera capture.**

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
- The engine is not wired to the production UI. No screen or product state claims playback yet.
- This first slice does not expose a bar-accurate transport clock, playhead or live note-level sequencer. AVAudioPlayerNode owns timing for the prepared loop buffer; a controllable musical clock and safe bar-boundary update strategy remain open M04/M05 work.

### Architecture evaluation

The first proof uses offline-rendered PCM buffers with one AVAudioPlayerNode per track rather than starting with AVAudioUnitSampler or a custom real-time AVAudioSourceNode. For the current fixed authored eight-bar loop, this keeps synthesis and memory allocation outside the render callback, gives deterministic replay and straightforward track gain, and avoids an unverified soundbank licence. The trade-off is that live note-level edits are not yet scheduled into an active loop; M05 must evaluate safe bar-boundary replacement/variation. AVAudioUnitSampler remains an option if listening tests show the original timbres or polyphony are insufficient.

### Verification still required

- Bitrise compile and renderer tests on the current branch.
- Physical-iPhone playback of all three tracks; no simulator build is accepted as sound-quality proof.
- Listening and iteration on the iPhone speaker and headphones, including loop seam, clipping, balance and harshness.
- Route changes, interruptions, explicit stop and restart behaviour.
- Ten different loops and the full M04 quality review.
