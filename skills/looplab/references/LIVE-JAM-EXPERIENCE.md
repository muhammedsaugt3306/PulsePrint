# Live Jam Experience — gameplay, instruments and signal feedback

Status: **Approved interaction contract. The real Live Jam stage, authored Drums/Keys states and touch fallback are implemented and cross-device CI-verified; final visual approval and physical SmartSpectra/audio acceptance remain open.**
Last updated: 2026-12-14.
Implementation ownership: M04 audio previews and playback; M05 signal-to-music interaction; M06 final screen design and visual refinement.

## 1. Product promise

The user should feel that they are **playing a musical instrument with their live rhythm, expressive actions and touch** — not watching a camera scanner or a health dashboard.

The core loop is:

1. The user chooses a musical world and hears the instruments before committing.
2. The user gives informed camera consent and positions the iPhone.
3. Live Jam starts a complete, authored groove immediately.
4. Real, valid SmartSpectra signals influence specific parts of the music.
5. The screen explains the musical consequence at the moment it actually happens.
6. The user can intentionally add, edit, replay and finish musical ideas.
7. The result is a loop worth keeping, replaying, remixing or sharing.

The app must remain enjoyable when sensing is warming up, unavailable or disabled. A missing signal never leaves the user staring at a spinner or a silent screen.

## 2. Signal truth — what the app can and cannot recognise

Do not describe every input as a gesture.

### Current M03 requested metrics

The current app-owned SmartSpectra configuration requests:
- Chest breathing.
- Abdominal breathing.
- Breathing rate.
- Pulse rate.
- Facial expressions.

The current configuration does **not** request blinking, talking, face landmarks, HRV, EDA or arterial-pressure trace. M03 has linked and configured the SDK, but production UI does not yet start capture; real-device signal proof remains outstanding.

### Supported input families

| Input family | What it means in Loop Lab |
|---|---|
| Pulse rate | A measured signal that can influence a bounded groove-density or percussion-variation choice. It is not a drum clock. |
| Chest/abdominal breathing traces | Slow, smoothed modulation of the sustained keys layer, only when valid and useful. |
| Breathing rate | An optional slow phrase selector after physical-device validation; not required for the first playable proof. |
| Stable facial-expression classification | An app-defined command only after stability, confidence, hysteresis, cooldown and re-arm checks. |
| Touch | Loop Lab-owned taps, holds, swipes, instrument previews, sequencer edits, mute/solo and transport. |

### Explicit exclusions

- SmartSpectra does not provide generic hand-gesture recognition. A handshake is not a supported Loop Lab input.
- Blink detection exists in the wider SDK, but blinking is not requested by the current M03 configuration and is not a V1 musical control.
- Face landmarks can provide coordinates if requested, but the current app does not request them. Do not claim that the app detects a nose, eye position or a specific facial feature as a musical command.
- Facial-expression classifications are not proof of a person's real emotion, personality or mental state. The interface must not say “You are happy”, “You are surprised” or present an emotion score.
- Do not expose raw pulse/breathing charts, confidence percentages, unitless traces or health-style readings in the normal Live Jam screen.

## 3. Locked first-kit instrument roles

The first implemented kit is **Afro Groove**. The expanded palette scope now includes Afro Groove, Lo-Fi Room and Night Drive; each reuses exactly three top-level instrument roles:

1. **Drums / percussion** — rhythm, movement and fills.
2. **Bass** — harmonic weight and groove foundation.
3. **Keys / melody** — sustained tone, motif and melodic variation.

Guitar is not part of the first Afro Groove kit. Lo-Fi Room and Night Drive are now approved palette targets, but must remain unavailable in the app until their voices, patterns, renderer, previews and replay path are implemented.

The three roles should be recognisable by a consistent symbol, a visible name and a short musical description. Never make an icon carry meaning by itself.

### Sound Kit audition behaviour — future M04 contract

When the local audio engine exists:
- Each instrument row/pad on Sound Kit has a real audition action.
- Drums/percussion plays a representative original percussion hit or short groove.
- Bass plays a short note that belongs to the kit's authored progression.
- Keys/melody plays a short scale-safe motif or chord.
- A preview is actual audio, not a fake waveform or a playback animation.
- Preview state is distinct from kit-selected state. Selecting Afro Groove does not imply that a preview is playing.
- Preview audio stops cleanly when it finishes, another preview starts, the screen exits or the app is interrupted.
- All preview actions have accessible names such as “Preview drums”, “Preview bass” and “Preview keys”.
- Do not add a guitar preview or imply multiple genre kits are available in this first slice.

This is a future contract only. The M02 Sound Kit shell must not expose preview controls until M04 implements real audio.

## 4. Live Jam screen hierarchy

The screen should read as a small musical performance console, not a sensor dashboard.

### A. Session header

- Keep the native navigation and a compact “Live Jam” identity.
- Show the selected kit, Afro Groove, without repeating it in several sections.
- Show loop progress only when it is driven by the real sequencer/audio clock (for example, bar 3 of 8).
- If musical tempo is shown, label it “Tempo”. Never confuse musical BPM with pulse rate or derive song tempo directly from pulse.
- Keep Help/Control Guide and essential pause/finish actions easy to reach without making them compete with the music.

### B. Performance stage — three real track lanes

Show the three active roles together:
- Drums / percussion.
- Bass.
- Keys / melody.

Each lane should communicate:
- the instrument name and a consistent icon;
- whether the track is active, muted or selected;
- its current authored pattern or meaningful step activity;
- a playhead/step highlight that follows the actual audio clock.

The lane animation must represent scheduled audio events. No fake meters, decorative waveforms or random pulsing graphics.

A tap on a track selects/focuses that track for editing. It must not unexpectedly mute, solo or change the arrangement. Mute/solo are separate, clearly labelled actions. A playable pad or sequencer step produces a real sound/edit and gives immediate feedback.

### C. Live input-to-music feedback

Use a compact, low-noise status area rather than a persistent telemetry panel. Because Round Two judges explicitly verify live SmartSpectra use from the demo and public repository, sensing-mode Live Jam must make the real input-to-music chain visible without turning the product into a health dashboard.

The user/judge should be able to understand:
- which live input is currently usable;
- the fresh stable value when a simple numeric value materially helps verification;
- which musical role it influences;
- what changed in the music.

First candidate proof row:
- **Pulse 76 BPM → Drums**
- **Breath 13/min → Keys**
- optional **LIFT ready** / **SPARK ready** only when the real expression-command owner is genuinely armed.

If data is not ready, use **Finding pulse** / **Finding breath**. Never show zero placeholders, confidence percentages, synthetic values or interpretations such as calm/stressed/healthy/abnormal.

Examples of truthful copy:
- “Your rhythm brought in a fuller drum pattern.”
- “Your breathing opened up the keys.”
- “LIFT added a melody variation.”
- “SPARK added a drum fill.”
- “Finding your rhythm — the groove is already playing.”
- “Hold steady — your groove will keep playing.”

A message is shown only after the signal interpreter accepts the input and the composition/audio layer actually applies or schedules the musical change. Do not show “pulse detected” merely because a raw SDK callback arrived. Do not announce an effect that was rejected, stale, low-confidence or never became audible.

Prefer one concise current/most-recent musical event, with a short track highlight or restrained confirmation. A history of events may be available behind a deliberate Activity/Guide action, but the main screen must not become a scrolling telemetry log.

### D. Expression commands — optional and teachable

Only expose LIFT and SPARK after physical-iPhone tests prove that expression commands are reliable and do not unacceptably damage pulse/breathing quality.

- **LIFT**: a stable, app-gated expression command introduces an authored melodic variation.
- **SPARK**: a stable, app-gated expression command triggers an authored percussion fill.

Show the action name and musical result, not the SDK's emotional class. A held expression must fire once, then enter cooldown and require re-arming.

The Control Guide can teach the user how to try the relevant natural expression. Never shame the user or imply that a missed detection means they did something wrong.

Provide direct touch alternatives for the same musical actions, such as “Add melody variation” and “Add drum fill”. Facial commands are optional; the music must remain playable without them.

If expressions repeatedly invalidate breathing or pulse, use the phased interaction already specified in LIVE-JAM-INTERACTION.md: body-rhythm capture first, then expression play while the music continues. Do not pretend all signals are simultaneously valid.

## 2026-12-15 preview decision — approved Facebook-style reference

The product owner approved a prominent but bounded landscape camera-preview hero at the top of Live Jam. In sensing mode it is visible by default after explicit camera consent, can be hidden/shown by the user, and is never saved or recorded. Use SmartSpectra SDK 3.5.0's own imageOutput and runtime imageOutputEnabled setting; never create a second camera capture session. Preview output remains disabled during Camera Setup and when the user hides the preview, leaves Live Jam or the app backgrounds. Touch-only mode shows a truthful branded camera-off hero. This supersedes the earlier “small optional preview, off by default” proposal. See [LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md](LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md).

## 5. Should the user's face be visible?

**Recommendation: do not make a large live selfie the main Live Jam canvas.** The user's attention should stay on the music they are making. A large face view would make the product feel like a camera scanner with music attached.

Use the stages differently:

- **Position & Readiness:** this is where face/upper-chest framing guidance belongs. Show the actual SDK validation hint and explain what the camera is doing before capture begins.
- **Live Jam:** keep the instrument lanes and audible result dominant. A small, optional “Show me” mirror preview may be tested as a secondary control for users who want to see their framing or expressions.
- Never add a synthetic avatar, fake face mesh, animated scan line or landmark overlay that is not backed by actual SDK data.
- Never store or record the camera preview as part of the music loop.

Technical note: SmartSpectra 3.5.0 exposes an SDK-owned live preview through imageOutput when imageOutputEnabled is enabled. The current Loop Lab M03 configuration deliberately sets imageOutputEnabled to false to avoid preview-frame conversion and updates. If an optional mirror is approved, use this same SDK-owned preview; do not start a second camera session. Keep it off by default until battery, thermal, rendering and privacy behaviour are measured. The SDK documentation says the setting can be changed while processing is active, but this still requires app-level lifecycle and physical-device verification.

## 6. Interaction states and truthful responses

| State | What the user sees/experiences |
|---|---|
| Before capture | Clear camera purpose, consent and positioning guidance. No camera-active claim before the session starts. |
| Starting | A short honest starting state. Do not claim a signal is ready yet. |
| Signal warm-up | The authored base groove plays. Say “Finding your rhythm” or “Getting the groove ready”; do not show fabricated numbers. |
| Pulse valid | A concise pulse/groove status appears only when a fresh accepted sample changes a musical parameter. |
| Breathing valid | Fresh accepted breathing-rate data selects Soft / Open / Lifted; the authored Keys phrase changes at the next bar and the UI names the applied state. |
| Expression command ready | LIFT/SPARK guidance appears only when the feature is enabled and validated. |
| Expression command applied | One event confirmation, matching track highlight and actual musical variation/fill. |
| Low confidence or stale signal | Music continues. Hold the last valid parameter briefly, then ease to the authored neutral pattern. Give one useful positioning hint if needed. |
| Camera/Presage unavailable | Explain the actual issue and offer retry or touch-only play. Do not fake a connected state. |
| User pauses | Proposed policy: pause both music and sensing together so “Pause” does not leave the camera silently active. Resume is explicit and re-enters honest signal warm-up. |
| App interruption/background | Do not silently restart camera capture. Apply the documented audio interruption policy and require an explicit resume where capture has stopped. |
| Finish | Stop audio and camera resources cleanly, then move to the real loop/result flow. |

The exact wording must be mapped from actual SDK processingStatus, validationStatus, errors and app-owned signal freshness. SDK lifecycle state and measurement readiness are separate; “running” does not automatically mean every metric is valid.

## 7. Example low-fidelity composition

This is an information hierarchy, not a final visual design:

~~~text
LIVE JAM                                      GUIDE
Afro Groove                         BAR 03 / 08
[real loop progress — driven by audio clock]

DRUMS / PERCUSSION     [real pattern / beat activity]
BASS                   [real pattern / beat activity]
KEYS / MELODY          [real pattern / beat activity]
Keys phrase: [Soft] [Open] [Lifted]

Your rhythm brought in a fuller drum pattern.
[PULSE: shaping groove] [BREATH: shaping keys]

[LIFT: add melody variation] [SPARK: add drum fill]
[PAUSE]                                      [FINISH]
~~~

The live input labels should collapse or simplify when a signal is unavailable. Do not reserve a large empty telemetry panel. The optional self-view, if approved, remains a small secondary surface and never replaces the three musical lanes.

## 8. Contest and privacy alignment

Loop Lab's strongest category is **Best Game or Interactive Experience**. The category describes a game/toy/interactive experience where live human signals change what happens on screen. The experience must therefore show a real, visible consequence as well as a meaningful musical response; a status-only dashboard is not enough.

Submission proof must include:
- a functional app integrating SmartSpectra and at least one real live Presage signal;
- a public source repository with setup instructions;
- a demo video clearly showing the SDK integration and live signal(s) in action;
- the DEV post using the official submission template and #presagechallenge;
- a Consent and Data Handling section that accurately discloses camera consent, storage, sharing, retention, deletion, SDK telemetry and any optional AI service.

Never use synthetic fixtures as contest evidence. Test fixtures may be used for deterministic automated tests only.

Prohibited: diagnosis or treatment claims, medical decision-making, and covert or non-consensual monitoring. Do not claim that an expression classification proves emotion or mental state. AI assistance is allowed by the challenge rules, but the entry is individual, one entry per participant, and the project must be new for this round with development beginning during the entry period. Give attribution for non-generic, non-trivial third-party/open-source material.

Camera and signal use must be consensual and accurately disclosed. The current design intent is local music creation and local saved loops, with external Presage authentication/service traffic disclosed. Telemetry is configured off; this does not mean all Presage network traffic is absent. Final storage, retention and deletion copy must be verified against shipped code.

## 9. Engineering boundaries

- One app-owned SmartSpectra service and one active camera session.
- One audio engine owner and one sequencer/audio clock.
- The audio clock drives track playheads and step activity; camera timestamps do not.
- SDK payloads become timestamped app-domain events before reaching the composition engine.
- Only fresh, ordered, confidence/stability-qualified events can influence music.
- High-frequency SDK callbacks are coalesced into meaningful UI state changes. Never redraw the full SwiftUI screen for every camera frame.
- Audio scheduling never runs in a SwiftUI View body or on the audio render callback as a side effect of UI state.
- The UI receives an applied musical event/result, not raw SDK payloads.
- No raw camera frames or raw physiological history are persisted by default.
- Synthetic fixtures are clearly test-only and cannot appear in production or contest demos.

## 10. Acceptance criteria for the real Live Jam experience

- [ ] A first-time user can explain what pulse, breathing, LIFT and SPARK do without reading a technical manual.
- [ ] The base groove starts before pulse/breathing warm-up finishes.
- [ ] All three instrument roles are visible and musically understandable.
- [ ] Each Sound Kit instrument preview plays real audio once M04 is implemented.
- [ ] A valid live input produces a repeatable audible change and a matching on-screen explanation.
- [ ] The UI never announces a detection or musical effect that was not accepted and applied.
- [ ] Stale, low-confidence and previous-session data cannot trigger a visible or audible effect.
- [ ] Expression commands are edge-triggered, cooled down and re-armed; no held-expression repeat.
- [ ] Touch alternatives exist for expression-triggered musical actions.
- [ ] The user can keep making music when sensing is unavailable or disabled.
- [ ] Pause, finish, background and interruption behaviour are explicit and tested.
- [ ] Optional self-view, if approved, uses the single SDK camera session and is not recorded.
- [ ] VoiceOver, Dynamic Type, Reduce Motion, contrast, safe areas and touch targets pass.
- [ ] Physical-iPhone tests prove the camera, signal quality, audio response, battery and thermal behaviour.
- [ ] Contest demo footage shows a real live signal changing both the screen and music.
- [ ] Sensing-mode Live Jam exposes compact real-value proof for pulse/breath only when samples are fresh/stable and ties each to the musical role it actually controls.
- [ ] The contest demo can trace camera → SmartSpectra → accepted signal → audible/visible musical consequence in one continuous sequence.

## 11. Design and implementation sequencing

This document defines the proposed interaction contract now so M04/M05 can build the correct behaviour. It does **not** override the product owner's existing decision to defer final visual approval until the app can be sideloaded/booted and the functional stack is proven.

- M03: real SmartSpectra capture, signal validation and physical-device proof.
- M04: local audio engine, instrument auditions, base groove and reliable transport.
- M05: validated signal-to-music mappings and visible cause/effect feedback.
- M06: final grayscale wireframe review, user-approved visual reference, native SwiftUI layout, motion, styling and screenshot approval.
- M08: full privacy, accessibility, lifecycle, performance and recovery hardening.

Before any M06 screen implementation, complete the mandatory TWXstars, Impeccable native iOS and Apple HIG preflight. Do not implement a glossy mockup ahead of real audio/sensing behaviour.

## References

- Loop Lab: PRODUCT.md, OUTPUT-DIRECTION.md, LIVE-JAM-INTERACTION.md, MUSIC-ENGINE.md, SCREEN-ARCHITECTURE.md, SCREEN-02-SOUND-KIT.md, SCREEN-04-LIVE-JAM.md, MILESTONE-03.md through MILESTONE-06.md.
- SmartSpectra Swift 3.5.0 API: https://presagetech.com/docs/smartspectra-sdk/swift/api-reference
- SmartSpectra metrics: https://presagetech.com/docs/smartspectra-sdk/swift/metrics
- SmartSpectra data types: https://presagetech.com/docs/smartspectra-sdk/data-types
- Presage SmartSpectra SDK Challenge Round Two: https://dev.to/challenges/presage-2026-12-09
- Round Two contest-specific rules: https://dev.to/page/presage-2026-12-09-contest-rules
- General DEV/MLH contest rules: https://dev.to/page/official-hackathon-rules
- Official Apple Human Interface Guidelines: https://developer.apple.com/design/human-interface-guidelines/
- Impeccable native iOS reference: https://github.com/pbakaus/impeccable/blob/main/skill/reference/ios.md


## 12. M05 implementation update — 2026-12-14

Live Jam now exposes the same authored vocabulary to the player and the sensor path:

- Drums pattern controls: Light / Steady / Full.
- Keys phrase controls: Soft / Open / Lifted.
- Fresh, stable, validated pulse queues a Drums state change for the next bar.
- Fresh, stable, validated breathing rate queues a Keys state change for the next bar.
- Touch selects the same state immediately; selected state is exposed to VoiceOver.
- The music remains one synchronized composition. Changing Keys does not regenerate or disturb Drums/Bass.
- Mute/Solo remains authoritative, and missing/invalid signals never stop the touch-only groove.

Automated evidence is green on iPhone 13 and iPhone 13 mini at exact head `eae121da5329063f204aa206737be9661900ea18` (CircleCI `775af0cc-7599-48e7-9186-91ee5a877b80`): Core 21/21; 171 app unit + 39 UI per device; 441/441 total. Physical listening, real SmartSpectra signal causality, VoiceOver spoken-order review and product-owner visual approval remain separate gates.

## 2026-12-15 — Live Jam voice editor direction

The product owner rejected the current screen's always-expanded vertical control stack. Keep the three synchronized top-level roles visible, but expose individual voices (Kick, Clap/Snare, Closed Hat, Open Hat and kit-specific percussion) inside one focused instrument editor at a time. Keep pattern/phrase controls attached to their own editor instead of permanently stacking them under the lanes. See [M05.5-INSTRUMENT-VOICES-AND-PALETTES.md](M05.5-INSTRUMENT-VOICES-AND-PALETTES.md).
