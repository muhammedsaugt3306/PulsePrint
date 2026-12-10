# Screen 01 — Home / My Loops

Status: **Grayscale structural specification for M02. Not final visual design.**
Depends on: M02 app shell, navigation coordinator and local-library interface.
Design reference: pending user-supplied admired interface.

## User job

When the app opens, a person should immediately understand two things:
1. They can start making a new musical loop.
2. Any loops they have already created are here and can be reopened.

Home is a creative starting point, not a dashboard, health summary or marketing landing page.

## Proposed grayscale layout

Portrait, one-column, scrollable content. No permanent bottom tab bar.

    ┌────────────────────────────────┐
    │ LOOP LAB                 [gear] │
    │                                │
    │ Make a new loop                │
    │ Start with a sound kit, then   │
    │ shape the groove as it plays.  │
    │                                │
    │ [ +  NEW JAM ]                 │
    │                                │
    │ YOUR LOOPS                     │
    │                                │
    │ [cover]  Loop title            │
    │          Afro Groove · 0:20    │
    │          Created date       ›  │
    │                                │
    │ [cover]  Another loop          │
    │          Afro Groove · 0:20    │
    │          Created date       ›  │
    │                                │
    │ Learn the controls             │
    └────────────────────────────────┘

The drawing above describes hierarchy only. It does not specify colours, typefaces, corner radii, icon style, textures, motion or exact spacing. Those decisions wait for the user's admired interface reference.

## Content rules

- Product name: Loop Lab.
- Primary action label: New Jam.
- Supporting copy should explain the next step in plain language, not advertise AI.
- Section label: Your Loops.
- Each loop row may show only metadata actually stored: real cover, title, kit, duration and created date.
- Do not show fabricated demo loops, random cover art, fake play counts, fake popularity, health data, signal graphs or a decorative waveform.
- A saved loop should be recognisable as a playable creation, not a media-feed post.
- A small Learn the controls link opens Control Guide. Settings is a quiet top-bar action.

## States

### First launch / empty library

Keep New Jam available. Replace the loop rows with a short empty message such as:

"Your first loop will live here."

Do not add an illustration until the visual reference is understood. Do not show an empty placeholder card pretending to be a saved loop.

### Populated library

Show recent real saved loops in newest-first order. Tapping a row opens that exact LoopID in Your Loop. The list is local-first and should render without Presage authentication or network access.

### Initial local load

If there is no immediately available local snapshot, show a restrained loading state in the Your Loops section only. Keep the New Jam action usable if dependencies are ready.

### Local read failure

Keep New Jam usable. Show a concise message and a Retry action for the library section. Do not erase any previously loaded snapshot because a refresh/read failed.

### Returning from another page

Preserve the Home scroll position and list state. Returning from Sound Kit, Control Guide or Settings must not recreate Home or issue an unnecessary reload.

## Interactions

| Element | Action | Result |
|---|---|---|
| New Jam | Tap | Create one new JamSessionID and push Sound Kit |
| Saved loop row | Tap | Push Your Loop with its LoopID; do not start camera |
| Settings | Tap | Open Settings & Privacy |
| Learn the controls | Tap | Open Control Guide |
| Retry | Tap | Retry only the local library read; preserve visible content |

No search, sort, remote refresh, profile, account, notification, or social actions are in scope for this screen.

## State and ownership

- Home view is presentation only.
- LoopLibraryRepository is the source of truth for saved-loop summaries.
- Home presentation model owns loading/error display state and the last rendered list snapshot.
- App navigation coordinator owns the route path.
- JamSessionStore creates the current session on New Jam; the view must not create a second session in a separate callback.
- Saved loop navigation carries a lightweight LoopID, not the full mutable loop object.
- CaptureSessionOwner must not be started from Home or when a saved loop is opened.
- No network request is required to render the local library.

## M02 versus later work

**M02:**
- Build Home as the native root screen.
- Wire New Jam, Settings, Control Guide and saved-loop navigation.
- Support real empty/populated/error states through injected repository contracts.
- Keep local state and scroll position stable when navigating away and back.
- Add UI tests with controlled in-memory fixtures.

**M07:**
- Persist completed audio, cover artwork and versioned loop metadata.
- Populate the library with real saved creations.
- Add real replay, remix, delete and share behaviour.
- Test file corruption, missing audio, save failure and migration/recovery.

Do not claim a save or playback feature exists in M02 merely because the route can be tested with fixtures.

## Acceptance tests

- [ ] First launch shows the empty-library state and a working New Jam action.
- [ ] New Jam creates exactly one session and opens Sound Kit.
- [ ] Rapid repeated taps do not create duplicate sessions or duplicate route pushes.
- [ ] A real saved item opens the matching LoopID.
- [ ] Opening a saved loop does not request camera permission or start SmartSpectra.
- [ ] Settings opens and Back returns to the same Home state.
- [ ] Control Guide opens and closes without resetting Home.
- [ ] A library read failure preserves the last known content and exposes Retry.
- [ ] A retry affects only the library read and does not reset navigation/session state.
- [ ] Returning to Home preserves scroll position and does not trigger an unnecessary reload.
- [ ] VoiceOver announces the primary action, loop rows and settings action meaningfully.
- [ ] Dynamic Type and narrow iPhone layouts do not clip titles or hide the primary action.
- [ ] All actionable touch targets meet iOS accessibility expectations.
- [ ] No fake content, sensor state, audio playback or decorative data appears.

## Screen review record

- Loop Lab references inspected: AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, M02-UI-SHELL-PLAN.md, this screen specification, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md and VISUAL-REFERENCE-PROTOCOL.md.
- TWXstars sources/docs/tests inspected: influencer_home_screen.dart, for_you_screen.dart, for_you_navigation_test.dart, search_screen.dart, flutter-ui-phase1.md, flutter-ui-phase2.md and flutter-functional-ux-phase4.md.
- Apple HIG/SwiftUI references inspected: Apple SwiftUI NavigationStack and Understanding the navigation stack; Apple Human Interface Guidelines navigation/layout principles.
- Existing behaviour preserved: Home is the root route; saved-loop opening does not create a jam or activate camera; child navigation is owned by the app coordinator; library refresh failure preserves the previous snapshot.
- Tests authored: six Home XCUITests; pending first macOS/Xcode run.
- Simulator/iPhone review: pending.
- Accessibility review: source-level labels/identifiers and 44-point Settings/Guide targets added; VoiceOver/Dynamic Type simulator review pending.
- Performance observations: no device performance claim; Home contains only local metadata and low-frequency state.
- Remaining defects: Xcode project/build/test verification pending; final visual direction waits for the user's admired reference.
- Commit SHA: pending first green M02 CI run.

To be completed after implementation:
- Loop Lab references inspected:
- TWXstars sources/docs/tests inspected:
- Apple HIG/SwiftUI references inspected:
- Existing behaviour preserved:
- Tests run and results:
- Simulator/iPhone review:
- Accessibility review:
- Performance observations:
- Remaining defects:
- Commit SHA:
