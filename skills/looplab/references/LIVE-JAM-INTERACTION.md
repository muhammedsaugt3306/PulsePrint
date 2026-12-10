# Live Jam — input semantics and interaction contract

Status: Product interaction model approved; all sensor mappings remain subject to physical-iPhone validation.  
Last reviewed: 2026-12-10.

## 1. Do not confuse the input types

SmartSpectra does not emit generic hand gestures. Loop Lab has three input families:

### A. Physiological signals (SmartSpectra)
- Pulse rate.
- Pulse-derived arterial-pressure trace (uncalibrated, unitless; not a blood-pressure value).
- Chest and abdominal breathing traces.
- Breathing rate.

These are measurements over time, not user gesture commands.

### B. Facial detections/classifications (SmartSpectra)
- Facial expression scores for supported expression classes.
- An expression-level stable flag and timestamp.
- Blink detection.
- Talking detection.
- Face landmarks.

These are SDK detections, not proof of a person's real emotion or intent.

### C. Touch controls (Loop Lab)
- Tap a sound pad to preview a sound.
- Tap a sequencer step to add/remove an event.
- Tap a melody pad to add a scale-safe note.
- Swipe between patterns.
- Hold a track to solo/mute.
- Use transport controls.

These are ordinary app gestures and are not supplied by SmartSpectra.

## 2. Live Jam model

The user chooses the kit before capture. When Live Jam begins, the music engine immediately starts a complete authored base groove. It does not wait silently for the SDK's longer measurement windows.

Valid signals then influence specific musical parameters. Changes are smoothed or quantized to a bar/beat boundary. The music remains coherent when a signal is warming up, temporarily invalid or unavailable.

## 3. Proposed signal-to-music mapping

These are hypotheses to test, not SDK features or guaranteed effects.

| Input | Proposed musical role | Constraints |
|---|---|---|
| Pulse rate | Selects/weights a bounded groove-density variation | Never map one heartbeat to one drum hit; no direct BPM = pulse rate; smooth and quantize changes |
| Pulse-derived arterial-pressure trace | Optional subtle percussive accent/timbre modulation | Only if stable/fresh and audibly useful; unitless trace is not blood pressure |
| Chest breathing trace | Slow modulation of a sustained keys/pad layer (filter/envelope/phrase swell) | Confidence-gated, low-pass/smoothed; never chase raw frame noise |
| Breathing rate | Optional slow phrase/variation selector | Wait for valid confidence; no fabricated values |
| Stable HAPPY expression class | **LIFT**: introduce a pre-authored melodic variation | Stable flag, confidence gate, edge-trigger, cooldown, re-arm |
| Stable SURPRISE expression class | **SPARK**: trigger a pre-authored percussion fill | Stable flag, confidence gate, edge-trigger, cooldown, re-arm |
| Touch | Direct user composition/arrangement actions | Use only when the phone can remain stable; prefer post-capture editing if touch degrades camera quality |

No facial class is labelled as a user's actual emotion. The tutorial teaches the action names LIFT and SPARK; the app's internal mapping uses SDK expression categories only as control signals.

## 4. Expression command recognition

The SDK returns an Expression containing:
- stable — whether the expression detection is considered stable;
- timestamp — detection timestamp;
- scores — expression type and confidence distribution (confidence is 0–100).

Loop Lab must not fire a command from a single noisy frame.

Proposed app-level gate:
1. Receive a new expression sample.
2. Require SDK stable == true.
3. Require the selected expression's confidence to exceed a threshold calibrated through physical-device tests. Do not invent a universal threshold in advance.
4. Require the selected class to remain dominant across a short stability window or consecutive samples.
5. Emit one command only on a new stable transition.
6. Apply a cooldown to prevent repeated fills.
7. Re-arm only after a stable neutral/other state or a clearly completed command cycle.
8. Ignore stale, out-of-order and duplicate timestamps.

The exact stability window, confidence threshold and cooldown are implementation parameters to tune with real device tests. Expose them to tests, not normal users.

## 5. Physiological signal handling

- Consume only fresh, timestamped SDK samples.
- Respect confidence and stable flags where supplied.
- A rate array being empty on one update does not mean capture stopped.
- Keep the latest valid value until its explicit freshness policy expires.
- Smooth continuous parameters; do not send every raw sample directly to the audio engine.
- On temporary invalidity, hold the last valid value briefly and ease back to a neutral authored value. Do not create new sensor events.
- Clear samples when a session truly ends or a new session starts.
- Reject events from an earlier session generation.

## 6. Facial expression versus breathing quality

This is a critical feasibility test. Deliberate facial movement may alter camera/PPG/breathing quality or validation state. SmartSpectra also recommends stable positioning and avoiding talking/movement during combined measurement.

Test these modes on the physical iPhone:
- A. Pulse + breathing + expressions simultaneously.
- B. Body-rhythm capture first, then expression play while music continues.
- C. Body-rhythm value held/frozen at last valid state while expression commands operate in a second phase.

If expressions repeatedly invalidate breathing or pulse, do not force simultaneous operation. Choose the mode with the best real user experience and honest signal proof. Keep the music playing through phase transitions.

## 7. Teaching the controls

First-run tutorial should teach one action at a time:
- “Your rhythm shapes the groove.”
- “Your breathing shapes the sustained sound.”
- “Try LIFT” (only if expression controls are enabled).
- “Try SPARK” (only if expression controls are enabled).

Show immediate, honest feedback:
- command name;
- what changed musically;
- short audio/visual confirmation.

Do not show “Happy” or “Surprised” as a diagnosis or mood statement. Do not shame users if an expression is not detected. Offer touch alternatives and a skip/disable option.

## 8. Audio/UI timing

- Sensor events are not audio-clock events.
- Convert inputs to normalized domain events on a non-audio processing queue.
- Schedule discrete changes at the next safe beat/bar boundary.
- Smooth continuous modulation.
- Do not block the audio render thread, allocate large objects there, or call SwiftUI from it.
- Publish a coalesced UI state at a modest rate; do not redraw the whole screen for every SDK frame.
- The playhead follows the audio clock, not camera frame timing.

## 9. Acceptance criteria

- A live signal is visibly and audibly connected to its named musical action.
- No action fires from unstable/low-confidence expression samples.
- A held expression does not repeat-trigger.
- The same input sequence produces the same command sequence.
- Different valid input sequences produce meaningfully different but musical results.
- Temporary signal loss never creates fabricated events.
- The base groove continues without signal input.
- Users can understand the control mapping without reading a technical manual.
- Physical-device tests establish whether facial commands and breathing can coexist.
