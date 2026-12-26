# SmartSpectra Input Inventory & Personalised Music Mapping

**Date:** 2026-12-15
**Status:** Source audit complete; mapping proposal for the next gameplay/audio slice. No new sensor-to-audio behaviour is claimed as implemented by this document.
**Pinned SDK:** Presage SmartSpectra Swift 3.5.0.

## 1. Direct answer: what is requested today?

The app requests **five SmartSpectra metric channels across three input families**:

| # | SDK output path | Input family | Current Loop Lab model | Current audio use |
|---:|---|---|---|---|
| 1 | metrics.cardio.pulseRate | Cardio / rhythm | pulseRate | Yes — currently selects one of three Drums density states |
| 2 | metrics.breathing.rate | Respiration | breathingRate | Yes — currently selects one of three Keys arrangements |
| 3 | metrics.breathing.upperTrace | Respiration | chestTrace | M05.4 quality-gated Keys-filter control implemented; physical-device validation pending |
| 4 | metrics.breathing.lowerTrace | Respiration | abdomenTrace | Collected/accumulated; not yet mapped to audio |
| 5 | metrics.face.expression | Facial expression | expression | Parsed into scores; not yet connected to the Live Jam audio controller |

The three requested metric families are:
1. Cardio: one channel.
2. Respiration: three channels.
3. Facial expression: one channel.

The facial-expression stream contains eight mapped classifications: happy, surprise, neutral, sad, angry, fear, disgust, and contempt. These are SDK classifications with confidence scores, not proof of a user's actual emotional state.

**Five requested channels does not mean five gestures.** The SDK does not provide generic hand-gesture recognition. Loop Lab's taps, holds and swipes are app-owned touch interactions, not SmartSpectra inputs.

The wider SDK has blink-related capability, but Loop Lab does not request it in the current configuration. Face landmarks, HRV, EDA and arterial-pressure trace are also not part of the current five-channel request.

## 2. Separate metrics from supporting SDK state

These are important, but they are not additional musical input channels:

- validationStatus: capture/position/quality gate. It determines whether samples can be trusted; it should not generate notes or musical events.
- processingStatus and error: lifecycle and failure state.
- imageOutput: SDK-owned camera preview image, not a biometric metric.
- SDK timestamps, confidence and stable flags: metadata attached to samples, not separate inputs.

A source configuration requesting a metric is not proof that a physical iPhone has received a fresh, valid sample for it. Real OAuth/App Attest/device payload proof remains a separate acceptance gate.


## 2.1 SDK cadence, warm-up and measurement quality (verified against current official docs)

The installed app pins SmartSpectra-Swift **3.5.0**. Presage's current official Swift guide documents two distinct update behaviours:

| Input | SDK behaviour | Musical timing consequence |
|---|---|---|
| Pulse rate | Rolling average over a 12-second analysis window in the v3.5.0 SDK guide; event/cycle-driven updates, not a 30 Hz stream | Use new timestamped values to adjust groove energy/tempo subtly. Do not expect one new pulse-rate value per frame or equate one BPM with song BPM. |
| Breathing rate | 30-second average in the v3.5.0 guide; event/cycle-driven updates | Use it for phrase-level decisions and gradual changes, not frame-by-frame note generation. |
| Upper/lower breathing traces | Frame-driven near camera cadence; SDK callbacks rate-limited to about 30 Hz. Their stability is inherited from the breathing-rate verdict, with no independent confidence score. | Preserve a bounded recent sample history and extract a smoothed envelope/phase; never drive audio directly from raw frame noise. |
| Facial expressions | Frame-driven near camera cadence; SDK callbacks rate-limited to about 30 Hz. Each sample has a timestamp, stable flag and confidence scores across eight classes. | Smooth score distributions, require stable persistence, then schedule musical changes on safe musical boundaries. |
| Blink/talking | Binary frame-driven detections when requested | Treat as edge events with refractory/debounce and optional user-controlled use; never fire repeatedly while a detection remains true. |
| HRV | 60-second beat-to-beat statistics; confidence is zero until its window fills | Optional slow session-level texture control, not a fast live trigger. |

**Official-document discrepancy to resolve on device:** the v3.5.0 Swift guide describes pulse as a 12-second average with a 40–110 BPM operating range. The current pulse model card (model version d205a6f0, dated 2026-11-06) describes a 10.6-second ECG comparison window and 40–180 BPM range. The v3.5.0 guide describes a 30-second breathing window; the current breathing model card says approximately 45 seconds of uninterrupted capture and a 4–40 BrPM range. Until verified against the actual installed runtime, do not hard-code the disputed upper/lower physiological limits or assume the shortest warm-up is sufficient.

Published model-card performance, at the specified confidence threshold and 80% sample return rate:
- Pulse: MAE 0.37 BPM, RMSE 0.69 BPM at confidence >= 97; validation used 118 subjects and 413 videos.
- Breathing: MAE 0.38 BrPM, RMSE 0.70 BrPM at confidence >= 79; validation used 93 subjects and 184 videos.

These are aggregate validation results for returned samples, not guarantees for every user/session.

**Trace quality note:** the current breathing model card reports higher correlation for the upper chest waveform than the lower abdominal waveform (at confidence >= 0: 0.795 versus 0.614; at confidence >= 80: 0.857 versus 0.643). Therefore, the upper trace is the stronger first experiment. Treat abdomen trace as experimental until its stability and audible usefulness are confirmed on our physical devices. The face-analysis documentation lists its outputs but does not provide a comparable numeric accuracy score for the eight expression classes; do not invent one. The pulse model card reports material differences in high-confidence sample return across skin-tone groups and lighting; physical-device testing must include diverse participants and real indoor lighting.

Capture constraints:
- Keep sustained camera input at roughly 25 fps minimum; target 30 fps.
- Pulse tolerates a relatively stable handheld camera, but breathing rate and chest/abdomen traces require a stationary camera.
- Keep one unobstructed, centred face; include upper chest; include the waistline for lower abdominal trace.
- Use even, steady lighting. Avoid talking, large movement, dark clothing and high-contrast tight stripes during breathing capture.
- Use SDK stable state, confidence, timestamps and validation feedback; do not infer validity merely because a numeric value exists.

References:
- [Presage Swift metrics guide](https://presagetech.com/docs/smartspectra-sdk/swift/metrics)
- [Presage measurement-quality guide](https://presagetech.com/docs/smartspectra-sdk/measurement-quality)
- [Presage data types](https://presagetech.com/docs/smartspectra-sdk/data-types)
- [Pulse model card](https://presagetech.com/model-cards/pulse-rate/)
- [Breathing model card](https://presagetech.com/model-cards/breathing/)

## 2.2 Additional SDK capabilities not requested by the current app

The current app explicitly requests only five channels: chest breathing, abdomen breathing, breathing rate, pulse rate and expressions.

The SDK's face metric bundle can additionally request:
- Blinking: binary detected/stable/timestamp event.
- Talking: binary detected/stable/timestamp event.
- Face landmarks: 478 x/y landmark coordinates.

The cardio bundle can additionally request:
- HRV: 60-second statistics (RMSSD, mean NN, SDNN and Baevsky index).
- Relative arterial-pressure waveform: waveform shape only, not blood pressure.

These are optional candidates, not a mandate to enable everything. Blink/talking could become carefully debounced interaction events; landmarks could support validated head-motion controls; HRV could influence a slow session texture. The waveform must be evaluated for signal quality and audible utility. Add one capability at a time and prove its contribution without degrading the existing channels.

## 3. Current implementation audit

The app configuration requests SmartSpectraConfig.breathingMetrics + [pulseRate, expressions]. The adapter consumes all five output arrays. The M05.3 implementation now retains the latest accepted sample and a bounded in-memory history for each channel; see [M05.3-SIGNAL-INTELLIGENCE.md](M05.3-SIGNAL-INTELLIGENCE.md).

The current live audio controller, however, uses only:
- Pulse rate → Drums density: Light / Steady / Full.
- Breathing rate → Keys arrangement: Soft / Open / Lifted.

The upper chest trace now has an M05.4 quality-gated Keys-filter mapping candidate; physical-device audibility and signal-quality proof remain open. The lower abdominal trace remains diagnostic-only. Expression scores are mapped into the Loop Lab domain, and a core ExpressionCommandGate exists with tests, but the gate is not currently invoked by the live audio controller. LIFT/SPARK are therefore not live, audible SmartSpectra commands today.

Current personalization is too coarse:
- The pulse mapper collapses the accepted range into three states.
- The breathing mapper collapses the accepted range into three states.
- The session seed currently chooses only two authored base-pattern variants (seed modulo 2). Combined with three pulse states and three breathing states, that is at most 18 coarse combinations before touch edits; it is not a distinct response for every measured input trajectory.

As a result, different measured values can land in the same state and produce the same lane arrangement. A different sensor reading does not currently guarantee a distinct audible response.

## 3.1 Source-level gaps found in the current implementation

M05.3 now preserves bounded circular sample histories rather than discarding all but the latest sample. Each record retains its SDK timestamp, app receive time, value, confidence when supplied, and stable flag. Capacities are 64 pulse samples, 64 breathing-rate samples, 1,350 upper-chest samples, 1,350 abdominal samples and 90 expression-score samples. All histories remain in memory and are cleared when the capture session ends.

The Live Jam audio controller still:
- Reads only pulse rate and breathing rate for actual musical changes.
- M05.3 did not connect chest trace, abdomen trace or expression observations to an audio parameter; M05.4 adds the first chest-trace Keys-filter experiment.
- Uses per-channel validation: CHEST_NOT_VISIBLE blocks breathing rate and both breathing traces while allowing otherwise valid pulse/expression samples; other non-OK SDK validation states block all requested channels. Missing validation remains a closed gate.
- Uses a three-second maximum age in the existing music mapper/controller. M05.3 diagnostics separately measure each channel's sample cadence, app delivery cadence, sample age and delivery age. The diagnostic stale thresholds are heuristics only and must not silently replace the production music gate.
- Uses a pulse normalization range of 55–120 BPM, while current official SDK/model documentation has inconsistent operating ranges. Replace this only after runtime measurements and physical-device calibration.
- Uses only three percussion-density states, three keys arrangements and two base pattern variants.

M05.3 also separates high-frequency data capture from SwiftUI publication. Trace and expression samples are retained in the ignored in-memory accumulator; the observable UI snapshot publishes only when pulse, breathing rate or validation changes. The Debug-only Signal Inspector refreshes at 1 Hz and exposes actual sample counts, rates, ages, confidence/stability and bounded recent values without persisting them.

The generic sensing notices still appear after 8 and 20 seconds. Those are UI notice thresholds, not proof that an individual metric is ready. The new per-channel diagnostics distinguish inactive, awaiting validation, waiting for sample, blocked, unstable, low-confidence, future, stale and accepted samples.

The app's current ExpressionCommandGate is a useful tested starting point, but it is not connected to the live audio controller. It currently maps only stable, sufficiently confident happy/surprise transitions to LIFT/SPARK and uses neutral to re-arm. It does not yet turn the full eight-score distribution into musical expression.

## 4. Proposed input taxonomy and musical roles

The following is the proposed next mapping. It is deliberately constrained to authored musical material; raw sensor values must never produce arbitrary notes or unstable audio.

### A. Cardio / rhythmic energy — Pulse rate

**Primary role:** percussion movement.

Use fresh, stable, validated pulse samples to influence more than a three-way preset:
- Groove density and subdivision.
- Shaker/hat activity and accent placement.
- Kick/clap accent strength or velocity within authored limits.
- Optional bass rhythmic emphasis, provided it remains harmonically and rhythmically compatible.

Do not set musical BPM equal to pulse BPM. Do not map one heartbeat to one drum hit. Smooth the input, apply hysteresis, and commit discrete pattern changes at bar boundaries.

### B. Respiratory pace — Breathing rate

**Primary role:** melodic phrase behaviour.

Use the breathing-rate stream to influence:
- Phrase density and note spacing.
- Note duration / sustain.
- Phrase contour or octave/register choice from the kit's authored vocabulary.
- The transition between sparse, open and lifted phrases, with finer intermediate control where the signal quality and audible result justify it.

This is a musical control, not a health interpretation.

### C. Upper respiratory movement — Chest trace

**Primary role:** sustained Keys/pad expression.

After signal-quality and physical-device testing, use the upper trace as a slow, smoothed control for a musical parameter such as:
- Keys filter openness / brightness.
- Pad swell or envelope.
- A subtle phrase-level timbral change.

Do not expose the raw trace as a health graph. Do not send frame-rate trace noise directly to the audio renderer.

### D. Lower respiratory movement — Abdominal trace

**Primary role:** low-frequency musical movement.

After the same validation, investigate a separate, audible-but-subtle control such as:
- Bass note sustain or envelope.
- Low-end warmth / resonance.
- A restrained bass accent or phrase emphasis.

The chest and abdominal traces may be correlated. Before enabling both simultaneously, measure their stability, correlation and effect on the music. If they do not produce clearly distinguishable, useful controls, prefer one reliable trace over two redundant controls.

### E. Facial-expression events — Expression scores

**Primary role:** optional deliberate musical commands, not continuous mood control.

The SDK's eight classifications are not eight commands. Initial app-owned command candidates remain:
- Stable, sufficiently confident happy transition → **LIFT**, an authored melodic variation.
- Stable, sufficiently confident surprise transition → **SPARK**, an authored percussion fill.
- Stable neutral can re-arm the command gate.
- Other classifications do not trigger a musical action in this first mapping.

Commands must be edge-triggered, timestamp-ordered, stability/confidence-gated, cooled down and re-armed. Thresholds and stability windows must be calibrated with real iPhone data. Never label the person as happy, angry, sad, fearful, etc.

Only expose these controls after the app-level gate is connected to the real live audio owner and physical testing proves reliable detection without unacceptable degradation of pulse/breathing capture.

### E.1 Eight expression-score sound-design hypotheses

These are internal composition mappings, not statements about a user's emotional state. The app should use the stable score distribution across categories, not switch on a single noisy top label. The first audible effect should be small and authored; repeated or sustained classifications must not generate repeated fills.

| SDK classification | Initial musical dimension to explore |
|---|---|
| Happy | Brighter timbre and an ascending melodic variation |
| Surprise | A one-shot percussion fill or melodic ornament |
| Neutral | Stable home motif and return to the core groove |
| Sad | Longer, more spacious melodic phrasing |
| Angry | Sharper articulation and more pronounced percussion accents |
| Fear | Restrained, sparse arrangement and suspended musical tension |
| Disgust | Muted, clipped or staccato texture |
| Contempt | Syncopated response and contrasting melodic articulation |

These associations are creative hypotheses only. They must be A/B tested with listeners, softened when scores are ambiguous, and never surfaced as a diagnosis or claim about the person's feelings. The SDK documentation provides expression probabilities and stability metadata, but not a comparable numeric accuracy result for these eight classes.

### F. Touch — deliberate user performance

Touch is not an SDK metric. It is the user's explicit creative control:
- Tap to choose an arrangement or instrument.
- Hold/drag to shape a supported parameter.
- Mute, solo, restart, pause and finish.
- Direct touch alternatives for LIFT/SPARK.

Touch should remain available when camera sensing is unavailable. A deliberate touch action should be labelled as Touch, not falsely attributed to SmartSpectra.

## 5. How every person's jam becomes meaningfully different

The goal is **signal-responsive individuality**, not arbitrary randomness and not a different song generated from unconstrained data.

Use three layers:

1. **Shared musical identity:** Afro Groove retains its authored key/scale vocabulary, harmonic progression, instrument roles and coherent eight-bar form.
2. **Session identity:** a richer deterministic seed chooses from a broader set of authored rhythmic, bass and melodic alternatives. The current two-pattern seed choice is too narrow.
3. **Live personal performance:** the user's actual time-series of accepted pulse, breathing rate, chest trace and abdominal trace changes several independent musical dimensions over the eight bars. Stable expression commands may add deliberate one-off events.

Two people with different signal trajectories should be able to produce audibly different loops even when their readings fall inside the same broad category. Conversely, replaying a saved loop must reproduce the same result; it must not re-read the camera or randomly change the saved composition.

A sensible implementation combines:
- Session-relative musical normalization where justified by signal quality.
- Continuous, bounded controls for expressive parameters.
- Authored discrete alternatives for major changes.
- Smoothing, hysteresis, stale-data rejection and bar-quantized transitions.
- Deterministic recording of the accepted musical decisions so the finished loop can be replayed exactly.

Do not promise that every two people will always produce completely different music. The acceptance requirement is that different valid input trajectories have a measurable, audible influence and are not collapsed into the same three presets.

## 5.1 The three engineering pillars

### Pillar 1 — Sensor truth and reliability

Build a per-channel signal-quality pipeline:
- Preserve timestamps, confidence, stable state, validation feedback and measured inter-sample intervals.
- Maintain short, bounded in-memory ring buffers for frame-driven traces and expression scores; do not persist raw video or biometric histories.
- Calibrate actual callback cadence, warm-up, confidence thresholds and stale-sample expiry on physical iPhones.
- Distinguish requested, received, warmed-up, valid, fresh and musically applied.
- Keep a touch-only path playable when any sensor is unavailable.
- Add a local diagnostic overlay for testing: sample age/cadence, confidence/stability, validation hint, and the exact musical parameter changed. No fake values and no hidden telemetry.

### Pillar 2 — A genuinely responsive authored music engine

Retain the three understandable top-level groove and phrase identities, but expand each into several authored variations and independent musical dimensions:
- Session seed chooses from a larger authored library of drum, bass and keys motifs.
- Pulse influences bounded groove energy: subdivision, hat/shaker activity, accents and bass rhythm. A subtle bounded tempo adjustment is a later engine task, not a direct pulse-to-BPM mapping.
- Breathing rate influences phrase density, note spacing, sustain and contour.
- Chest trace influences a smoothed Keys/pad envelope or filter movement.
- Abdomen trace influences a separate, subtle bass envelope/low-end parameter only if it is sufficiently reliable and not redundant with chest trace.
- The full expression-score vector can blend authored timbral/phrase choices. Stable transitions can additionally trigger one-shot LIFT/SPARK-style events. No classification is displayed as the user's true emotion.
- Blink/talking/HRV are evaluated as optional later inputs, not automatically enabled.
- Major pattern decisions land on bar/phrase boundaries; continuous controls are smoothed and bounded. All notes stay in the authored key/scale and chord vocabulary.

Different valid input trajectories should create measurably different performances, including when they fall inside the same former three-state band. Do not promise every pair of users will always produce different compositions. Preserve a shared musical identity and avoid random, incoherent note generation.

### Pillar 3 — Replayable proof and contest-ready experience

- Start a coherent, session-seeded groove immediately; let sensor channels warm up in parallel rather than blocking music for 30–45 seconds.
- As each real channel becomes valid, visibly identify it as ready and introduce its musical influence. Never fake a value or announce an effect before the audio owner applies it.
- Record the resulting musical decisions/events in the composition, not raw camera video or raw biometric time-series.
- Save, replay and remix the exact resulting loop without requiring the camera to run again.
- Demo the complete chain: camera → genuine SmartSpectra sample → quality gate → mapped musical decision → visible lane reaction → audible authored change → finished loop → replay/remix.
- Keep a touch-only fallback so the app remains a game even if the camera is unavailable.

## 6. Proposed implementation order

1. Add tests and instrumentation for all five SDK channels, including freshness, stability, timestamp ordering, validation and missing-data behaviour.
2. Expand the composition model to support richer authored variations and bounded expressive parameters.
3. Replace the three-state-only pulse mapping with a multi-dimensional rhythmic mapping.
4. Expand breathing-rate influence beyond a three-preset Keys selector.
5. Experiment with chest trace → Keys timbre/envelope on a physical iPhone.
6. Experiment with abdominal trace → Bass envelope/low-end movement; assess correlation with chest trace.
7. Connect the existing expression gate to the actual Live Jam audio controller for LIFT/SPARK, only after device validation.
8. Record accepted musical decisions in the finished composition so local save/replay/remix preserves the user's exact performance.
9. Add A/B audio tests and physical-device listening tests across genuinely different input trajectories.

## 6.1 Physical-device experiment matrix before enabling new mappings

Run the same controlled test with multiple physical iPhones, camera positions and lighting conditions:
1. Capture a stable baseline, then change one input at a time while the music plays.
2. Log timestamps and inter-sample intervals to establish real cadence for each channel.
3. Compare pulse changes with Drums changes; compare breathing changes with Keys phrase changes.
4. Compare chest/abdomen traces with actual visual movement and determine whether they are sufficiently independent.
5. Compare stable expression-score transitions with one-shot musical events; test talking, head movement and expression ambiguity.
6. Test signal loss, low light, movement, camera interruption, app backgrounding, audio route changes, heat and battery.
7. Verify saved playback exactly reproduces the captured musical result without live sensing.

Only enable a mapping in production after it is repeatable, audible, musically coherent and does not harm capture reliability.

## 7. Acceptance requirements

- All five requested SDK metric channels are accounted for in the adapter and covered by tests.
- The app distinguishes requested, received, fresh, valid and musically applied data.
- A missing/invalid channel never creates a fabricated signal or event.
- Different pulse values within the same old broad band can still create a controlled audible difference where quality permits.
- Different breathing trajectories can alter phrase behaviour without destabilising the groove.
- Chest and abdomen traces have separate, proven musical effects before both are enabled.
- Expression commands fire only on validated transitions; a held expression never repeats.
- No facial classification is presented as a user's true emotion.
- The same captured input sequence and seed produce the same composition decisions.
- Saved-loop replay works without starting SmartSpectra.
- Physical iPhone tests demonstrate visible and audible causality on speaker and headphones, with no clipping, clicks, timing drift, broken loop seam or excessive thermal/battery cost.
- Touch-only playback remains complete and enjoyable.

## 8. Files audited

- LoopLabApp/Sources/Core/Sensing/SensingModels.swift
- LoopLabApp/Sources/Core/Sensing/SmartSpectraSensingService.swift
- LoopLabApp/Sources/Core/Sensing/SensingSnapshotAccumulator.swift
- LoopLabApp/Sources/Core/Audio/LiveJamAudioController.swift
- LoopLabCore/Sources/LoopLabCore/SignalModels.swift
- LoopLabCore/Sources/LoopLabCore/Composition.swift
- LoopLabApp/Sources/Core/Audio/LoopAudioEngine.swift
- skills/looplab/references/LIVE-JAM-INTERACTION.md
- skills/looplab/references/LIVE-JAM-EXPERIENCE.md
- skills/looplab/references/MUSIC-ENGINE.md
- skills/looplab/references/CHALLENGE.md
