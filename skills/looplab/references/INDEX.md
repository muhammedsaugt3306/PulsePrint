# Loop Lab reference index

This directory is the detailed engineering/product memory. Start with MILESTONES.md, then read the active milestone and the standards relevant to your task.

## Product and milestone planning
- MILESTONES.md — complete M00–M11 roadmap.
- MILESTONE-01.md through MILESTONE-10.md — milestone scope and acceptance gates.
- MILESTONE-11-FUTURE.md — explicitly deferred post-V1 ideas.
- PROJECT-STATUS.md — current verified project state.
- PRODUCT.md, OUTPUT-DIRECTION.md, LIVE-JAM-INTERACTION.md, LIVE-JAM-EXPERIENCE.md and MUSIC-ENGINE.md — product, live interaction, screen feedback and music behaviour.

## Design and UI/UX
- VISUAL-REFERENCE-PROTOCOL.md — final visual identity must be grounded in the user's actual admired interface and explicit approval.
- UI-DESIGN-STANDARD.md — Loop Lab visual and SwiftUI craft constraints.
- SCREEN-ARCHITECTURE.md — screen and navigation architecture.
- TWXSTARS-ENGINEERING-REFERENCE.md — lessons audited from the TWXstars project.
- TWXSTARS-UIUX-RULES.md — mandatory preflight before every screen/UI task.
- UI-UX-QUALITY-GATE.md — design, accessibility, lifecycle and verification checklist.

## Engineering and delivery
- CODE-ORGANIZATION-STANDARD.md — clean code, meaningful folders, modular responsibilities and developer documentation.
- BITRISE-PIPELINE.md — active Bitrise iOS build/test workflow, macOS/Xcode runner and CI gates.
- CIRCLECI-PIPELINE.md — retired historical note; do not reactivate without explicit user approval.
- SMARTSPECTRA-IOS.md — SDK integration notes.
- CHALLENGE.md — contest compliance and submission requirements.

## Non-negotiable contributor rules
1. Read AGENTS.md, CONTRIBUTING.md and skills/looplab/SKILL.md first.
2. Read the complete roadmap and current milestone before implementation.
3. For every UI change, complete the visual-reference/TWXstars/Apple HIG preflight.
4. Do not invent final aesthetics before the user supplies and approves the admired interface reference.
5. Keep code clean and understandable to another developer; every folder has a purpose.
6. Bitrise is the current primary provider for iOS builds/tests; CircleCI is retired and retained only as history. iOS requires macOS/Xcode; Linux runners cannot build iOS.
7. Never claim a test, physical-device run or live SmartSpectra proof that did not happen.

- M02-UI-SHELL-PLAN.md — six-screen grayscale shell, shared state/navigation contract and page-by-page implementation/test gates.

- SCREEN-01-HOME.md — Home hierarchy, actions, state ownership and acceptance tests.
- SCREEN-02-SOUND-KIT.md — kit selection, session continuity and accessibility gate.
- SCREEN-03-CAMERA-READINESS.md — consent, positioning, truthful readiness and camera lifecycle boundary.
- SCREEN-04-LIVE-JAM.md — truthful Live Jam shell, session continuity and accessibility gate.
- LIVE-JAM-EXPERIENCE.md — proposed gameplay hierarchy, instrument interactions, camera-preview decision, truthful signal feedback and contest-aligned acceptance criteria.
- SCREEN-05-YOUR-LOOP.md — saved-loop detail, LoopID ownership, truthful unavailable states and accessibility gate.
