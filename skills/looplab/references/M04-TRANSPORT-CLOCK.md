# M04.3 — Audio-clock transport foundation

Status: AUTOMATED GATE PASSED — Build #274 exact-head cross-device regression green; physical playback verification remains.
Date: 2026-12-12.

## Goal

Give the existing deterministic full-loop player a truthful musical position derived from audio time, so later Live Jam changes can be quantized to bars without using SwiftUI timers or wall-clock guesses.

## Scope

- Preserve the shared AVAudioTime start already used for percussion, bass and keys.
- Capture the prepared composition timing and exact rendered frame count.
- Project AVAudioPlayerNode sample time into loop iteration, bar index, beat index, loop/bar/beat progress and frames until the next bar.
- Cache the last full-loop position on pause.
- Return no full-loop position for one-shot Sound Kit audition playback.
- Keep interruption behaviour non-resuming and do not fabricate transport after stop.
- Keep the implementation internal to Core/Audio; no playhead UI is added in M04.3.

## Boundary rule

The renderer's exact frame count is authoritative. Bar boundary N is:

    round(frameCount * N / bars)

Beat boundaries are distributed the same way inside the current bar. This keeps the projector aligned with the actual prepared buffer even when duration × sample rate produces a non-integer theoretical frame count.

## Tests

- Transport starts at loop 0 / bar 0 / beat 0.
- An exact bar boundary advances to the next bar with zero bar progress.
- Meter beat projection is deterministic.
- A full loop wraps to bar 0 and increments loop iteration.
- Uneven frame counts use deterministic rounded boundaries.
- Negative sample time is clamped to transport start.
- A configuration whose frame count does not match composition timing is rejected.

## Explicitly not claimed

- No user-facing playhead yet.
- No live buffer replacement or note scheduling yet.
- No SmartSpectra-to-audio connection.
- No physical-device synchronization or sound-quality acceptance until tested on the release IPA.


## Build #274 verification

- Commit: `61c733221630761e1dc04c61ad9106000b59fcf9`.
- LoopLabCore: 14/14.
- Standard iPhone 13: 62/62 app unit tests and 23/23 UI tests.
- Compact iPhone 13 mini: 62/62 app unit tests and 23/23 UI tests.
- Total: 184/184 including LoopLabCore.
- Build #273's simulator launch/termination failure did not reproduce on the exact same source.
- This closes the automated M04.3 gate only. Physical synchronization, pause/resume feel and loop seams still require the Release IPA on an iPhone.
