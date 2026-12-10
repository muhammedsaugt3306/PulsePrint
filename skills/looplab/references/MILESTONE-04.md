# Milestone 04 — Local audio engine and first sound kit

Status: Planned; may proceed in parallel with M03 only for isolated audio work.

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
