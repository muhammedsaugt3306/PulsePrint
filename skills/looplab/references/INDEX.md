# Loop Lab reference index

This directory is the detailed engineering/product memory. Resume from the **canonical current-state block at the top of PROJECT-STATUS.md**, then read MILESTONES.md, the active milestone and the standards relevant to the task. Dated lower sections are historical evidence, not the current milestone.

## Product and milestone planning
- MILESTONES.md — complete M00–M11 roadmap.
- MILESTONE-01.md through MILESTONE-10.md — milestone scope and acceptance gates.
- MILESTONE-11-FUTURE.md — explicitly deferred post-V1 ideas.
- PROJECT-STATUS.md — current verified project state.
- PRODUCT.md, OUTPUT-DIRECTION.md, LIVE-JAM-INTERACTION.md, LIVE-JAM-EXPERIENCE.md and MUSIC-ENGINE.md — product, live interaction, screen feedback and music behaviour.
- CORE-MUSICAL-INTERACTION-CONTRACT.md — frozen body-driven conductor/remixer model, synchronized lane ownership, authored Light/Steady/Full Drums states and signal-to-music coherence rules.
- SMARTSPECTRA-RELIABILITY-CONTRACT.md — bounded startup/stop deadlines, retry classification, signal warm-up vs network failure, background cancellation and physical acceptance scenarios.
- FINISH-RESULT-FLOW.md — truthful Live Jam completion, transient result ownership and the bridge into M07 persistence.
- LOCAL-PERSISTENCE-V1.md — versioned M07 local storage schema, privacy boundary, validation and round-trip acceptance.
- M07-2-SAVE-LIBRARY.md — real Save state machine, production repository wiring, Home refresh contract and M07.2 acceptance.
- M07-3-DETERMINISTIC-REPLAY.md — full-record loading, exact saved-Composition replay, playback lifecycle and M07.3 acceptance.
- M07-4-DELETE-OWNERSHIP.md — delete-one/delete-all persistence, confirmation UX, failure truthfulness and M07.4 acceptance.
- M07-5-DETERMINISTIC-REMIX.md — authored Groove Feel remix transform, original-preserving ownership, real preview/save lifecycle and M07.5 acceptance.
- M07-6-AUDIO-EXPORT-SHARE.md — deterministic saved-Composition WAV export, temporary file ownership, native share sheet and M07.6 acceptance.
- M10-WINNING-SUBMISSION-PLAN.md — contest deadline, judging matrix, category positioning, judge-proof Live Jam surface, demo storyboard, public-repo verification map and submission blockers.
- ../../../CONSENT-DATA-HANDLING.md — public judge/user disclosure for camera consent, SmartSpectra telemetry/network boundary, live-signal retention, local loop storage, deletion and temporary WAV sharing.

## Design and UI/UX
- VISUAL-REFERENCE-PROTOCOL.md — user-led reference process and native-prototype approval gate.
- FACEBOOK-INSPIRED-VISUAL-DIRECTION.md — working blue-and-white visual tokens, interaction styling and no-clone boundaries.
- M06-SCREEN-BY-SCREEN-PLAN.md — screen hierarchy, states, navigation and page-by-page implementation gates.
- UI-DESIGN-STANDARD.md — Loop Lab visual and SwiftUI craft constraints.
- SCREEN-ARCHITECTURE.md — screen and navigation architecture.
- TWXSTARS-ENGINEERING-REFERENCE.md — lessons audited from the TWXstars project.
- TWXSTARS-UIUX-RULES.md — mandatory preflight before every screen/UI task.
- UI-UX-QUALITY-GATE.md — design, accessibility, lifecycle and verification checklist.
- M08-PRODUCTION-FEEL-CONTROL-MAP.md — native control hierarchy, haptic ownership, button placement and TWXstars transfer boundary for the contest flow.

## Engineering and delivery
- CODE-ORGANIZATION-STANDARD.md — clean code, meaningful folders, modular responsibilities and developer documentation.
- BITRISE-PIPELINE.md — Bitrise iOS build/test workflow and historical acceptance evidence; currently blocked by the workspace plan resource cap.
- CIRCLECI-PIPELINE.md — reactivated iOS-only fallback, macOS/Xcode runner and two-device acceptance gate.
- M04-TRANSPORT-CLOCK.md — accepted sample-time transport design and Build #274 verification.
- M04-LIVE-JAM-BASE-GROOVE.md — M04.4 touch-only real playback slice and its truth/lifecycle gate.
- M04-PHYSICAL-LISTENING-CHECKLIST.md — physical-iPhone audition, loop-seam and lifecycle acceptance packet for the first full-groove Release IPA.
- M05-PHYSICAL-GAMEPLAY-PROOF.md — exact Build 172 touch-only and credentialed physical proof packet for authored Drums/Keys causality, lifecycle and listening quality.
- SMARTSPECTRA-IOS.md — SDK integration notes.
- CHALLENGE.md — contest compliance and submission requirements.

## Non-negotiable contributor rules
1. Read AGENTS.md, CONTRIBUTING.md and skills/looplab/SKILL.md first.
2. Read the complete roadmap and current milestone before implementation.
3. For every UI change, complete the visual-reference/TWXstars/Apple HIG preflight.
4. Do not invent final aesthetics before the user supplies and approves the admired interface reference.
5. Keep code clean and understandable to another developer; every folder has a purpose.
6. Bitrise remains configured but is currently blocked by its workspace plan resource cap. CircleCI is the explicitly authorized iOS-only fallback. iOS requires macOS/Xcode; Linux runners cannot build or simulator-test iOS. Android and desktop remain on the VPS.
7. Never claim a test, physical-device run or live SmartSpectra proof that did not happen.

- M02-UI-SHELL-PLAN.md — historical six-screen grayscale shell and shared state/navigation contract; use M06-SCREEN-BY-SCREEN-PLAN.md for current visual planning.

- SCREEN-01-HOME.md — Home hierarchy, actions, state ownership and acceptance tests.
- SCREEN-02-SOUND-KIT.md — kit selection, session continuity and accessibility gate.
- SCREEN-03-CAMERA-READINESS.md — consent, positioning, truthful readiness and camera lifecycle boundary.
- SCREEN-04-LIVE-JAM.md — truthful Live Jam shell, session continuity and accessibility gate.
- LIVE-JAM-EXPERIENCE.md — proposed gameplay hierarchy, instrument interactions, camera-preview decision, truthful signal feedback and contest-aligned acceptance criteria.
- SCREEN-05-YOUR-LOOP.md — saved-loop detail, LoopID ownership, truthful unavailable states and accessibility gate.
