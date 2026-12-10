# Screen 04 — Live Jam

Status: **Build #61 passed the complete Live Jam automated gate on standard iPhone 13 and compact iPhone 13 mini. Session/kit continuity, truthful disconnected audio/camera states, absence of fake transport controls, Dynamic Type and Apple's AX3 accessibility audit all passed. Screenshot approval, actual VoiceOver and physical-iPhone review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## User goal

Arrive at the selected musical session and understand whether Live Jam is actually active, without confusing a navigation placeholder for real music or live sensing.

## M02 truth boundary

This screen is a truthful shell only.

- Production cannot navigate here while camera/SmartSpectra readiness is integration-pending.
- The DEBUG-only readiness fixture may enter the screen to verify route and session continuity.
- Audio engine state is **Not connected**.
- Camera sensing state is **Not connected**.
- No AVAudioEngine, AVAudioUnitSampler, AVFoundation capture session or SmartSpectra service is created by this screen.
- No music is playing in M02.
- Do not display play/pause/finish controls, a playhead, waveform, track meters, BPM, pulse/breath values, expression commands or any other invented live state.
- Real audio and sensing ownership belongs to their later implementation milestones, not to this SwiftUI view.

## Layout contract

1. Native navigation title: **Live Jam**.
2. A clear heading states that Live Jam is not active yet in this build.
3. A concise explanation says the kit is selected but live audio and camera sensing are not connected in M02.
4. The selected Sound Kit remains visible from the same JamSession.
5. A plain connection-status section:
   - Audio engine — Not connected.
   - Camera sensing — Not connected.
6. A concise statement that no music is playing and no camera session is running.
7. Native Back returns to the previous Readiness route; no custom transport or bottom action is shown.
8. Content scrolls naturally at large Dynamic Type sizes.

## State ownership and navigation

- JamSessionStore remains the only owner of current jam identity and selected kit.
- LiveJamView receives only the lightweight session ID and derives the selected kit from the current session.
- A stale session ID or missing selected kit displays an unavailable state; it cannot display another session's kit.
- AppCoordinator remains the navigation owner.
- The route is reached only through continueToLiveJam(sessionID:), which requires the current session, the matching topmost Readiness route and an eligible readiness state.
- No camera or audio resource is owned or created by this screen.

## Accessibility

- System typography and Dynamic Type.
- Semantic system colours with the proven accessible secondary-text treatment.
- Headings expose header traits.
- Status labels and values remain readable in VoiceOver and are not communicated by colour alone.
- ScrollView keeps all content available at AX3.
- Apple accessibility audit must pass on standard iPhone 13 and compact iPhone 13 mini at AX3.
- There are no interactive controls on this M02 shell; the native navigation Back action remains system-owned.

## Acceptance tests

### Unit

- Production integration-pending readiness cannot enter Live Jam.
- The explicit DEBUG fixture can enter Live Jam only once for the current session.
- A stale readiness route cannot advance a replaced/newer session.
- The Live Jam route retains the same session ID established at New Jam and selected in Sound Kit.

### UI

- The DEBUG fixture enters Live Jam with the selected Afro Groove kit.
- Audio engine and camera sensing both display **Not connected**.
- The screen explicitly states that no music is playing and no camera session is running.
- No Play, Pause or Finish control is exposed.
- Back returns to Readiness and preserves the selected kit.
- AX3 Dynamic Type and Apple's accessibility audit pass on both simulator sizes.
- A named AX3 screenshot is exported.

## References inspected for this slice

### Loop Lab

- AGENTS.md and skills/looplab/SKILL.md.
- UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md and UI-UX-QUALITY-GATE.md.
- M02-UI-SHELL-PLAN.md, LIVE-JAM-INTERACTION.md and MUSIC-ENGINE.md.
- SCREEN-03-CAMERA-READINESS.md, AppRootView.swift, AppCoordinator.swift, JamSession.swift and the existing app/UI tests.

### TWXstars engineering references

- influencer_home_screen.dart and for_you_screen.dart for preserving the existing navigation shell and state when returning.
- search_screen.dart and its functional tests for rejecting stale asynchronous work.
- custom_bottom_nav_bar.dart and for_you_navigation_test.dart for accessible hit areas, selected semantics and tests of actual actions.
- flutter-ui-phase1.md, flutter-ui-phase2.md and flutter-functional-ux-phase4.md for continuity, accessibility and deterministic fixture-based testing.

These are engineering lessons only; no Flutter implementation or TWXstars styling is copied.

### Apple guidance

- HIG Privacy: request protected-resource access only when the user invokes the feature that needs it, and explain the purpose clearly before the system prompt.
- HIG Designing for iOS and Layout: prioritize the main task, adapt to Dynamic Type and respect safe areas.
- SwiftUI ScrollView guidance: allow content that exceeds the display to remain accessible through scrolling.

## Remaining review

This is an M02 shell, not a claim that the Live Jam experience works. The user's screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain separate acceptance evidence. Real playback and sensor proof belong to later milestones.


## Build #55 — first Live Jam verification

- [x] SwiftUI screen compiled successfully.
- [x] All 21 app unit tests passed on the standard iPhone 13 simulator.
- [x] Live Jam session continuity, selected kit, truthful disconnected states and absence of fake transport controls were exercised.
- [x] 13 of the 14 UI tests passed; the new AX3 accessibility audit identified one contrast failure on the integration-pending explanatory text.
- [x] The audit was not weakened or filtered.
- [x] Corrected only that important status sentence to use the full semantic primary text colour; secondary metadata remains secondary.
- [ ] Rerun the complete standard and compact simulator suites on the corrected commit.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/dca5caed-d6ba-41fd-a325-08b52820c60b.


## Build #57 — Live Jam verification

- [x] The corrected integration-pending explanation passes the AX3 accessibility audit on the standard iPhone simulator.
- [x] The selected kit, truthful disconnected states, no-fake-controls assertions and Back continuity test passed.
- [ ] Full workflow is not green yet: a separate Readiness section-heading contrast finding stopped the standard run; compact iPhone verification was skipped.
- [ ] The Readiness heading fix must pass both standard and compact suites before Screen 04's automated gate is accepted.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/72f93284-88c3-4d6a-8928-b1143502eef8.


## Build #58 — full standard simulator run

- [x] Native SwiftUI app compiled.
- [x] LoopLabCore: 14/14 tests passed.
- [x] Native app unit tests: 21/21 passed.
- [x] 13/14 standard iPhone 13 UI tests passed.
- [x] Readiness AX3 audit passed after the section-heading contrast correction.
- [x] Home, Sound Kit, route continuity, saved-loop, Settings and Control Guide tests passed on the standard simulator.
- [ ] Live Jam AX3 audit still reports contrast failure on the integration-pending explanatory paragraph, even with SwiftUI .primary.
- [x] No audit was suppressed; the compact iPhone 13 mini step was correctly skipped after the standard UI suite failed.
- [x] Screenshot and failure diagnostics were exported; artifact deployment succeeded.
- [x] Replaced the paragraph's hierarchical .primary style with explicit dynamic Color(uiColor: .label) to use the same semantic UIKit label colour proven on Home.
- [ ] Rerun standard and compact simulator suites on the new commit.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/477fdc9e-f5de-4015-9a11-5cb5fb0ccfc7.


## Build #59 — Live Jam audit passed

- [x] Live Jam's AX3 accessibility audit passed on the standard iPhone 13 after switching its explanatory paragraph to explicit dynamic Color(uiColor: .label).
- [x] All 21 native app unit tests passed.
- [ ] The overall standard run stopped on a separate Readiness section-heading contrast issue; the compact run did not start.
- [ ] The combined standard + compact gate remains pending until Readiness uses the same explicit semantic label colour and both simulators pass.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/9ba545cd-dc90-46b3-a131-761fd153c0f6.


## Build #60 — contrast/layout investigation

- [x] Native app compiled and all 21 app unit tests passed.
- [x] The first four standard Home UI tests passed.
- [ ] Live Jam AX3 audit again flagged the long integration-pending paragraph despite explicit dynamic Color(uiColor: .label).
- [x] Aborted remaining tests after the known failure to conserve CI time; compact run did not start.
- [x] Restructured the intro into two shorter text nodes: “Your kit is selected.” and “Live audio and camera sensing are not connected in this M02 build.”
- [x] Both paragraphs now use explicit UIColor.label foreground colour, independent accessibility identifiers and exact UI assertions.
- [ ] Rerun the standard and compact simulator suites; do not relax Apple's audit.

Build report: https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/f412d79a-d9e1-4d06-bb51-d0bd9b53bbda.

## Build #61 — Live Jam automated gate passed

- [x] Live Jam's split explanatory copy passed Apple's AX3 contrast audit on both simulators.
- [x] The same JamSession and selected Afro Groove kit are retained through the DEBUG-only Readiness fixture route.
- [x] Audio engine and camera sensing remain truthfully Not connected; no Play, Pause or Finish controls are exposed.
- [x] Dynamic Type and the complete accessibility audit passed on iPhone 13 and iPhone 13 mini.
- [x] AX3 and selected-session screenshots were exported.
- [ ] User screenshot approval, actual VoiceOver spoken-navigation and physical-iPhone review remain open.

Build report: [Bitrise Build #61](https://app.bitrise.io/app/55ba1759-64aa-49b2-8055-27871cc9d860/build/ae7ff28f-3e33-424a-b1f1-cb03254fb57a).
