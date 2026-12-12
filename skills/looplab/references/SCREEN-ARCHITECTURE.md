# Loop Lab — screen architecture

Status: Six-screen Live Jam flow approved; blue-and-white visual direction and screen-by-screen M06 plan are documented.  
Last reviewed: 2026-12-10.

## Product navigation

Keep the product small. Use six primary destinations/stages only if each earns its place. Consent and camera positioning can be steps within the create flow rather than permanent tabs.

Home / My Loops
  → New Jam
  → Sound Kit
  → Camera Consent (first use / permission change)
  → Position & Readiness
  → Live Jam
  → Finish
  → Your Loop / Arrange
      → Replay
      → Save
      → Remix
      → Share

Saved loop → Your Loop viewer (no camera restart)

Supporting surfaces:
- Control Guide / Learn LIFT and SPARK.
- Signal Inspector (developer/judge build or discreet diagnostics).
- Settings & Privacy.
- Native share/save sheets.

## Primary screens

### 1. Home / My Loops
Purpose: let the user start making music or return to something they created.
- One obvious “New Jam” action.
- A small, useful recent-loops section.
- Library entry and settings/privacy access.
- No dashboard, health metrics or large marketing panels.

### 2. Sound Kit
Purpose: choose the musical identity before capture.
- First kit: Afro Groove.
- Future kits: Lo-Fi Room and Night Drive.
- Preview sounds before choosing.
- Explain the three instrument roles in plain language.
- Avoid complex production terminology.

### 3. Consent / Position & Readiness
Purpose: explain camera use, request permission and help the user frame face/upper chest.
- Plain-language camera explanation before the iOS prompt.
- Use SDK validation status and concise hints.
- Show stable/ready state only when the SDK says so.
- Explain the phone should remain steady.
- No fake scan graphics or made-up quality scores.
- Permission denial, no face, multiple faces, poor lighting, chest not visible, camera/auth/network failure all have recovery paths.

### 4. Live Jam
Purpose: the central instrument and gameplay experience.
- Music starts with a complete authored base groove.
- Show three tracks: percussion, bass, keys.
- Show the real playhead and current pattern/variation.
- Show only meaningful signal-to-music state, not a medical dashboard.
- Show LIFT/SPARK prompts only if expression controls are enabled and validated.
- A subtle indication should explain what changed (e.g. “LIFT — melody variation”).
- Include stop/finish and essential playback controls.
- Do not render raw metric charts in the normal game.

### 5. Your Loop / Arrange
Purpose: let the user hear, refine and own the output.
- Play/replay.
- Add/remove a few sequencer steps.
- Swap a sound within a track.
- Change a pattern/variation.
- Show concise explanation of the signal-driven decisions and user edits.
- Save, remix and share.
- Avoid full DAW complexity.

### 6. Control Guide
May be an onboarding overlay/sheet, not a permanent screen.
- Teach pulse/breath influence in plain language.
- Teach LIFT and SPARK with a try-it interaction if facial controls are enabled.
- Explain touch alternatives.
- Allow skip and replay from Help.

## Shared states

Every relevant screen must specify:
- first use;
- permission not requested / granted / denied / revoked;
- SDK initializing / authenticating / ready / error;
- positioning invalid / ready;
- live signal warming up;
- valid live signal;
- stale/low confidence;
- face command candidate / confirmed / cooldown;
- paused/interrupted/backgrounded;
- finish/rendering;
- result ready;
- save/share success/failure;
- empty library;
- deletion confirmation;
- recovery after camera or audio interruption.

## Navigation and lifecycle

- One owner for SmartSpectra and one active camera session.
- One owner for the audio engine and sequencer clock.
- Camera capture must stop on explicit finish/cancel and must not silently resume after backgrounding.
- Audio interruption policy must be explicit (phone call, route change, headphone disconnect, app background).
- Opening a saved loop must not activate the camera.
- Late events from a stopped session must not change a new jam.
- The local library must work without Presage network access.

## Screen-specification template

Each final screen spec must document:
1. user goal;
2. annotated layout;
3. exact content and copy;
4. control behaviour;
5. navigation transitions;
6. all loading/empty/error/interruption states;
7. accessibility;
8. animation and haptics;
9. data read/write and resource ownership;
10. acceptance and performance tests.

## M02 implementation contract

The M02 grayscale shell remains the historical route/state/acceptance baseline in [M02-UI-SHELL-PLAN.md](M02-UI-SHELL-PLAN.md). Current visual direction and per-screen layout/state plan are in [FACEBOOK-INSPIRED-VISUAL-DIRECTION.md](FACEBOOK-INSPIRED-VISUAL-DIRECTION.md) and [M06-SCREEN-BY-SCREEN-PLAN.md](M06-SCREEN-BY-SCREEN-PLAN.md). Preserve M02 ownership and behaviour contracts while applying the new visual system.

The user requires a strict page-by-page workflow: finish one page, verify its real actions/navigation/state transitions, pass focused unit/UI tests, accessibility/layout checks and record evidence before starting the next page. Do not implement six decorative placeholders in one batch. Do not proceed while the current page has a known reliability blocker.

The M02 shell must not fake SmartSpectra readiness, live sensor values, audio playback, a moving playhead, saved loops or export success. Clearly mark integrations as pending until their later milestones deliver real implementations. Test fixtures may be injected into tests only and must not leak into production state.

V1 has no cloud sync. Keep navigation, current jam state and local library synchronized through their single sources of truth; do not introduce a backend or remote synchronization feature.
