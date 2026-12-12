# ADR 0005 — Project full-loop transport from the audio timeline

Date: 2026-12-12
Status: Accepted for M04.3 implementation; physical playback verification remains required.

## Context

M04.1 can render and loop a deterministic composition, and M04.2 can audition individual tracks. The remaining engine foundation needs a stable bar/beat position for future Live Jam changes. A SwiftUI Timer, Date, or wall-clock counter would drift from the sound and would make M05 changes visually plausible but musically late or early.

LoopAudioEngine already schedules all three full-loop players against the same AVAudioTime host start. AVAudioPlayerNode can report player time in samples from that actual audio timeline.

## Decision

Add an internal LoopTransportConfiguration and pure LoopTransportProjector. LoopAudioEngine asks the percussion player for its current AVAudioPlayerNode sample time while the full loop is playing, then projects that sample position into loop iteration, zero-based bar, zero-based meter beat, progress values and frames remaining until the next bar.

The projector uses the renderer's exact frame count. Bar and beat boundaries are rounded deterministically from that exact buffer length so projection cannot accumulate wall-clock drift.

No SwiftUI view owns or advances transport time. Preview playback does not expose full-loop transport. Paused full-loop playback returns the last captured transport position; stop and interruption do not fabricate progress.

## Consequences

- M05 can quantize future changes to a real musical bar boundary instead of a UI timer.
- The three full-loop tracks continue to share one scheduled AVAudioTime start.
- The first transport API is read-only; it does not yet replace buffers or schedule live variations.
- Unit tests can verify boundary math without audio hardware.
- Physical iPhone playback is still required to verify audible synchronization, pause/resume and loop seams.
