# ADR 0004 — Offline PCM rendering for the first local audio prototype

Date: 2026-12-12  
Status: Accepted for the M04.1 prototype; subject to physical listening and performance review.

## Context

Loop Lab already has a deterministic, authored eight-bar composition model. M04 needs to turn it into local audio without introducing camera, network or audio-render-thread work into the composition path. The first prototype has three instrument roles: percussion, bass and keys/melody.

The project does not yet have an approved soundbank or sample library with verified commercial redistribution rights. The first audio proof must not silently assume that a downloadable soundfont or sample pack is safe to ship.

## Options considered

1. AVAudioUnitSampler with a bundled soundbank. This offers conventional MIDI instrument playback and voice management, but requires a soundbank choice, licence review, sample-loading policy and physical timbre evaluation.
2. A custom AVAudioSourceNode renderer. This allows continuous sample-accurate synthesis and modulation, but puts real-time DSP, voice management and allocation discipline directly on the audio callback.
3. Offline PCM rendering followed by AVAudioPlayerNode playback. This creates deterministic track buffers before playback, avoids synthesis and allocation on the render callback, and supports simple looping and independent track gain. The trade-off is that live note-level changes need a future bar-boundary buffer-swap strategy.

## Decision

For M04.1, render the current Composition into three deterministic mono PCM buffers using original procedural synthesis. A single LoopAudioEngine owns one AVAudioEngine and one AVAudioPlayerNode per instrument track. Rendering occurs in a detached preparation task; playback uses looped prepared buffers.

The first timbres are explicitly prototypes, not final sound-quality approval. AVAudioUnitSampler or properly licensed recorded samples may replace or augment them after comparative listening.

## Consequences

- Composition carries an explicit bar count so audio duration does not depend on the final event position.
- Each track can be muted or gain-adjusted independently through the single playback owner.
- The renderer can be tested deterministically without camera, network or audio hardware.
- The current design does not yet support live note-level edits in an already scheduled loop. M05 must design and test safe bar-boundary updates.
- Physical iPhone playback, interruption/route tests, loop-seam listening and the ten-loop quality gate remain mandatory before M04 is complete.
- The engine is not connected to production UI until these gates pass.


## M04.2 audition extension — 2026-12-12

The renderer's one-bar output is also used for instrument audition. SoundKitPreviewController requests a deterministic one-bar composition at 96 BPM and LoopAudioEngine schedules only the selected track's AVAudioPlayerNode without looping it. The controller owns the 2.5-second audition lifetime, rejects stale preparation completion, and stops on route exit, replacement, cancellation or interruption. This does not add a Live Jam transport clock or imply that the procedural timbres have passed physical listening review.
