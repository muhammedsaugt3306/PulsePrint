# Screen 02 — Sound Kit

Status: **M04.2 automated gate GREEN in Build #269. Standard and compact simulators each passed 55/55 app unit + 23/23 UI tests, including Sound Kit light/dark audits, AX3 and all three Preview hit targets. Build #270 is the public Release device candidate. Physical listening, screenshot approval and actual VoiceOver review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## User goal

Understand the first sound palette, choose it for the current jam, and continue to camera consent/readiness without losing the jam identity.

## Product constraints

- The first and only available M02 kit is **Afro Groove**.
- The kit contains three understandable instrument roles: drums/percussion, bass, and keys/melody.
- The current JamSessionStore is the only owner of the selected kit. The view must not keep a second selected-kit copy.
- The M02 grayscale appearance is historical scaffolding. This bounded M04.2 slice applies the shared blue-and-white tokens to selected and audition states without claiming the entire M06 visual review is complete.
- M04.2 provides three real local instrument auditions. The AVAudioEngine service is created only after an explicit Preview tap; no camera permission or sensing session starts here.
- Do not show fake waveforms, fabricated progress or a playing state unless the real preview controller reports it.

## Layout contract

1. Native navigation bar title: **Sound Kit**, with the standard iOS Back affordance.
2. Page heading: **Choose your sound**.
3. One concise instruction: **Pick the musical palette for this jam.**
4. One selectable kit row: **Afro Groove**, with a short description and a visible selected checkmark.
5. Three instrument rows with a real, labelled Preview action:
   - **Drums / percussion** — Set the rhythm and movement; Preview plays a one-bar percussion groove.
   - **Bass** — Anchor the groove and give it weight; Preview plays a progression-safe bass phrase.
   - **Keys / melody** — Carry the tune and its harmony; Preview plays a scale-safe motif.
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
| Preparing preview | The selected instrument shows a truthful preparing/cancel action; other instruments can replace it. |
| Playing preview | The selected instrument shows Stop; no other track plays; the state clears after one bar. |
| Preview failed | Show concise retry guidance; do not claim audio started. |
| Route exit / interruption | Stop the preview and return to idle; never auto-resume unexpectedly. |

The screen has no network or camera state. Audio audition has explicit preparing, playing, retryable-failure and idle states; it is local and starts only after a Preview tap.

## Future M04 instrument-audition contract

M04.2 implements the audition contract. Each of the three Afro Groove roles has a clearly labelled action that plays actual local audio:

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
- Keep kit, each Preview action and Continue hit regions at least 44 × 44 pt.
- Preview actions have explicit VoiceOver labels, values and hints; selected-kit state remains a separate accessible value.
- Use the shared LoopLabTheme blue tokens for selected and active audition states in both appearances.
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

- Full-loop transport, sequencer, real-time playhead, mix controls and final sound-quality approval (remaining M04/M05).
- SmartSpectra, camera permission, framing, position validation or live signal state (M03).
- Additional kits, artwork, custom fonts, colour palette, textures or final visual styling (requires the user's admired reference and later M06 design review).
- Saving kit assets or cloud sync.

## Preflight record

References inspected before implementation:

- AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, SCREEN-ARCHITECTURE.md, M02-UI-SHELL-PLAN.md, MILESTONE-02.md, MILESTONE-04.md, MILESTONES.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md and its ios/typeset/layout/critique/audit.native/polish playbooks.
- TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md.
- TWXstars: influencer_home_screen.dart, for_you_screen.dart, search_screen.dart, video_controller_cache.dart and for_you_navigation_test.dart. Transferred lessons: explicit native-resource ownership/disposal, mounted/stale-request guards, preserving navigation/scroll state and testing actual transitions; no Flutter code or visual styling is copied.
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


## M04.2 implementation record — 2026-12-12

- Added SoundKitPreviewController, injected from AppCoordinator, with lazy audio-engine creation and generation-safe asynchronous preparation.
- Each instrument Preview action builds the same deterministic one-bar, 96 BPM Afro Groove composition and asks the engine to play only the corresponding track.
- The one-bar audition is 2.5 seconds. The controller stops the engine at completion; the engine also stops on interruption or output-route removal.
- Preview actions are independent from kit selection and do not start SmartSpectra or camera permission.
- Added unit coverage for one-bar composition, requested track, switching, stop, auto-completion, preparation failure, cancellation race, interruption and shutdown.
- Added UI coverage for all three accessible Preview actions and minimum hit targets.
- Build #254 passed the M04.1 renderer tests but predates M04.2. Next full regression and physical-iPhone audition remain open.


## M04.2 lifecycle correction — 2026-12-12

The initial audition prototype used a 2.5-second task delay to stop the buffer. That was replaced with the AVAudioPlayerNode data-played-back callback so the UI state follows actual audio completion rather than a wall-clock estimate. ScenePhase now stops playback when the app leaves the active state. An interruption state gives the user a truthful recovery message without auto-resuming.


## Build #269 automated acceptance

- Sound Kit light and dark Apple accessibility audits passed on both iPhone 13 and iPhone 13 mini.
- The Preview actions for drums, bass and keys all meet the minimum accessible hit target after the Build #266 regression finding.
- Disabled Continue and the introductory explanation pass contrast in both appearances.
- Selection/Continue/Back continuity and AX3 Dynamic Type still pass.
- Audio-preview controller coverage is 11/11 on each simulator target.
- Physical-device sound and spoken VoiceOver behaviour are still manual gates.
