# Milestone 01 — Live Jam feasibility and interaction contract

Status: **In progress. Pure Swift core prototype committed; 14 tests authored; CI execution result pending; live SDK/audio proof still outstanding.**  
Started: 2026-12-10.  
Latest update: 2026-12-10.

## Objective

Prove that Loop Lab can behave like a musical instrument controlled by live SmartSpectra signals and deliberate user inputs — while producing coherent music that people want to replay.

This milestone reduces the two largest risks:
1. SmartSpectra's live physiological and facial outputs may not coexist reliably during expressive play.
2. Signal-driven changes may be technically real but musically weak, confusing or unpleasant.

## Completed in this milestone

### Pure Swift core prototype
A platform-independent Swift package now exists at LoopLabCore/.

Implemented:
- timestamped signal sample model with stable/confidence/freshness gating;
- pulse-to-bounded-groove-density mapping (prototype configuration only);
- normalized breathing control model for a sustained-layer automation parameter;
- expression classification gate for LIFT and SPARK with stable flag, configurable confidence threshold, timestamp ordering, cooldown and neutral re-arm;
- deterministic Afro Groove composition model;
- three instrument roles: percussion, bass, keys;
- authored 4/4, eight-bar pattern grammar with a provisional A-minor-centred progression and scale-safe melody vocabulary;
- seeded selection among authored pattern alternatives;
- LIFT melody variation and SPARK percussion fill;
- keys filter-openness automation events.

### Test result
- Swift 6.2.1 on Linux.
- 14 Swift unit tests are authored, covering unstable/stale/future/low-confidence samples, expression command gating/re-arming, deterministic composition, authored variation selection and signal-driven groove changes.
- GitHub Actions workflow was added at .github/workflows/looplab-core.yml. Run 48439977737 was queued at the time this status was recorded; its result must be checked before claiming the tests pass.
- No verified test pass is claimed until the CI result is successful.

Even a passing core test suite does not prove AVAudioEngine playback, iOS compilation, SmartSpectra integration or live Presage signal behaviour.

## Remaining scope

### A. One playable kit
- Afro Groove prototype palette.
- Three instrument roles: percussion, bass, keys/melody.
- 4/4, eight bars, provisional 96 BPM (~20 seconds).
- One authored chord progression and scale-safe melody vocabulary.
- Authored base patterns and a small number of variations/fills.
- Local audio using AVAudioEngine/AVAudioUnitSampler and original/licensed assets.

### B. SmartSpectra integration
- Verify exact SDK version and API signatures.
- Request only needed metric bundles.
- Verify camera permission, front-camera session and real validationStatus on physical iPhone.
- Capture real pulse, breathing and expression samples.
- Convert SDK payloads to app-owned timestamped domain events.

### C. Real signal-to-audio path
- Connect at least one real signal to an audible change.
- Verify breathing modulation.
- Verify LIFT/SPARK with actual expression scores.
- Test whether face expression play can coexist with reliable pulse/breathing.

### D. Physical-device coexistence experiment
Test:
1. pulse + breathing + expressions simultaneously;
2. body-rhythm capture first, then expression play while music continues;
3. body-rhythm value held/frozen at last valid state while expression commands operate in a second phase.

Select the mode that maintains honest signal quality and the best user experience. Do not force simultaneous inputs if they undermine measurement.

### E. Audio renderer
- Implement AVAudioEngine/AVAudioUnitSampler playback.
- Use original or correctly licensed sound assets.
- Schedule notes and automation against an audio clock.
- Ensure signal updates never block the render thread.
- Test loop seams, clipping, transitions and audio interruptions.

### F. Minimal UI
- A plain but intentional Live Jam prototype.
- Three instrument lanes.
- Real sequencer playhead.
- Visible, understandable confirmation when a valid input changes the music.
- Optional developer Signal Inspector with timestamps/confidence/stability.
- No final visual polish yet; this is a feasibility UI, not a product launch design.

## Next implementation sequence

1. Add the iOS app target that consumes LoopLabCore.
2. Pin the SmartSpectra Swift package version and verify current API signatures.
3. Integrate the SDK and prove live camera metrics on physical iPhone.
4. Build the AVAudioEngine renderer for the authored event/automation model.
5. Connect real pulse/breathing/expression data to the mapper.
6. Verify one real signal produces an audible and visible change.
7. Test expression commands with stable/confidence gates, cooldown and re-arm.
8. Run the three coexistence modes.
9. Add CircleCI macOS build/test workflow.
10. Harden audio/camera interruptions, thermal/memory behaviour and UI responsiveness.

## Acceptance criteria

Milestone 01 is complete only when:
- [x] Pure Swift core package created.
- [ ] GitHub Actions reports all 14 core unit tests passing on Swift 6.2.1/Linux.
- [ ] iOS app target builds.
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

## Important prototype caveats

- The 55–120 BPM pulse mapping bounds and 75% expression threshold used in tests are test configuration values, not approved product thresholds or medical interpretation.
- The normalized breathing control is an app-domain abstraction. The SDK adapter must derive it from valid samples and be tested; raw SDK values must not be passed directly to audio.
- The current composer creates structured events and automation metadata. It does not yet render or play audio.
- The chord progression and sound palette are provisional and require listening tests.

## Out of scope
- Additional genres beyond the first prototype kit.
- Cloud accounts, cloud sync or backend.
- Admin dashboard.
- Paid music APIs or AI music generation.
- Social network, public uploads or leaderboards.
- Full DAW editing.
- Production visual polish across every screen.
