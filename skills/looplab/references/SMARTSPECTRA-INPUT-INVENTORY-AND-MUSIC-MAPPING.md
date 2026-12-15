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
| 3 | metrics.breathing.upperTrace | Respiration | chestTrace | Collected/accumulated; not yet mapped to audio |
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

## 3. Current implementation audit

The app configuration requests SmartSpectraConfig.breathingMetrics + [pulseRate, expressions]. The adapter consumes all five output arrays and the snapshot accumulator retains the latest accepted timestamp for each channel.

The current live audio controller, however, uses only:
- Pulse rate → Drums density: Light / Steady / Full.
- Breathing rate → Keys arrangement: Soft / Open / Lifted.

The upper and lower breathing traces are retained but not connected to an audio parameter. Expression scores are mapped into the Loop Lab domain, and a core ExpressionCommandGate exists with tests, but the gate is not currently invoked by the live audio controller. LIFT/SPARK are therefore not live, audible SmartSpectra commands today.

Current personalization is too coarse:
- The pulse mapper collapses the accepted range into three states.
- The breathing mapper collapses the accepted range into three states.
- The session seed currently chooses only two authored base-pattern variants (seed modulo 2). Combined with three pulse states and three breathing states, that is at most 18 coarse combinations before touch edits; it is not a distinct response for every measured input trajectory.

As a result, different measured values can land in the same state and produce the same lane arrangement. A different sensor reading does not currently guarantee a distinct audible response.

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
