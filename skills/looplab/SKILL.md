---
name: looplab
description: Durable project memory and operating rules for Loop Lab, a native iOS live music-making game controlled by SmartSpectra human signals, facial-expression commands and touch.
---

# Loop Lab — Project Skill


## Canonical project-memory synchronization

- main is the canonical durable memory surface even when implementation continues on a feature branch.
- After every accepted milestone or material gate change, update at minimum README.md, references/PROJECT-STATUS.md and references/MILESTONES.md on main, plus any milestone/screen reference whose contract changed.
- Feature code does **not** need to be merged merely to update memory. A docs-only main commit is allowed and preferred when implementation is still under validation.
- The current-status block at the top of PROJECT-STATUS is authoritative. Older dated build sections are historical evidence only and must never be used to resume an obsolete milestone.
- Before starting work in a new chat, verify the canonical main memory and then inspect the active feature branch/current CI evidence.

## Product identity

- **Product:** Loop Lab
- **Platform:** iPhone / iOS 17+
- **Implementation:** Swift + SwiftUI + AVFAudio
- **Product promise:** Make an original musical loop using your live rhythm, expressive play and simple touch controls.
- **Experience:** Live Jam — the music plays while valid live inputs shape it.
- **First sound palette:** Afro Groove (prototype palette; not a final genre limitation).
- **First instrument roles:** percussion, bass, keys/melody.

Loop Lab is a standalone creative music toy/game, not a health app, vitals dashboard, generic AI music generator or contest-themed demo.

## The core principle

**Loop Lab should behave like a musical instrument that the user's body can play.**

Every input must have a defined, understandable musical consequence. No fake reactions, decorative signal visualizations, or random tracks pretending to be driven by the SDK.

The music must be coherent because it follows an authored musical grammar. Human signals influence selected parameters and arrangement choices; they do not randomly generate notes.

## Understand the input categories

Do not call all inputs “gestures”.

1. **Physiological signals from SmartSpectra:** pulse rate, pulse-derived arterial-pressure trace (uncalibrated and unitless), chest/abdomen breathing traces and breathing rate.
2. **Facial detections/classifications from SmartSpectra:** expression score distributions with a stable flag, blink detection, talking detection and face landmarks.
3. **Touch gestures implemented by Loop Lab:** taps, holds, swipes and sequencer edits.

SmartSpectra does not provide generic hand-gesture recognition. It does not itself decide what a smile or surprise should do musically. It returns structured signal/detection data; Loop Lab defines the musical semantics.

Facial expression classes are not proof of a person's actual emotion, personality or mental state. In the product, use action names such as **LIFT** and **SPARK**, not emotional labels or psychological claims.

## Locked product decisions

- Live Jam is the preferred experience: an authored base groove starts immediately; valid live signals introduce controlled changes while music continues.
- The user selects a sound kit before camera capture.
- Three approved sound palettes: Afro Groove, Lo-Fi Room and Night Drive. Afro Groove is the only implemented kit today; do not show future palettes as selectable until their complete audio path is ready.
- Three top-level instrument roles per palette: drums/percussion, bass, keys/melody; each palette has its own instrument voices, patterns, harmony, timbres and mix.
- The first prototype uses a constrained 4/4 arrangement, a small set of authored patterns, scale-safe notes and changes quantized to musical boundaries.
- A first test loop can be 8 bars at a provisional 96 BPM (about 20 seconds). This is a prototype setting, not a final musical identity.
- Music generation is local. Use AVAudioEngine/AVAudioUnitSampler and original or properly licensed sound assets.
- M04.1 uses offline-rendered PCM buffers with one AVAudioPlayerNode per instrument track; M04.2 adds deterministic one-bar, single-track auditions in Sound Kit through a coordinator-owned preview controller. AVAudioUnitSampler remains an option only if listening, latency and licence evidence justify it.
- No external AI music-generation API is needed or planned for V1.
- No Loop Lab-owned backend is needed for local creation, saved loops and native sharing. The product owner now requires one centrally managed Presage service identity with no per-user API-key entry. Prefer the documented Presage OAuth path. A custom Loop Lab credential broker is blocked until Presage confirms an SDK-supported server-side token exchange; never return the master API key to clients. See references/SMARTSPECTRA-AUTH-ARCHITECTURE.md.
- The user can learn optional expression commands: LIFT and SPARK, subject to physical-device reliability testing.
- The final artifact is a playable, replayable loop plus a designed cover; local save, remix and share are core product goals.
- Finish must be a real lifecycle transition: capture the actual active composition before stopping resources, route to an app-owned transient result, and never imply that result is saved until M07 persistence succeeds. See references/FINISH-RESULT-FLOW.md.

## Proposed live input semantics

Read references/LIVE-JAM-INTERACTION.md before changing mappings.

- Pulse rate: bounded influence on groove density/variation, never a direct one-heartbeat-one-beat mapping.
- Pulse-derived arterial-pressure trace: optional rhythmic texture/accent modulation only if its stability and musical value are proven. It is not blood pressure.
- Breathing rate: select one authored Keys phrase — Soft / Open / Lifted — after freshness, stability, confidence and SDK-validation gates; sensor changes land on the next bar.
- Chest breathing trace: a quality-gated slow Keys filter/envelope control candidate; abdomen trace may influence a separate Bass envelope only after physical-device validation and proof that it is not redundant with chest. Never map raw frame samples directly to audio.
- Stable HAPPY expression classification: experimental **LIFT** command, which introduces a pre-authored melodic variation.
- Stable SURPRISE expression classification: experimental **SPARK** command, which triggers a pre-authored percussion fill.
- Touch: kit selection, sound preview, add/remove sequencer step, melody pad, pattern selection, mute/solo and transport.
- Blink/talking/landmarks are not core V1 controls until a real use and reliability are demonstrated.

Expression commands must use the SDK's stable flag and confidence scores, app-level hysteresis/re-arming, duplicate suppression and a cooldown. Exact thresholds are not locked until physical-device tests. Do not trigger repeatedly while one expression is held.

## Measurement integrity

- User explicitly consents before camera use.
- Camera is a temporary sensor, not a recording feature.
- Keep phone stable and frame face/upper chest as required by SDK validation.
- Do not ask the user to hold their breath or manipulate their pulse.
- Facial expressions may affect face/PPG/breathing quality. Test simultaneous operation. If quality degrades, separate body-rhythm capture and expression-play into phases while keeping the music running.
- A missing new rate sample is not automatically a lost session.
- Never fabricate values or claim an input is live when it is stale or invalid.
- On low confidence, hold the last valid musical parameter briefly, then ease back to a neutral authored pattern; show concise guidance.
- Never make medical, diagnostic, treatment, stress, emotion, personality or wellbeing claims.

## Music quality rules

Read references/MUSIC-ENGINE.md and references/M05.5-INSTRUMENT-VOICES-AND-PALETTES.md.

- No unconstrained random notes.
- Use authored grooves, chord progressions, scales, phrase lengths and fills.
- Keep bass harmonically aligned with the current chord.
- Keep melody notes inside the selected scale/chord vocabulary.
- Quantize sensor-driven Drums and Keys arrangement changes to bar/beat boundaries.
- Touch can deliberately select the same authored states.
- Smooth any future continuous modulation; avoid audible zippering or abrupt jumps.
- Seed the composition so a saved session can be replayed exactly.
- Distinguish variation from randomness: controlled selection among authored alternatives is allowed.
- The result must sound good even before sensor modulation; live inputs must make meaningful audible differences.

## UI and UX non-negotiables

Read references/UI-DESIGN-STANDARD.md, references/SCREEN-ARCHITECTURE.md and references/LIVE-JAM-EXPERIENCE.md before changing the Live Jam experience.

The UI must look hand-designed and production-ready, not AI-generated.

- Use native SwiftUI and Apple's Human Interface Guidelines as the foundation.
- Impeccable is an adopted design-quality reference, not a runtime dependency or component library. For native SwiftUI, follow references/IMPECCABLE-NATIVE-IOS-REFERENCE.md; do not run its web-only detector or live-browser tooling on iOS source.
- The user explicitly rejects generic AI-generated UX. Do not use template-like gradients, gratuitous glass effects, floating dashboard cards, fake waveforms or decorative data.
- Use the Akai MPC Live 3 as an interaction reference for pads, tracks and sequencing concepts only; never copy its visual design, assets, branding or layout.
- Use real music-instrument metaphors: track lanes, pads, playhead, pattern selection and clear transport.
- Keep the interface focused and tactile. The music and playable controls are the content.
- No generic purple/neon gradients, gratuitous glassmorphism, floating cards, decorative particles, fake waveforms or meaningless charts.
- No UI element without a purpose.
- Avoid a vitals dashboard in the main game.
- Keep camera setup brief and honest; do not turn the app into a “scan” experience.
- Provide a discoverable, optional control tutorial so users learn what LIFT, SPARK, pulse and breathing actually do.
- Respect Dynamic Type, VoiceOver, Reduce Motion, contrast, safe areas and 44pt minimum touch targets where practical.
- Never let high-frequency SDK samples cause full-screen SwiftUI redraws. Keep signal processing and audio scheduling out of View bodies and the audio real-time callback.
- Treat the M02 grayscale shell as historical scaffolding. Follow references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md and references/M06-SCREEN-BY-SCREEN-PLAN.md; prototype one screen at a time and review the real iPhone build.

## Engineering boundaries

- SwiftUI for UI; AVAudioEngine/AVAudioUnitSampler for local sound; the platform-independent LoopLabCore Swift package for music grammar and signal mapping. Run its unit tests with `cd LoopLabCore && swift test`.
- SmartSpectra SDK lifecycle has one owner and one active camera session.
- Convert SDK payloads into app-owned timestamped domain events. Do not let generated protobuf types leak through the music engine.
- Keep audio scheduling independent from SwiftUI rendering and SDK callbacks.
- Unit-test mappings and deterministic composition with synthetic fixtures. Synthetic data is test-only and never contest demo evidence.
- Physical iPhone testing is required for camera and live Presage proof.
- CI: CircleCI macOS Xcode 27.1 is the active M05 validation path for LoopLabCore plus standard/compact iPhone Simulator app/UI tests; Bitrise remains available for device-package builds and alternate validation. Pin external dependencies and commit Package.resolved when external packages are added. Pin external dependencies and commit Package.resolved when external packages are added.
- No secrets, Presage keys, OAuth plist, signing material or personal data in Git.

## Backend and privacy boundary

The product owner requires one centrally managed Presage service identity and no per-user API-key entry. Use the documented Presage OAuth flow as the preferred production path. Do not expose the permanent API key in the IPA or a backend response. A custom Loop Lab credential broker is not approved for implementation until Presage confirms a supported server-side token-exchange contract accepted by the pinned Swift SDK. Do not reverse-proxy undocumented SDK endpoints or stream raw camera frames through Loop Lab infrastructure as a workaround. See references/SMARTSPECTRA-AUTH-ARCHITECTURE.md.

No backend is needed for local music creation, saved loops and native sharing. A future backend may provide admin configuration, feature flags or entitlement controls without receiving camera frames or persisting biometric histories. Presage authentication/service traffic remains external and must be disclosed accurately. SDK telemetry is intended to be disabled before readiness/measurement; this does not disable authentication or all network traffic. Home cold launch must not perform Presage authentication or start the camera; authentication remains on the explicit sensing-start path. Do not claim the app is fully offline or that no data leaves the phone without a complete audit.

Do not add LLM Insights, external AI music generation, third-party analytics, advertising or cloud storage in V1.

## Development discipline

Work in small milestones. Each milestone must have:
1. a written scope and acceptance criteria;
2. a build/test result;
3. physical-device evidence where applicable;
4. a hardening pass;
5. updated project documentation and status.

Do not call a milestone complete because files were written or the app compiles. Verify the actual behaviour.

## Contest discipline

The product is Loop Lab, not “the Presage challenge app”. Keep contest language out of product UI. The entry is aimed at Best Game or Interactive Experience, subject to a functional live signal-driven implementation. Do not publish the one allowed DEV submission until app, setup, demo and code-verified privacy disclosure are ready. See references/CHALLENGE.md.

## Project history

The repository may still be named PulsePrint until the user manually renames it. Product identity and all new documentation must say **Loop Lab**. Do not change the GitHub repository settings/name unless explicitly asked.

## Required references

- references/PRODUCT.md
- references/LIVE-JAM-INTERACTION.md
- references/LIVE-JAM-EXPERIENCE.md
- references/FINISH-RESULT-FLOW.md
- references/MUSIC-ENGINE.md
- references/UI-DESIGN-STANDARD.md
- references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md
- references/M06-SCREEN-BY-SCREEN-PLAN.md
- references/IMPECCABLE-NATIVE-IOS-REFERENCE.md
- references/SCREEN-ARCHITECTURE.md
- references/MILESTONE-00-PRODUCT-DIRECTION.md
- references/MILESTONE-01.md through references/MILESTONE-10.md
- references/M05.3-SIGNAL-INTELLIGENCE.md
- references/SMARTSPECTRA-INPUT-INVENTORY-AND-MUSIC-MAPPING.md
- references/MILESTONE-11-FUTURE.md
- references/MILESTONES.md
- references/TWXSTARS-UIUX-RULES.md
- references/UI-UX-QUALITY-GATE.md
- references/SMARTSPECTRA-IOS.md
- references/SMARTSPECTRA-AUTH-ARCHITECTURE.md
- references/CHALLENGE.md
- references/TWXSTARS-ENGINEERING-REFERENCE.md
- references/PROJECT-STATUS.md


## Complete milestone roadmap

Read references/MILESTONES.md before starting any new work. It is the source of truth for the full M00–M11 roadmap and links each milestone's scope and acceptance criteria. Do not skip gates or silently mark a milestone complete.

## Mandatory screen-building preflight

Before any UI/UX or screen work, always read references/UI-DESIGN-STANDARD.md, references/SCREEN-ARCHITECTURE.md, references/TWXSTARS-ENGINEERING-REFERENCE.md, references/TWXSTARS-UIUX-RULES.md and references/UI-UX-QUALITY-GATE.md. Inspect the relevant TWXstars source, phase documents and tests, and the relevant Apple HIG/SwiftUI guidance. This is compulsory in every chat and scheduled automation, even if the screen was discussed before. Record the references inspected. Adapt lessons to native SwiftUI; never copy Flutter implementation or TWXstars visual styling.

## Page-by-page UI quality gate

Follow references/M02-UI-SHELL-PLAN.md. Build one screen/interaction at a time; do not start the next page until the current page's actual actions, navigation, state continuity, failure/empty/recovery paths, focused tests and accessibility/layout checks pass and evidence is recorded. The M02 grayscale shell is not the final identity. New visual work follows the user's Facebook-inspired blue-and-white working direction in references/FACEBOOK-INSPIRED-VISUAL-DIRECTION.md. Use references/M06-SCREEN-BY-SCREEN-PLAN.md, beginning with a bounded Home prototype. Final visual approval is based on the real build. Never expose fake sensor/audio states or test fixtures in production.

## Device-build delivery convention

For Loop Lab iPhone device builds, do not make the product owner retrieve the IPA from Bitrise manually.

After a device IPA is built and verified:
1. obtain the verified Bitrise artifact;
2. transfer/extract the IPA on the LivePersona production VPS through Termalin;
3. store it under `/srv/livepersona-downloads`;
4. use immutable numbered filenames: `LoopLab-iOS-Build<bitrise-build-number>-unsigned.ipa` for unsigned bootstrap builds;
5. verify the server-side SHA-256 against CI;
6. verify the public URL by downloading it back and comparing SHA-256;
7. give the product owner the direct `https://livepersona.app/downloads/<filename>` URL.

The VPS nginx download rules include the generic Loop Lab unsigned-IPA pattern. Do not expose a build publicly until its CI/package verification passes.


## Current engineering checkpoint — 2026-12-14

- M00/M01 are complete; M02 is complete at engineering-foundation scope. Its grayscale UI is historical scaffolding, not the final product identity.
- M03's automated SmartSpectra lifecycle/reliability gate is green; the current public unsigned Release Build 167 has no embedded Presage credential. Physical installation with valid credentials and genuine pulse/breathing/expression/reconnect evidence remain open.
- M04 local playback, sample-time transport, Live Jam stage, Mute and Solo are automated-CI green. Physical speaker/headphone listening, interruption/route and longer stability checks remain open.
- M05 authored Drums Light/Steady/Full and Keys Soft/Open/Lifted arrangements are automated-CI green on exact head `eae121da5329063f204aa206737be9661900ea18` / CircleCI run `775af0cc-7599-48e7-9186-91ee5a877b80`: Core 21/21 + standard 171 unit/39 UI + compact 171 unit/39 UI = 441/441. Physical SmartSpectra signal causality and sound-quality proof remain mandatory. An unsigned Release ARM64 Build 172 from that exact source is publicly verified at [https://livepersona.app/downloads/LoopLab-iOS-Build172-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build172-unsigned.ipa) with SHA-256 `da8c488513d34680e30f5908c4bdec5ed2056356fe816a4857af6eef4f7676d5`; the manifest says the SmartSpectra credential is not embedded, so this package is only for touch-only physical audio checks until a credential-enabled build is produced.
- M06 main-flow convergence and M07.0–M07.6 result, persistence, replay, delete, remix and export/share slices are automated-CI green; physical visual/VoiceOver/audio review remains open.
- The Round Two submission deadline is Dec 27, 2026 at 11:59 PM PST. M03/M05 physical proof and the M10 submission package remain the critical path.
- M06 Home uses the Facebook-inspired blue-and-white direction. Build #221 passed standard iPhone 13 and all reported Home/Sound Kit accessibility checks on compact iPhone 13 mini; the compact test workflow hit a testmanagerd SIGTERM_TIMEOUT during the library-recovery test. Exact-head retry Build #222 was aborted after a silent Xcode worker stall. Build #254 passed M04.1. M04.2 Sound Kit previews now stop on actual audio completion, route exit, backgrounding and interruption. Build #260 was Debug and must not be distributed; the device workflow is corrected to Release.
- Do not connect the engine to production UI or display fabricated playback state before M04 playback evidence exists.


## Current engineering checkpoint — 2026-12-12 (after Build #254)

- M04.1 deterministic renderer and all seven renderer tests passed Build #254; full regression passed 44 app unit + 22 UI tests on both iPhone 13 and iPhone 13 mini (132 executions total).
- M04.2 adds explicit, one-bar local auditions for percussion, bass and keys. The app coordinator owns the preview controller; the audio engine is created lazily on user action and stopped on route exit/interruption.
- M04.2 CI and physical-iPhone listening are still pending. Do not claim the timbres or full Live Jam audio are accepted.
- Sound Kit uses the shared blue-and-white theme tokens for selected and active preview states. Manual screenshot and VoiceOver approval remain open.


### M04.2 safety and lifecycle rule

A one-shot Sound Kit audition must stop from the audio player's actual completion callback, not a fixed-duration sleep. Completion must hop off the audio render callback before stopping AVAudioPlayerNode/AVAudioEngine. Never auto-resume after interruption or route removal; stop when the app backgrounds or the Sound Kit route disappears.


## Verified checkpoint — Build #269 / #270 (2026-12-12)

- Build #269 is the M04.2 automated green gate on source `4d5954501596e6b3e9c0810ad93827d7bfb7315d`: LoopLabCore 14/14, standard iPhone 13 55/55 app + 23/23 UI, compact iPhone 13 mini 55/55 app + 23/23 UI.
- Build #270 packages the exact same source as unsigned Release ARM64 and is public at https://livepersona.app/downloads/LoopLab-iOS-Build270-unsigned.ipa.
- Do not claim M04 sound quality accepted until the IPA is listened to on a physical iPhone speaker and headphones.
- Next isolated M04 engineering gap is the stable full-loop transport/sequencer clock; M05 still waits for M03 live-signal proof plus M04 playback foundation.


## M04.3/M04.4 checkpoint — 2026-12-12

- M04.3 audio-clock transport passed Build #274: LoopLabCore 14/14; each simulator 62/62 app unit + 23/23 UI; 184/184 total.
- Transport truth comes from AVAudioPlayerNode sample time and the exact rendered frame count. SwiftUI/wall-clock timers may project state but must never own musical time.
- M04.4 adds a separate touch-only Live Jam route so physical audio can be tested before SmartSpectra readiness. It must never mark camera/sensing ready.
- The sensing route remains gated. Touch-only mode may play the real eight-bar base groove, show real bar position and expose Pause/Resume; background, Back and interruption must stop/pause according to the documented policy.
- Build #277 is the first M04.4 full regression and remains pending.


### M04.4 native-resource rule

There is one app-lifetime `LoopAudioEngineOwner`. Sound Kit and Live Jam are clients, not owners. The owner creates the concrete AVAudioEngine lazily on the first explicit audio action. A child controller may stop playback but must not destroy an injected/shared owner. Backgrounding while preparation is incomplete must invalidate the pending generation; audio must never begin after the app has left foreground.


### Pause/interruption truth rule

A UI Paused state is valid only while the native engine is actually resumable. If an audio-session interruption or output-route removal changes native state after pause, the controller must become Interrupted and require Restart. `resume()` must throw rather than silently no-op when native playback is not resumable. Re-entering foreground never auto-resumes.


## Current M04.4 gate note — Build #280

- The final audio/state-machine source reached CI; Build #280 failed only at accessibility UI gates.
- Do not change or weaken the audio ownership/lifecycle rules in response to #280.
- Readiness's new two-action footer requires a more compact native introduction hierarchy at AX3; use `.title2` rather than the historical oversized `.largeTitle`.
- Keep exactly one strict Apple accessibility audit per fresh screen/appearance. After that, scrolled AX3 sections are verified through explicit reachability/geometry assertions, matching the proven Build #130 contract; do not stack repeated whole-screen audits in one launch.
- M04.4 remains open until a complete standard + compact regression is green and a Release IPA from that green source is physically listened to.


## Verified M04.4 Release checkpoint — Build #288 / #290 (2026-12-12)

- Build #288 is the current unsigned Release arm64 device candidate: version 0.1.0 / build 288, iOS 17+, public at https://livepersona.app/downloads/LoopLab-iOS-Build288-unsigned.ipa.
- SHA-256 e0e54a9ce1ac4d3717a5c9242139dff54085834136126879f146c0aabec5c2b0 is verified both server-side and by public re-download.
- Build #290 passes the same app source plus a test-only Swift 6 race-harness correction on both standard iPhone 13 and compact iPhone 13 mini.
- M04.4 automated gate is green. Do not mark M04 complete until M04-PHYSICAL-LISTENING-CHECKLIST.md is executed on a physical iPhone.
- Next M06 Live Jam visual work must derive its three instrument lanes and playhead from the real Composition and LoopTransport sample-time projection. Never animate a fake step, waveform or sensor state.


## M06 Live Jam stage rule — 2026-12-12

- The first rich Live Jam stage uses only real authored Composition events and the M04 sample-time transport.
- Three lanes are fixed for current V1: percussion, bass, keys/melody.
- Pattern cells represent actual MusicalEvent step positions in the current bar. The playhead represents the transport step index derived from AVAudioPlayerNode sample time.
- Never drive the playhead from a SwiftUI/wall-clock timer, random animation or sensing callback.
- Sensor feedback remains absent until M03/M05 proves and applies real accepted signals.
- Keep lanes visually open and calm: spacing before borders/cards; shared blue-white tokens; native type; SF Symbols; accessible combined lane summaries.


## M04.5 Live Jam mute rule — 2026-12-12

- Per-track Mute/Unmute must change the real player gain through the shared audio owner; never fake muted state in SwiftUI.
- Muting must not stop/schedule the reference player or replace the sample-time transport clock.
- Muted authored steps remain visible but subdued; lane selection is a separate future interaction and must never implicitly mute.
- New/restarted sessions reset all track gains to 1 and clear mutedTracks.
- Build #293 is the public Release candidate for the Build #292-green stage and predates M04.5: https://livepersona.app/downloads/LoopLab-iOS-Build293-unsigned.ipa

## 2026-12-15 — Instrument-voice and palette direction

The product owner expanded the palette target to Afro Groove, Lo-Fi Room and Night Drive, and rejected the current always-expanded Live Jam control stack. Read `references/M05.5-INSTRUMENT-VOICES-AND-PALETTES.md` before changing composition events, audio rendering, kit definitions or Live Jam instrument controls. The engine must model role → voice → event → renderer, use a hybrid local sample/synthesis strategy with verified licences, and preserve the accepted SmartSpectra decision timeline across the full session. The UI keeps three compact roles visible and exposes one focused instrument editor at a time.
