# Milestone 00 — Product direction and interaction decisions

Status: **Complete at decision level.**  
Approved: 2026-12-10.

## Product identity
- Name: Loop Lab.
- Platform: native iPhone app, iOS 17+.
- Product type: playful music-making game / micro-instrument.
- Promise: Make music with your live rhythm, expressive play and simple touch controls.
- Experience mode: Live Jam.

## Core experience
- User chooses a sound kit before camera capture.
- A coherent authored base groove starts immediately.
- Valid live SmartSpectra inputs influence bounded musical parameters and authored variations.
- Optional stable facial-expression detections can trigger app-defined commands if real-device testing proves reliable.
- Touch controls allow deliberate musical editing and performance.
- The user finishes with a playable, replayable original loop and cover card.

## First V1 sound palette
- Afro Groove.
- Percussion/drums, bass, keys/melody.
- Provisional 4/4, eight bars, around 96 BPM for the first prototype only.
- Lo-Fi Room and Night Drive are future kits, not V1 scope.

## Input semantics
- Pulse rate: bounded groove-density/variation influence; never one heartbeat per musical beat.
- Chest breathing trace: slow sustained-layer modulation after quality checks and normalization.
- Breathing rate: optional slow phrase selection if it proves useful.
- Pulse-derived arterial-pressure trace: optional future texture experiment; never call it blood pressure.
- Stable HAPPY expression classification: experimental LIFT melodic variation.
- Stable SURPRISE expression classification: experimental SPARK percussion fill.
- Touch gestures are Loop Lab controls, not SmartSpectra gesture output.
- SDK expression categories are detections, not proof of a person's actual emotion.

## Technical decisions
- Swift + SwiftUI.
- AVFAudio / AVAudioEngine / AVAudioUnitSampler for local music.
- LoopLabCore pure Swift composition and signal interpretation.
- Original or properly licensed sound assets.
- No external music-generation API.
- No Loop Lab-owned backend, accounts or cloud sync in V1.
- Local saved loops and native sharing.
- No raw camera frame recording or raw physiological history by default.
- Presage authentication/service traffic remains external and must be disclosed accurately.

## Product and design constraints
- The app must feel like a crafted musical instrument, not an AI-generated dashboard.
- Akai MPC is an interaction reference for tracks, pads, sequencing and transport only; do not copy its UI or assets.
- TWXstars is the required engineering/UX reference for continuity, state handling, lifecycle, performance, accessibility and deterministic tests.
- Apple Human Interface Guidelines are the native iOS foundation.
- Every screen task must pass the mandatory TWXstars UI/UX preflight.

## V1 exclusions
No full professional DAW, backend/admin dashboard, accounts, cloud library, public feed, social network, collaboration, leaderboard, ads, analytics or cloud AI music generation.

## Acceptance criteria
- [x] Product name and core promise agreed.
- [x] Live Jam selected.
- [x] First sound palette and three track roles selected.
- [x] Proposed signal and expression-command semantics documented.
- [x] Local-first technical direction agreed.
- [x] V1 exclusions documented.
- [x] Design quality and TWXstars reference rules documented.

Detailed product definition: PRODUCT.md. Full roadmap: MILESTONES.md.

## 2026-12-15 superseding product-owner decision

The 2026-12-10 decision above is retained as historical scope. On 2026-12-15 the product owner expanded the sound-palette target to Afro Groove, Lo-Fi Room and Night Drive and requested independent sound voices in each palette. The old sentence that Lo-Fi Room and Night Drive are outside V1 is superseded by M05.5. Only Afro Groove is currently implemented and playable; the other two must remain unavailable until their full audio/composition/preview/replay paths pass. See `M05.5-INSTRUMENT-VOICES-AND-PALETTES.md`.
