# Milestone 05 — Live Jam signal-to-music integration

Status: **ACTIVE CANDIDATE — post-physical-feedback gameplay/reliability gate GREEN; authored Keys breathing states + genuine physical-iPhone SmartSpectra listening proof remain mandatory before M05 acceptance.** Exact head `f39253d` passed CircleCI run `102ac64a-c817-4e75-a129-ba3d61afc921`: Core 20/20 + iPhone 13 170 unit/39 UI + iPhone 13 mini 170 unit/39 UI = **438/438, 0 failures**.

## Objective
Make the music respond to actual live SmartSpectra inputs in a way users can hear, understand and intentionally play.

Read [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md) as the user-facing interaction contract. Every accepted signal-to-music change must produce a truthful, concise on-screen explanation tied to the actual musical event; raw SDK callbacks must never be presented as completed effects.

## Core Live Jam behaviour
- User chooses a kit before capture.
- A complete authored base groove starts immediately; the user does not wait for sensor warm-up in silence.
- Valid signal data influences a bounded musical parameter or authored variation.
- Changes are smoothed or quantized to musical boundaries.
- When signals are invalid or temporarily unavailable, music continues with a coherent neutral pattern.
- Every meaningful change has a concise explanation, e.g. “Your rhythm added a busier percussion pattern.”

## Post-physical-feedback interaction correction — 2026-12-14

The physical audition rejected gain-only / text-only causality as insufficient. The current correction is governed by [CORE-MUSICAL-INTERACTION-CONTRACT.md](CORE-MUSICAL-INTERACTION-CONTRACT.md): Drums/Bass/Keys form one synchronized authored composition; Light/Steady/Full are mutually exclusive authored states of the single Drums lane; pulse changes real percussion patterns; breathing must progress toward authored Soft/Open/Lifted Keys states rather than volume-only proof.

SmartSpectra connection behavior is governed separately by [SMARTSPECTRA-RELIABILITY-CONTRACT.md](SMARTSPECTRA-RELIABILITY-CONTRACT.md). Music and touch controls must stay responsive through network/API failure or biometric warm-up. A missing pulse/breath value never pauses the groove and must never be confused with an API connection failure.

Current gameplay/audio candidate through exact automated head `f39253d` has advanced beyond the earlier gain-only Drums proof: Light / Steady / Full are real authored mutually exclusive percussion variants; the selected variation changes the audible percussion node and active Composition rather than merely changing gain; touch can choose the same three states; valid pulse can schedule authored density changes on musical boundaries; Mute/Solo remains authoritative. Chill/Bounce/Drive provide distinct synchronized starting feels and the eight-bar authored composition develops across phrases instead of repeating one bar unchanged. Live Jam/Readiness/Sound Kit pass the standard + compact AX3 light/dark gates. **Breathing is still gain-based in the current engine and must be upgraded to authored Soft/Open/Lifted Keys states before this milestone is musically complete.** This remains an active candidate, not accepted M05 physical evidence.

## M05.1 first end-to-end candidate — 2026-12-14

Local implementation commit: `e15d7a2`; explicit sensing-restart follow-up: `5d16b87`. These are candidate commits, not accepted physical-device evidence.

The first slice deliberately chooses a low-risk, judge-verifiable path before a larger live-buffer/pattern refactor:
- only fresh, stable samples with SDK validation `.ok` and the configured confidence threshold can affect music;
- pulse uses the existing `SignalToMusicMapper` to select sparse / steady / driving energy and applies the resulting bounded Drums gain only on a bar transition;
- stable breathing rate selects one of three bounded Keys energy levels;
- invalid, stale, unstable or poorly validated inputs make no musical claim and do not change the mix;
- user Mute/Solo remains authoritative over sensing;
- **LIVE INPUTS** shows fresh real values only; otherwise it says **Finding pulse…** / **Finding breath…**;
- an applied-effect message and restrained blue lane cue appear only after the audio controller actually changes an audible track;
- no confidence percentage, diagnosis, emotion claim or fake fixture value appears in the production proof surface.

The current M05.1 candidate is an end-to-end causal proof, not the final musical sophistication target. After real-device signal quality is proven, evaluate true authored percussion pattern-density switching and chest-trace Keys modulation on musical boundaries. Do not add that larger synchronization refactor before physical SmartSpectra evidence shows it is worth the complexity.

Deterministic controller coverage added for:
- pulse waiting for the next bar before affecting Drums;
- fresh stable breathing affecting Keys;
- stale/unstable samples doing nothing;
- invalid camera validation doing nothing;
- Mute preserving user control while retaining the bounded sensing value for later unmute.

## Initial mapping contract
- Pulse rate → bounded groove-density variation; never set track tempo equal to heart rate or create one beat per heartbeat.
- Chest breathing trace → slow modulation of the sustained keys layer, after SDK quality checks and normalization.
- Breathing rate → optional slow phrase selector only if it adds a distinct, testable musical benefit.
- Arterial-pressure trace → optional later accent/timbre experiment only if it is stable and musically meaningful; never label it blood pressure.
- Stable HAPPY expression classification → app-defined LIFT command, introducing an authored melodic variation.
- Stable SURPRISE expression classification → app-defined SPARK command, triggering an authored percussion fill.
- Touch → deliberate sound preview, step/note edit, pattern selection, mute/solo and transport.

## Expression command safeguards
- Require SDK stable == true and calibrated confidence threshold.
- Use a short stability window, timestamp ordering, edge-triggering, duplicate suppression, cooldown and re-arm.
- A held expression must not repeat-trigger.
- Only teach LIFT/SPARK if real-device testing confirms reliability.
- Do not call SDK classifications proof of actual emotion.
- Provide touch alternatives and an option to disable expression controls.

## Coexistence experiment
Test and compare:
1. pulse + breathing + expressions simultaneously;
2. body-rhythm capture first, then expression play while music continues;
3. body-rhythm value held briefly while expression play operates in a second phase.

Choose the mode that gives the best signal integrity and experience. If facial movement repeatedly degrades breathing/pulse, use phased control instead of pretending simultaneous capture works.

## Contest-proof UI requirement
Sensing-mode Live Jam must include a compact, non-medical **Live inputs** proof surface backed only by fresh stable SDK data. The first candidate should show:
- Pulse value → Drums;
- Breath value → Keys;
- optional LIFT/SPARK readiness only when the real expression-command owner is armed.

When a musical change is actually accepted/scheduled, show one short applied-effect message and restrained emphasis on the affected track. If a signal is not ready, show “Finding pulse” / “Finding breath”; never show zeros, fixtures, confidence percentages or health interpretation. This is both user feedback and judge-verifiable SmartSpectra proof.

## Acceptance criteria
- [ ] A real live signal causes a repeatable audible and visible musical change.
- [ ] A judge can see the real live input and affected musical role without opening a diagnostics screen.
- [ ] The UI explains the musical consequence only after the composition/audio layer accepts and applies or schedules it.
- [ ] Base groove starts before signal warm-up completes.
- [ ] Different valid input patterns create distinguishable but coherent arrangements.
- [ ] Invalid/stale signals never create fake changes.
- [ ] LIFT and SPARK work from real SDK data if enabled.
- [ ] A held expression does not fire multiple commands.
- [ ] Chosen simultaneous/phased operating mode is supported by physical-device evidence.
- [ ] Touch controls remain usable and accessible.
- [ ] Audio continues coherently through brief signal loss.
- [ ] Signal events never block the audio render thread.

## Out of scope
Unvalidated facial controls, medical/emotional interpretations, arbitrary random music and cloud AI generation.
