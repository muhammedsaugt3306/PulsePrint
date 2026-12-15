# Audio core

This module owns local music rendering and playback. It has no camera, SmartSpectra, network, persistence or SwiftUI dependencies.

## Responsibilities

- CompositionAudioRenderer converts a deterministic LoopLabCore.Composition into three offline-rendered mono PCM tracks: percussion, bass and keys.
- LoopAudioEngine is the single owner of AVAudioEngine, its three AVAudioPlayerNode instances and the active AVAudioSession configuration.
- PCM rendering happens away from the audio render callback. The callback is not used for synthesis, sample decoding, allocation or UI publication.
- Track and master gains are controlled through the playback owner, not from SwiftUI views.
- Live Jam Keys base/variant players each have a matched low-pass EQ stage. A bounded, smoothed control changes their cutoff from the main-actor audio owner; raw sensing samples never enter the renderer or audio callback.

## Current prototype sound design

The first pass uses original procedural synthesis for kick, clap, closed/open hat, bass and electric-piano-like keys. This avoids unverified third-party sample licences while the musical arrangement and playback path are being evaluated. It is a prototype timbre, not a claim of finished Afro Groove sound quality.

The renderer preserves the composition's bar count, tempo and meter. It uses the 16-step-per-bar grid already authored by LoopLabCore and creates a deterministic loop buffer for each track.

## Playback lifecycle

1. A caller supplies a Composition to LoopAudioEngine.prepare.
2. The deterministic PCM renderer runs in a detached user-initiated task.
3. The main-actor owner creates the AVAudioPCMBuffer objects and retains them for playback.
4. Explicit play starts the audio session and loops all three prepared tracks.
5. Pause/resume and independent track/master gain changes remain owned by the engine.
6. An interruption or removal of the active output route does not trigger surprise playback. The next explicit Play starts a clean loop.

The engine is not yet wired into the production navigation or Live Jam UI. No screen is allowed to imply that music is playing until the real playback path is connected and verified.

## Tests

CompositionAudioRendererTests verifies loop duration, track output, deterministic samples, finite bounded output and invalid input rejection. Physical-device listening, interruption/route testing and the ten-loop quality review remain M04 acceptance gates.


## Preview completion

The Sound Kit audition path does not use a fixed wall-clock sleep to guess when audio ends. LoopAudioEngine receives the data-played-back callback, hops to the main actor, stops the player/engine and then notifies the preview controller. The callback generation protects newer previews from stale completion.
