# Milestone 01 — Live Jam feasibility and interaction contract

Status: **Started — specification and test plan prepared. No implementation or device proof is claimed yet.**  
Started: 2026-12-10.

## Objective

Prove that Loop Lab can behave like a musical instrument controlled by live SmartSpectra signals and deliberate user inputs — while producing coherent music that people want to replay.

This milestone reduces the two largest risks:
1. SmartSpectra's live physiological and facial outputs may not coexist reliably during expressive play.
2. Signal-driven changes may be technically real but musically weak, confusing or unpleasant.

## Scope

### A. One playable kit
- Afro Groove prototype palette.
- Three instrument roles: percussion, bass, keys/melody.
- 4/4, eight bars, provisional 96 BPM (~20 seconds).
- One authored chord progression and scale-safe melody vocabulary.
- Authored base patterns and a small number of variations/fills.
- Local audio using AVAudioEngine/AVAudioUnitSampler and original/licensed assets.

### B. Signal interpreter
- Parse SmartSpectra samples into app-owned timestamped events.
- Preserve confidence, stable flag and timestamps.
- Implement stale-sample handling, smoothing, event deduplication and session IDs.
- Never use mocked samples as contest evidence.

### C. First control mappings
- Pulse rate → bounded groove-density variation, not tempo equal to heart rate.
- Chest breathing trace → slow sustained-layer modulation.
- Stable HAPPY expression class → LIFT melodic variation (experimental).
- Stable SURPRISE expression class → SPARK percussion fill (experimental).
- Pulse-derived arterial-pressure trace → optional later accent/timbre mapping only if it adds value and is stable.
- Touch controls → user-directed kit/step/note/pattern edits.

### D. Physical-device coexistence experiment
Test:
1. pulse + breathing + expressions simultaneously;
2. body-rhythm capture first, then expression play while music continues;
3. body-rhythm value held/frozen at last valid state while expression commands operate in a second phase.

Select the mode that maintains honest signal quality and the best user experience. Do not force simultaneous inputs if they undermine measurement.

### E. Minimal UI
- A plain but intentional Live Jam prototype.
- Three instrument lanes.
- Real sequencer playhead.
- Visible, understandable confirmation when a valid input changes the music.
- Optional developer Signal Inspector with timestamps/confidence/stability.
- No final visual polish yet; this is a feasibility UI, not a product launch design.

## Implementation sequence

1. Create a native SwiftUI iOS 17+ app shell and pin the SmartSpectra Swift package version.
2. Verify exact SmartSpectra Swift package version and current APIs.
3. Verify SDK initialization, camera permission, front-camera session and real validationStatus on a physical iPhone.
4. Capture real pulse, breathing and expression samples; record only safe diagnostic metadata for tests, not raw camera frames or unnecessary physiological history.
5. Build the pure Swift signal interpreter and deterministic composition model.
6. Build the first local audio renderer and one kit.
7. Connect one real live signal to an audible change; then test remaining mappings individually.
8. Test expression commands with stable/confidence gates, cooldown and re-arm.
9. Test the three coexistence modes.
10. Add automated tests for mapping, staleness, deduplication, cooldown, session boundaries and deterministic composition.
11. Run CircleCI build/test and install on the physical iPhone.
12. Harden audio interruptions, camera interruptions, thermal/memory behaviour and UI responsiveness.

## Acceptance criteria

Milestone 01 is complete only when:
- [ ] A physical iPhone starts a real SmartSpectra session.
- [ ] At least one real live Presage signal is proven.
- [ ] At least one real signal causes an audible, visible musical change.
- [ ] Expression commands (if retained) use real SDK expression data, stable flag and confidence; no simulated command is used as proof.
- [ ] No repeated command fires while an expression is held.
- [ ] Base music remains coherent during warm-up and temporary signal loss.
- [ ] Different valid inputs produce distinguishable but musically coherent variations.
- [ ] A saved composition replays identically.
- [ ] Audio is free of obvious clipping, gaps, clicks and broken loop seams.
- [ ] No raw camera recording is stored by Loop Lab.
- [ ] Signal processing does not cause UI hitches or audio-thread blocking.
- [ ] Tests pass in CI and on-device results are recorded.

## Out of scope

- Additional genres beyond the first prototype kit.
- Cloud accounts, cloud sync or backend.
- Admin dashboard.
- Paid music APIs or AI music generation.
- Social network, public uploads or leaderboards.
- Full DAW editing.
- Production visual polish across every screen.

## Evidence to retain

- SDK version and package resolution.
- Physical device/iOS version.
- Which metrics were requested.
- Sanitized logs showing valid timestamps/confidence/stable flags.
- Screen recording of live signal causing an audible/visible change.
- Audio examples from different inputs.
- Unit-test results and CircleCI build URL.
- Known limitations and chosen fallback mode.
