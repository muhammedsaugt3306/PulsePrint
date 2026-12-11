# Screen 02 — Sound Kit

Status: **Build #130 passes Sound Kit selection, state continuity, AX3 layout/touch-target and accessibility coverage on standard iPhone 13 and compact iPhone 13 mini as part of the 112/112 full M02 automated pass. No camera/audio resource is introduced here. Manual screenshot approval, actual VoiceOver and physical-iPhone review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## User goal

Understand the first sound palette, choose it for the current jam, and continue to camera consent/readiness without losing the jam identity.

## Product constraints

- The first and only available M02 kit is **Afro Groove**.
- The kit contains three understandable instrument roles: drums/percussion, bass, and keys/melody.
- The current JamSessionStore is the only owner of the selected kit. The view must not keep a second selected-kit copy.
- The M02 screen is a functional shell whose grayscale appearance is historical scaffolding. Apply the working blue-and-white tokens from FACEBOOK-INSPIRED-VISUAL-DIRECTION.md when this screen reaches its M06 styling slice; preserve the M02 state/navigation and audio-preview truth boundaries.
- Sound preview is not available until M04 implements actual audio playback. Do not show a preview button, fake waveform, playback animation or claim that audio is playing.
- Do not request camera permission or start camera/audio resources from this screen.

## Layout contract

1. Native navigation bar title: **Sound Kit**, with the standard iOS Back affordance.
2. Page heading: **Choose your sound**.
3. One concise instruction: **Pick the musical palette for this jam.**
4. One selectable kit row: **Afro Groove**, with a short description and a visible selected checkmark.
5. A plain three-row explanation of the kit's parts:
   - **Drums / percussion** — Set the rhythm and movement.
   - **Bass** — Anchor the groove and give it weight.
   - **Keys / melody** — Carry the tune and its harmony.
6. A full-width, safe-area-aware **Continue** action, disabled until the user explicitly selects Afro Groove.
7. Content scrolls at large Dynamic Type sizes; Continue remains reachable in the bottom safe-area inset.

## State and navigation ownership

- JamSessionStore.currentSession.selectedKit is the single source of truth.
- Selection is accepted only when the supplied sessionID matches the current session.
- Re-selecting the same kit is an idempotent no-op.
- Continue is accepted only for the current session, after a kit is selected, and while that session's Sound Kit route is the top route.
- Continue pushes AppRoute.readiness(sessionID:) using the same session ID.
- The readiness destination is only a route-confirmation placeholder in this slice. It must display the selected kit and explicitly state that camera access has not started.
- The native Back action from readiness returns to Sound Kit with the same selected kit.
- The native Back action from Sound Kit returns to Home. It must not start or leave an active camera/audio resource.
- Starting a new jam from Home creates a new session and does not inherit the previous kit selection.

## States

| State | Expected behaviour |
|---|---|
| No kit selected | Afro Groove is available but unselected; Continue is disabled. |
| Afro Groove selected | Checkmark and accessible value indicate selection; Continue is enabled. |
| Returning from readiness | Selection remains visible and Continue remains enabled. |
| Stale session route | Show a concise unavailable message; do not mutate another session or continue. |
| Future kit unavailable | Do not show fictional Lo-Fi Room or Night Drive choices in this M02 slice. |

There is no loading, offline, permission or audio-preview state on this screen because the screen performs no network, camera, persistence or audio work.

## Future M04 instrument-audition contract

The M02 shell remains non-interactive for audio: do not add preview buttons until M04 provides real playback. Once M04 is available, each of the three Afro Groove roles must have a clearly labelled audition action that plays actual local audio:

- Drums / percussion: a representative original hit or short groove.
- Bass: a short note aligned to the authored progression.
- Keys / melody: a short scale-safe motif or chord.

Preview state must remain separate from the selected-kit state. Preview audio must stop cleanly on completion, route exit, replacement preview or interruption. Use a consistent instrument symbol plus visible name and accessible action label; never use icon-only meaning or fake waveforms. The first kit does not include guitar. See [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md).

## Accessibility and platform behaviour

- Use system text styles so Dynamic Type changes the layout naturally.
- The kit row is a native SwiftUI Button with an explicit label, Selected/Not selected value, hint and stable identifier.
- The checkmark and accessibility value communicate selection; do not rely on tint alone.
- Keep the kit description as a separate accessible text element beside the native selection button; do not bury visible supporting copy inside a custom button label.
- Decorative selection borders must not participate in hit testing or block the native button action.
- Treat the 01/02/03 role numbers as decorative and hide them from VoiceOver; the instrument names and explanations remain accessible.
- Keep kit and Continue hit regions at least 44 × 44 pt.
- Use system semantic colours with adequate contrast in light and dark appearances.
- Keep the native NavigationStack Back behaviour and safe areas.
- No decorative animation; pressed feedback is provided by the kit ButtonStyle.

## Acceptance tests

### Unit tests

- Afro Groove selection updates the matching session once; selecting it again is idempotent.
- A stale session ID cannot change the current session.
- Continue is rejected before selection.
- Continue routes to readiness with the same session ID and selected kit.
- Repeated Continue cannot append a duplicate readiness route.
- Returning to Sound Kit preserves the selected kit.

### UI tests

- New Jam opens the real Sound Kit screen.
- Continue is disabled before selection and enabled after selecting Afro Groove.
- The readiness route displays Afro Groove and explicitly confirms camera access has not started.
- Back returns to Sound Kit with selection intact, then back to Home.
- Apple accessibility audit passes before and after selection.
- AX3 Dynamic Type keeps the kit and Continue actions visible/hittable.
- Kit and Continue hit targets meet the 44 pt requirement.
- Screenshots are exported for selected, restored and AX3 states on standard and compact simulators.

### Explicitly out of scope

- Sound preview, playback, sampler, audio engine, sequencer or real-time playhead (M04).
- SmartSpectra, camera permission, framing, position validation or live signal state (M03).
- Additional kits, artwork, custom fonts, colour palette, textures or final visual styling (requires the user's admired reference and later M06 design review).
- Saving kit assets or cloud sync.

## Preflight record

References inspected before implementation:

- AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, M02-UI-SHELL-PLAN.md, MILESTONE-02.md, MILESTONES.md.
- TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md.
- TWXstars: influencer_home_screen.dart, for_you_screen.dart, search_screen.dart, video_controller_cache.dart, flutter-ui-phase1.md, flutter-ui-phase2.md, flutter-ui-phase3.md, flutter-functional-ux-phase4.md, for_you_navigation_test.dart, for_you_media_cards_test.dart.
- Apple HIG: Buttons, Layout, Typography and Accessibility; SwiftUI Button and NavigationStack documentation.

Transferred lessons: preserve a single source of truth through navigation, reject stale session actions, keep the view free of camera/audio resource ownership, use deterministic injected test state, preserve native actions and verify actual accessibility/hit regions. TWXstars Flutter source and styling are not copied.

## Review note

The user explicitly instructed the project to proceed to Sound Kit after Build #44. Screen 01's screenshot approval, physical-iPhone review and actual VoiceOver review remain open; this screen work does not falsely close those manual Home gates.


## Build #53 verification

- Bitrise workflow status: **SUCCESS** on 2026-12-10.
- LoopLabCore: 14/14 passed.
- Standard iPhone 13: 16/16 app unit tests and 10/10 UI tests passed.
- Compact iPhone 13 mini: 16/16 app unit tests and 10/10 UI tests passed.
- AX3 Sound Kit selection now positions the full native button above the fixed Continue footer before activation while still verifying the real Selected value and enabled Continue state.
- Apple accessibility audits, navigation continuity, minimum touch targets and Dynamic Type checks are green on both simulator sizes.
- Selected, restored and AX3 screenshots were exported for both simulator sizes and deployed with the test results.
- No camera or audio resource was introduced by Screen 02.
- Manual screenshot approval, actual VoiceOver spoken-navigation review and physical-iPhone review remain open.

## Build #61 — Sound Kit regression passed

- [x] Sound Kit selected/restored navigation and same-session kit state passed on both simulators.
- [x] Continue/Back behaviour and selection semantics passed.
- [x] AX3 Dynamic Type and minimum touch-target checks passed.
- [x] Apple accessibility audit passed.
- [x] Selected, restored and AX3 screenshots were exported with the full test artifacts.
- [ ] User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

Build report: [Bitrise Build #61](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).


## Build #97 — Sound Kit cross-device verification

- [x] Light/dark Apple accessibility audits passed on both simulator sizes.
- [x] Selected-kit state, Continue/Back continuity and same-kit restoration passed.
- [x] AX3 Dynamic Type and minimum touch-target checks passed on both.
- [x] Sound Kit has no reported Build #97 failure; the full M02 workflow remains blocked by Live Jam and Your Loop compact heading contrast findings.
- [ ] Screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

## Build #130 — Sound Kit latest automated checkpoint

- [x] Standard + compact automated coverage green.
- [x] Selection/restoration, Continue/Back continuity, touch targets and accessibility remain covered.
- [ ] Screenshot approval, VoiceOver and physical-iPhone review remain open.
