# PulsePrint screen architecture — draft

Status: **Proposed architecture only. Not a final screen count, visual design or implementation specification.**  
Last reviewed: 2026-12-10.

## Product navigation proposal

Start with six primary screens and keep secondary functions as native sheets/overlays unless testing proves they need a dedicated destination.

```text
Home
 ├─ Create
 │   └─ Consent & Privacy (first use / permission changes)
 │       └─ Positioning & Readiness
 │           └─ Live Creation
 │               └─ Result
 │                   ├─ Replay
 │                   ├─ Save / Share
 │                   └─ My Prints
 └─ My Prints
     └─ Existing Print Viewer (shared Result viewer, no camera session)

Supporting surfaces:
- Signal Inspector (development/judge proof, not a vitals dashboard)
- Settings & Privacy sheet
- Native Photos save/share confirmation
```

## Proposed primary screens

### 1. Home / Create

Purpose: explain PulsePrint immediately and give one obvious next action.

Likely content:
- Product name and concise explanation.
- One primary “Create a print” action.
- Small recent-print preview/entry point.
- My Prints access.
- Settings/Privacy access without a large dashboard.

Questions still open:
- Whether recent prints are shown as a compact row or a single featured print.
- Whether Home and My Prints share one tab shell or use a shallow push navigation.
- What the product's first-run introduction needs to say.

### 2. Consent & Privacy

Purpose: obtain informed, explicit consent before camera sensing.

Must explain:
- why camera access is required;
- what SmartSpectra signals are used;
- that the camera is used for live sensing, not as a user-facing recording feature;
- what PulsePrint itself stores and does not store;
- what Presage authentication/network requests and SDK telemetry do;
- how the user stops sensing and deletes saved artwork.

The iOS camera permission prompt must follow the in-app explanation. Denial must have a clear recovery route to Settings. Final copy depends on code-verified data handling.

### 3. Positioning & Readiness

Purpose: get the user into a measurement condition the SDK can actually support.

Must show:
- live framing/preview using the SDK-owned camera path;
- concise placement and lighting guidance;
- the SDK's actual validation hint;
- a clear ready/not-ready state;
- an explicit Start action.

Must handle:
- permission denied/revoked;
- no face, multiple faces or incorrect framing;
- upper chest not visible when breathing is requested;
- too dark/bright, excess motion and low frame rate;
- authentication/network/credit failures;
- SDK initialization errors.

Do not invent readiness from local heuristics when SmartSpectra supplies a validation state.

### 4. Live Creation

Purpose: make the signal-to-artwork relationship immediately visible and enjoyable.

Must show:
- the artwork as the dominant element;
- a minimal session/progress state;
- only the controls required to pause/cancel/finish;
- restrained, meaningful haptics;
- an optional inspector entry for proof without overwhelming normal users.

The renderer must consume timestamped, confidence-aware app-domain events. It must not redraw the entire UI for every raw SDK update. A stopped or interrupted session must not leak late events into a new session.

### 5. Result

Purpose: deliver the artifact that makes PulsePrint worth using again.

Must eventually define:
- final still composition and visual identity;
- exact-session replay;
- short, understandable explanation of which signals shaped the result;
- Save and Share actions;
- Create another action;
- session ID/date/duration metadata only where useful.

The Result screen is the most important unresolved product-design problem. Do not finalize it until the output concept is selected and sample prints have been reviewed.

### 6. My Prints

Purpose: let users revisit work they chose to keep.

Must support:
- local-only collection for V1;
- useful empty state;
- saved artwork thumbnails;
- opening a saved print in the shared Result viewer;
- delete confirmation and clear deletion behaviour;
- no camera restart when opening an existing print.

## Supporting surfaces

### Signal Inspector

A restrained developer/judge proof surface. Show actual SDK state, live signal values/events, timestamps/confidence and the mapped renderer input. Keep it out of the normal user's primary navigation unless a clear product reason emerges.

### Settings & Privacy

A small native sheet for privacy details, telemetry state/disclosure, app version, permission guidance and deletion controls. Do not build a complex settings screen for a six-screen creative product.

### Save / Share

Use native iOS Photos/share-sheet patterns. Ask for permission only when required. Do not save automatically.

## Cross-screen state model

The UI must distinguish these states instead of using one generic spinner:

- Not configured / first use.
- Consent required.
- Camera permission denied or restricted.
- SDK initializing / authenticating.
- Positioning not ready.
- Ready to start.
- Capturing with valid live signals.
- Capturing while a requested signal is still warming up.
- Low confidence / temporary validation issue.
- Paused or interrupted.
- Finishing / rendering.
- Result available but not saved.
- Saved locally.
- Save/export failure.
- Empty gallery.
- SDK/network/auth/credit failure.

An SDK payload with no new rate sample is not automatically a signal failure. Retain the latest valid timestamped sample until it becomes stale under an explicitly defined policy.

## Navigation and lifecycle rules

- Camera/SDK lifecycle belongs to one app-level service, not to a SwiftUI view's body.
- Only one live capture session may own the camera.
- Leaving or backgrounding a live session must follow an explicit pause/stop policy; never silently resume camera capture.
- Opening settings or a saved print must not create a second session.
- Cancelled/stopped sessions invalidate their generation so late events cannot alter a later print.
- My Prints and saved Result viewing must work without starting a camera session.
- The gallery remains local and useful even if Presage authentication/network is unavailable.

## Screen specification template

Before implementation, each primary screen needs a separate detailed specification containing:

1. User goal and success condition.
2. Layout hierarchy and annotated iPhone dimensions.
3. Exact visible content and copy.
4. Primary/secondary actions and navigation transitions.
5. State matrix: initial, loading, ready, empty, denied, invalid, offline, error, interrupted and recovery.
6. Data read/write and resource ownership.
7. Animation, haptics and gesture rules.
8. VoiceOver, Dynamic Type, Reduce Motion and contrast requirements.
9. Unit/UI/device acceptance tests.
10. Performance and memory budgets.

## Decisions still required

- Final output concept and visual family.
- Whether blink is a deliberate mark, a mode selection or a start gesture.
- Exact pulse/breathing mapping.
- Session duration and finish policy.
- Whether replay is event-based or stores a compact rendered animation.
- Whether the inspector is available in the build or gated as a developer/judge tool.
- Whether Home/My Prints use tabs or shallow navigation.

Do not treat this draft as approval to start the final UI implementation.
