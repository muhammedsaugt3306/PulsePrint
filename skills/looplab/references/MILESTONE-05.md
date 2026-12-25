# Milestone 05 — Live Jam signal-to-music integration

Status: **M05.6 AUTOMATED CI GREEN (`8de8fde548ab8cb29cad75a430382b15d677c664`, CircleCI Pipeline #520: `looplab-core` #284 SUCCESS, `looplab-ios` #285 267/267 iPhone 13 + 267/267 iPhone 13 mini = 534/534, 0 failures); PHYSICAL ACCEPTANCE OPEN.** All five requested SmartSpectra channels now have authored live musical paths (Pulse → Drums, Breathing rate → Keys phrase, Chest trace → Keys tone/filter, Abdomen trace → Bass expression/velocity/duration/syncopation, stable Happy/Surprise → temporary one-bar `LIFT`/`SPARK` events). Live Jam AX3 contrast/wrapping regressions from M05.5 are fixed and visually verified on both simulator screenshots. Genuine physical-iPhone listening, two-session differentiation, lifecycle/recovery, and SmartSpectra OAuth/App Attest proof remain mandatory before M05 acceptance.


## 2026-12-15 — Physical Build 310 feedback: three-state selector model rejected

Owner-device testing of Build 310 rejected the current musical result even though the automated gate is green. The audible problem is architectural: SmartSpectra mostly selects among a small pre-rendered vocabulary (three drum densities, three Keys arrangements and one continuous Keys filter). This can make separate real sessions feel like the same prepared song with superficial state changes. That is **not accepted** as the Loop Lab product destination.

Corrective contract:
- sensing-mode musical identity must be derived from accepted SmartSpectra history, not from a random JamSession UUID;
- the body-derived profile must materially affect authored rhythm, bass phrasing, melody contour/register, accents and timbre while preserving musical coherence;
- two materially different accepted signal histories must produce observably different musical-event sets under automated tests;
- the same accepted signal history must remain deterministic/replayable;
- the initial body fingerprint is a first corrective slice, not the end state: subsequent accepted live signals must continue to reshape the composition rather than only flip three labels;
- Live Jam UI must reduce explanatory copy and prioritize signal values, visible musical movement and the actual generated result.

Until this corrective path passes CircleCI **and** physical listening on iPhone, M05 remains open and Build 310 is not production acceptance.

## 2026-12-15 — Build 307 Live Jam gameplay rework

Physical owner feedback rejected the prior Live Jam presentation as too sequencer/debug-like: the 1–16 step counter moved too quickly, the three lane visualizations read as the same animation, audible output was not trustworthy, and the body-signal-to-music relationship was not obvious enough.

Exact app-source head ba23750fb9c49f83eac16df9a6f78c2064cad849 replaces that presentation with a signal-first performance surface:
- BODY → MUSIC is the primary sensing hierarchy;
- Pulse → Drums and Breath → Keys each show the real input state/value, current authored musical state and any truthful next-bar queued change;
- headline timing is Beat 1–4 rather than a fast Step 1–16 counter;
- Drums, Bass and Keys use distinct real-event visualizations, with Keys contour derived from actual MIDI notes;
- accepted body-driven changes produce a restrained lane/card reaction and an APPLIED move message; touch changes remain labeled as touch;
- audio startup now checks physical output route/volume and verifies the AVAudioEngine transport is actually advancing before the UI may claim Playing.

The exact head passed CircleCI run 5b7dbccd-7092-45bd-a389-1bca26c6ff03: LoopLabCore 21/21; iPhone 13 187 unit + 40 UI; iPhone 13 mini 187 unit + 40 UI = **475/475, zero failures**, with TEST SUCCEEDED on both device classes. A 44-pt pixel-rounding defect found during the first redesign regression was fixed by raising Live Jam Mute/Solo hit regions to 48 pt and rerunning the complete gate.

Unsigned ARM64 Release Build 307 was produced by package run 2e061c17-99b9-4768-8ae5-22266884e184. Public key-free IPA: https://livepersona.app/downloads/LoopLab-iOS-Build307-unsigned.ipa. SHA-256: 6e2ec563b88b9a17774be48f6d2112adfee55d37fedd784b3f3b843872c0b622. Inspection confirms AppIcon assets are present, the reusable SmartSpectra API-key field is empty and no Presage OAuth plist is bundled.

Build 307 remains a **physical gameplay/audio/sensing candidate**, not physical acceptance. The owner must verify audible groove output and the real camera → signal → queued musical move → visible/audible applied change on iPhone.

## 2026-12-15 — Build 306 accepted automated candidate

Exact app-source head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI run b3fd4739-0bde-4faa-9162-eb440ddf3498 with **475/475 tests, zero failures**: LoopLabCore **21/21**; iPhone 13 **187 app unit + 40 UI**; iPhone 13 mini **187 app unit + 40 UI**. Both Xcode device-class runs ended TEST SUCCEEDED.

This head includes the branded AppIcon, the corrected Camera Setup → Live Jam entry gate, the native Control Guide, and hardened async export-test waits. There are no placeholder destinations left in LoopLabApp/Sources.

Unsigned ARM64 Release **Build 306** was produced by package run 5120a413-c717-4cf5-94fd-aea0764da3be / job dc930882-076b-43c0-b8c8-9a125291d64e from the same exact app-source head. Public IPA: https://livepersona.app/downloads/LoopLab-iOS-Build306-unsigned.ipa. SHA-256: 6af9c2744d5f6359b538befbf360ec916107b2a809d047972dec8753d2664fce. Independent inspection confirms com.looplab.ios, version 0.1.0 (306), iOS 17+, ARM64, compiled AppIcon assets, empty reusable SmartSpectra API-key field, no Presage OAuth plist, and no signature. The public re-download matched the CI artifact byte-for-byte.

Build 306 is the current public key-free device candidate. For the owner's private physical SmartSpectra proof only, provision a separate local copy with the hidden-key provisioner and re-sign it privately. Do not upload or share the credentialed derivative.

Automated acceptance does **not** close physical sensing, listening, haptic, VoiceOver, visual, lifecycle or thermal gates.

Status: **AUTHORED GAMEPLAY/AUDIO AUTOMATED GATE GREEN; PHYSICAL ACCEPTANCE OPEN.** Exact head 9105ecde4cf37d77f741aba3b7064bc2d8a92959 passed CircleCI run b3fd4739-0bde-4faa-9162-eb440ddf3498: LoopLabCore **21/21**; iPhone 13 **187 app unit + 40 UI**; iPhone 13 mini **187 app unit + 40 UI** = **475/475, zero failures**. Both Xcode runs ended TEST SUCCEEDED. Genuine physical-iPhone listening and SmartSpectra signal-to-music proof remain mandatory before M05 acceptance.

## Objective

Make the music respond to actual live SmartSpectra inputs in a way users can hear, understand and intentionally play.

Read [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md) for the user-facing experience and [CORE-MUSICAL-INTERACTION-CONTRACT.md](CORE-MUSICAL-INTERACTION-CONTRACT.md) for the frozen musical semantics. Every accepted signal-to-music change must produce a truthful, concise on-screen explanation tied to the actual musical event; raw SDK callbacks must never be presented as completed effects.

## Core Live Jam behaviour

- The user chooses a kit and starting feel before capture.
- A complete authored Drums + Bass + Keys groove starts immediately; the user does not wait for sensor warm-up in silence.
- Drums, Bass and Keys share one transport, tempo, meter and harmonic context.
- Fresh, stable, validated pulse selects one authored Drums arrangement: Light / Steady / Full.
- Fresh, stable, validated breathing rate selects one authored Keys arrangement: Soft / Open / Lifted.
- Sensor-driven arrangement changes are applied at a bar boundary. Touch can deliberately choose the same authored states.
- Invalid, stale, unstable or unavailable signals do not invent a change; the coherent groove continues.
- Mute/Solo remains user-authoritative. A sensor may choose an arrangement but cannot unmute or unsolo a lane.
- The UI explains a musical consequence only after the audio/composition owner has accepted and applied or scheduled it.

## Post-physical-feedback interaction correction — 2026-12-14

The physical audition rejected gain-only / text-only causality as insufficient. The governing contract is [CORE-MUSICAL-INTERACTION-CONTRACT.md](CORE-MUSICAL-INTERACTION-CONTRACT.md): Drums/Bass/Keys form one synchronized authored composition; Light/Steady/Full are mutually exclusive states of the single Drums lane; Soft/Open/Lifted are mutually exclusive states of the Keys lane. A small level adjustment may accompany a change, but gain alone is not proof of a musical response.

SmartSpectra connection behaviour is governed separately by [SMARTSPECTRA-RELIABILITY-CONTRACT.md](SMARTSPECTRA-RELIABILITY-CONTRACT.md). Music and touch controls must stay responsive through network/API failure or biometric warm-up. A missing pulse/breath value never pauses the groove and must never be confused with an API connection failure.

## M05.1 — authored Drums and pulse path

The Drums path now uses real authored alternatives rather than a gain-only effect:

- Light / Steady / Full are authored, mutually exclusive percussion patterns for one Drums lane.
- Pulse is mapped through freshness, stability, confidence and SDK validation gates.
- A valid pulse change is queued and applied on the next bar boundary.
- Touch can select the same three patterns.
- The active Composition and visible pattern steps reflect the selected arrangement.
- Mute/Solo remains independent and authoritative.

## M05.2 — authored Keys breathing states — 2026-12-14

Implementation commits: `10a9774` (authored Keys implementation) and `eae121d` (test interaction correction).

Breathing now selects actual authored Keys events, not just a gain/filter level:

| Keys state | Authored arrangement |
|---|---|
| Soft | Three more-spaced, longer notes per bar; lower velocity |
| Open | The normal four-note phrase |
| Lifted | Six-note phrase with a higher melodic contour |

All variants remain inside the authored A-minor pentatonic note vocabulary and preserve the same session seed, tempo, meter, harmonic context and non-Keys events. The variants are deterministic; they do not generate arbitrary notes.

Implementation details:

- `KeysArrangement` defines Soft / Open / Lifted and the bounded composition input used to author each state.
- `AfroGrooveComposer` emits different Keys note events for the three breathing bands.
- `LoopAudioEngine` prepares the alternate Keys PCM buffers before playback and schedules their player nodes from the same transport start as Drums/Bass. Switching does not render audio on the real-time callback.
- Fresh, accepted breathing changes are queued by `LiveJamAudioController` and applied at the next bar transition. The active Composition and Keys lane projection are updated to the selected authored state.
- Touch controls expose Soft / Open / Lifted and use the same audio player/state vocabulary; deliberate touch selection takes effect immediately.
- The Live Jam controls expose selected state through VoiceOver and retain a 44 pt-plus hit region.
- Mute/Solo still owns audibility; changing a Keys arrangement never overrides a muted or soloed lane.

## M05.3 — signal history, diagnostics and independent validation — 2026-12-15

Implementation is in progress on branch codex/m05-signal-intelligence-20261215. This does not renumber or reopen accepted M05.1 Drums/pulse or M05.2 Keys/breathing work.

The slice adds bounded in-memory circular histories for all five requested channels (64 pulse, 64 breathing-rate, 1,350 chest trace, 1,350 abdomen trace, 90 expression samples), records SDK sample timestamps separately from app receive times, calculates observed sample/delivery rates and ages, and exposes per-channel quality statuses. Histories clear on session end and never include camera frames or disk persistence.

Validation is now per-channel: chestNotVisible blocks breathing rate and both breathing traces but preserves an otherwise valid pulse/expression sample; other non-OK SDK validation states block all requested channels. Missing validation remains closed. Live Jam only publishes rate/validation changes to SwiftUI; frame-driven trace/expression history does not trigger a full-screen redraw on every SDK update.

A Debug-only Signal Inspector is available from the Live Inputs heading. It shows all five actual channels, sample/delivery rates, ages, confidence/stability, bounded history counts and current music wiring. M05.4 updates the upper-chest route to a quality-gated Keys-filter experiment; abdominal trace and expression remain unconnected to live audio. Release builds exclude this inspector.

Automated unit/UI coverage has been added for bounded history, cadence separation, freshness, validation, missing/invalid data, session cleanup and the debug inspector. **CircleCI has not yet run on this implementation candidate.** Physical iPhone cadence and diagnostic verification remain open. Full scope and acceptance checklist: [M05.3-SIGNAL-INTELLIGENCE.md](M05.3-SIGNAL-INTELLIGENCE.md).

## M05.4 — upper-chest trace → Keys filter — 2026-12-15

Implementation candidate on branch codex/m05.4-chest-trace-20261215. The first trace-based musical path uses the upper-chest waveform only. The interpreter requires explicit SDK validation, a fresh/stable breathing-rate companion sample with confidence ≥40, finite ordered stable chest samples, a recent rolling window spanning approximately two breaths, and a fresh latest sample. It normalizes the unitless trace against its own robust percentile range, smooths it over 1.25 seconds, and maps it into a restrained Keys low-pass filter range.

The Keys base and alternate arrangement players each route through a matched EQ stage driven by the same normalized openness value. Filter changes do not alter authored note events, the pulse-driven Drums state, the breathing-rate-driven Keys arrangement, or Mute/Solo authority. Stale, invalid, blocked or stopped capture returns the filter to neutral. Trace processing remains outside the audio render callback; the 1 Hz task consumes only new history samples and the existing 10 Hz transport projection ramps the EQ parameter smoothly without increasing SwiftUI publication cadence.

Core and app-level tests cover normalization, scale/offset invariance, freshness, confidence, stability, missing validation, flat/insufficient data, neutral reset and bounded EQ control. CircleCI and physical-iPhone validation remain open. Full scope: [M05.4-CHEST-TRACE-MUSICAL-CONTROL.md](M05.4-CHEST-TRACE-MUSICAL-CONTROL.md).

## M05.5 — instrument voices, three palettes and Live Jam hierarchy — 2026-12-15

The product owner has expanded the palette scope to Afro Groove, Lo-Fi Room and Night Drive and asked for independent sound voices within the three top-level roles. The current implementation has one `SoundKit` (`.afroGroove`) and three starting feels (Chill/Bounce/Drive); these must not be misrepresented as three kits. The current renderer is fully procedural with no bundled audio assets.

M05.5 adds explicit voice identity to composition events, per-palette sound definitions and authored grammars, a hybrid local sample + synthesis renderer, and a time-ordered signal-to-music event timeline that preserves each accepted change across the eight-bar session. The Live Jam screen will keep Drums/Bass/Keys visible but move per-voice lanes and detailed controls into one focused editor at a time. Full architecture and acceptance: [M05.5-INSTRUMENT-VOICES-AND-PALETTES.md](M05.5-INSTRUMENT-VOICES-AND-PALETTES.md).

The first implementation slice is active on `codex/m05.5-instrument-voices-20261215`: explicit `InstrumentVoice` identity, backwards-compatible event decoding, the three-palette catalogue (Afro Groove playable; Lo-Fi Room/Night Drive planned), new Afro Groove shaker/conga voices, per-voice procedural timbres, controller voice projections and the focused Live Jam editor/compact input strip. Hidden Lo-Fi Room and Night Drive Core composers are now implemented with distinct voice grammars and body-profile variation; they are still intentionally unavailable in the product UI. New core/renderer/controller/UI tests are added. CircleCI and physical listening have not yet passed on this feature head. No additional kit should be shown as selectable until its real sound, composition, preview, export and replay paths are complete.

## Signal integrity and failure behaviour

- Only fresh, ordered, stable samples that pass SDK validation and the configured confidence threshold can influence music.
- Stale, duplicate, future, unstable, invalid-camera or low-confidence samples do not change the active arrangement.
- Breathing-rate changes are discrete arrangement choices, not a medical interpretation and not a claim that the app is measuring emotional state.
- M05.4 adds a quality-gated, unitless-normalized and smoothed upper-chest trace control for the Keys filter. It remains an implementation candidate until real-device signal and audibility tests pass. Abdominal trace remains a future experiment. Raw frame samples must never be sent directly to the audio engine.
- The base groove starts before sensor warm-up completes and remains coherent through signal loss.
- UI messages are tied to applied/scheduled audio state, not raw callbacks.
- Signal processing and buffer rendering remain off the audio render callback.

## M05.1/M05.2 baseline automated verification — GREEN

Exact tested head: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`
CircleCI run: `3806f3b6-3306-433d-b3fa-49f50ad14e75`
Workflow: `looplab-ios-validation` — **SUCCEEDED**.

- LoopLabCore: **21/21** passed.
- iPhone 13: **184/184 app unit + 39/39 UI** passed.
- iPhone 13 mini: **184/184 app unit + 39/39 UI** passed.
- Total: **467/467**, zero failures.
- Sound Kit light/dark contrast audits, selection continuity, instrument previews, Dynamic Type and touch-target checks passed on both simulator sizes.
- Live Jam, Readiness and Your Loop AX3 accessibility regressions passed on both simulator sizes.
- Both Xcode invocations ended `TEST SUCCEEDED`; CircleCI stored the standard and compact `.xcresult` bundles.


## Contest-proof Live Inputs surface

In sensing mode, Live Jam must expose a compact, non-medical proof of the real signal-to-music chain:

- Pulse value → Drums, only while the sample is fresh, stable and accepted.
- Breathing-rate value → Keys, only while the sample is fresh, stable and accepted.
- If a value is not ready, show **Finding pulse…** / **Finding breath…** rather than zero, a fixture or a stale number.
- Show one concise applied-effect message only after the composition/audio owner accepts or schedules the arrangement change.
- Do not expose confidence percentages, diagnoses, stress/emotion claims or raw physiological traces.
- LIFT/SPARK readiness or effects stay hidden unless their real expression-command owner is enabled and physical reliability has been proven.

## Physical-iPhone acceptance — OPEN

Use [M05-PHYSICAL-GAMEPLAY-PROOF.md](M05-PHYSICAL-GAMEPLAY-PROOF.md) as the single physical acceptance packet for **Build 304**.

A fresh unsigned Release ARM64 package from the latest green app source is built and publicly verified:

- Build: **304**; bundle `com.looplab.ios`; version `0.1.0`; minimum iOS `17.0`.
- Exact app-source commit: `875989d061dcec9eeb67513ac7e81df7c9ef2c11`.
- CircleCI validation run: `3806f3b6-3306-433d-b3fa-49f50ad14e75`.
- CircleCI device-package run: `a994722d-edcf-42a2-a7d3-82015d25f3b4`; job `9f20f57d-46e0-4478-ba69-75d40a24fcb6`.
- SHA-256: `739118f9a4087096e4c92fd70bce4ef444ffdc3e18b431884fd62c2f80984b1e`.
- Public IPA: [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa).
- The manifest says `smartspectra_credential=not-embedded` and `presage_oauth_configuration=not-embedded`; this package is suitable for physical touch-only/audio listening after re-signing, but **cannot prove live SmartSpectra capture**. Live proof requires a private locally signed OAuth/App Attest build with the registered Presage plist.

Simulator/CI evidence does not prove AVAudioEngine sound quality or real SmartSpectra causality. Before accepting M05, re-sign/install this exact package for touch-only audio checks, then build a credential-enabled package for genuine SmartSpectra checks, and verify on a physical iPhone:

1. Touch Soft / Open / Lifted while the groove is playing; confirm each state is audibly distinct.
2. With genuine SmartSpectra data, change breathing rate across the accepted bands; confirm the Keys phrase changes on the next bar, not mid-phrase.
3. Confirm Drums and Bass remain unchanged by a Keys-only breathing transition.
4. Confirm pulse selects Light / Steady / Full on a bar boundary.
5. Confirm no click, silence gap, doubled phrase, timing drift or loop-seam defect occurs at either lane transition.
6. Confirm Mute/Solo still wins over sensing and touch arrangement changes.
7. Confirm stale/invalid/lost signals leave a coherent groove playing and never announce a false effect.
8. Listen on the iPhone speaker and headphones; test route changes, interruption, background/foreground, longer playback, heat and battery.
9. Verify real signal warm-up, API/network failure and retry remain distinct and the touch-only path remains immediately playable.

Do not claim physical acceptance until the product owner has completed this listening/sensing check and the observations are recorded.

## Remaining acceptance criteria

- [x] Deterministic authored Drums and Keys states exist and are independently testable.
- [x] Pulse → Drums and breathing → Keys use freshness/stability/validation gates.
- [x] Sensor-driven changes are applied on musical boundaries.
- [x] Touch fallback uses the same authored pattern vocabulary.
- [x] Mute/Solo remains authoritative.
- [x] Invalid/stale signals never create fake changes.
- [x] The base groove starts before signal warm-up and continues through signal loss.
- [x] UI feedback is tied to accepted/applied audio state.
- [x] Standard + compact unit/UI/AX3 gates pass.
- [ ] Real physical SmartSpectra pulse/breathing signal causes repeatable audible and visible musical changes.
- [ ] The selected simultaneous/phased sensing mode is supported by physical-device evidence.
- [ ] Physical speaker/headphone listening, transitions, loop seams, interruption, thermal and battery checks pass.
- [ ] LIFT and SPARK are enabled only if real-device tests prove their reliability; otherwise they remain disabled/touch-only.

## Out of scope

Unvalidated facial controls, medical/emotional interpretations, arbitrary random music, raw physiological history persistence and cloud AI music generation.
