# Screen 04 — Live Jam


## 2026-12-15 product-owner-approved Facebook-style Live Jam reference

The product owner approved a specific blue-and-white Live Jam mockup and requested implementation in its exact arrangement. The two phone panels represent the **top and lower scroll positions of one Live Jam page**. The page now uses a persistent Loop Lab brand header and four real top-level destinations (Live Jam, Create, My Loops, Explore), a prominent bounded camera-preview hero, tempo/bar row, Pulse/Breath cards, latest musical move, three instrument lanes, lower Live Changes/Instrument Mix/Quick Jam Controls/Your Body Your Music sections, and a fixed Restart/Pause/Finish dock.

This supersedes the earlier no-tab-row working constraint for these four actual product destinations. It does not authorise social-feed features or copied Facebook assets/trade dress. Each destination must be real; Explore is limited to available Afro Groove content and the Control Guide until more kits exist. An active jam cannot be silently discarded or keep sensing invisibly when the user changes tabs.

The camera preview is visible by default in sensing-mode Live Jam after explicit consent, with a user-controlled hide/show option. Use only SmartSpectra 3.5.0's SDK-owned imageOutput; do not start a second camera session, save frames or show a fake preview. Touch-only mode shows an honest camera-off hero. The complete screen/state/acceptance contract is in [LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md](LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md).

### M08 production-feel slice — tactile Live Jam controls (2026-12-14)

Status: **Automated acceptance GREEN; physical acceptance pending.** Latest app-source head `875989d` passed 467/467 on Core + iPhone 13 + iPhone 13 mini. Physical iPhone haptic feel, VoiceOver and product-owner visual review remain open.

- Live Jam must feel like a native musical instrument, not a webview or form stack. Every visible control must have an intentional hierarchy, full hit region, immediate pressed state and a meaningful state transition.
- The current slice transfers the useful TWXstars interaction pattern rather than its Flutter styling: press feedback is separate from action ownership, haptics are owned once, large-text semantics remain intact, and existing audio/sensing lifecycle owners are unchanged.
- Drums Light/Steady/Full and Keys Soft/Open/Lifted use a short native press-scale/fade and one selection haptic only when the authored state actually changes.
- Mute/Solo use the same compact tactile treatment and one selection haptic; transport and sensing restart use a light impact; Finish uses a medium impact because it is a major lifecycle transition but **not** a Save confirmation.
- Haptics use SwiftUI `sensoryFeedback`, remain enabled by default, and can be disabled from the native Settings & Privacy screen. The system remains responsible for whether supported hardware actually plays feedback.
- Reduce Motion removes the scale animation while retaining a visible pressed-state fade.
- Signal-driven haptics are intentionally deferred until physical-device tuning. Pulse/breathing changes must never create continuous vibration or duplicate touch haptics.
- This slice does not add fake animation, change the audio clock, change signal thresholds, change route ownership or alter the bar-quantized musical mapping.
- Physical-device acceptance must verify that the controls feel responsive, haptics are distinct but restrained, no action double-fires, and no control becomes obstructed by the fixed transport footer.

Preflight inspected for this slice: AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, M06-SCREEN-BY-SCREEN-PLAN.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md, current Live Jam source/tests, and TWXstars haptic_engine.dart, custom_bottom_nav_bar.dart, discovery_widgets_test.dart, and flutter-ui-phase1.md.

### M08 production-feel slice — performance-surface hierarchy (2026-12-14)

Status: **Implementation accepted in exact-head automated CI; physical visual acceptance pending.** The AX3 regression in the first header composition was fixed with an explicit vertical layout at accessibility Dynamic Type sizes; both light/dark audits remain enabled and pass on iPhone 13 and iPhone 13 mini.

The performance screen must read as one native musical surface rather than a vertical sequence of setup/settings sections.

- Session identity, bar position, Audio state and Camera state form one compact performance header.
- Touch-only mode removes the instructional “Tap a drum pattern below” callout once the jam has already begun.
- Sensing mode keeps a compact LIVE INPUTS strip because pulse/breath freshness is part of the contest proof, but it remains secondary to the musical lanes.
- Drums Light / Steady / Full controls are physically attached directly beneath the Drums lane they change.
- Keys Soft / Open / Lifted controls are physically attached directly beneath the Keys lane they change.
- Bass intentionally has no invented pattern selector. It remains part of the coherent authored groove, but the current validated contest mapping is pulse → Drums and breath → Keys.
- Fixed transport remains outside the scroll surface at the bottom; Finish remains in the top performance header.
- Existing accessibility identifiers and state semantics stay intact so visual consolidation does not weaken automation or VoiceOver.
- This slice changes presentation hierarchy only. It does not change SmartSpectra validation, musical thresholds, quantization, audio ownership, transport timing, mute/solo behavior or lifecycle recovery.

Automated hierarchy gate — GREEN (2026-12-14): exact app-source head `875989d061dcec9eeb67513ac7e81df7c9ef2c11`, CircleCI run `3806f3b6-3306-433d-b3fa-49f50ad14e75`, Core 21/21 + 184 unit/39 UI on each simulator = **467/467, zero failures**. The tests assert Drums selector follows Drums and remains above Bass, Keys selector follows Keys and remains above fixed transport, and touch-only mode has no sensing/setup heading.

Physical visual acceptance must still verify that the screen feels like a native instrument/game at first glance, the primary lanes dominate over explanatory text, selectors visually belong to the correct lane, and no selector is hidden behind the fixed transport footer. Use public key-free Release ARM64 Build 304 for touch-only/audio review: [IPA](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa), SHA-256 `6bbf0dc7245b1167c82cc79c1796b6fcacfddf6a9859e5ebc94a8b28d0ba6e6b`.

### M05.4 — visible chest-trace causality (2026-12-15)

The sensing-mode LIVE INPUTS surface now distinguishes the three implemented causes without becoming a vitals dashboard:

- **Pulse → Drums** keeps the fresh BPM status.
- **Breathing rate → Keys phrase** keeps the fresh breaths-per-minute status.
- **Chest movement → Keys tone** is a full-width secondary signal status beneath the two primary chips at normal text sizes and joins the vertical stack at accessibility Dynamic Type sizes.

The chest status never shows raw waveform amplitude or fabricated confidence. It says **Chest movement live** only after the trace interpreter has passed its warm-up, stability and dynamic-range gates and its last processed sample is no older than 1.5 seconds. It reports not-connected, connecting, reconnecting, stopping, unavailable, positioning, breath-needed, warm-up, stale/finding or invalid-signal states truthfully. The musical lanes remain visually dominant, and the separate latest-move surface still names the actual accepted musical effect.

Accessibility: each signal status is one VoiceOver element with a concise “value/status, affects target” label and a stable automation identifier. The signal statuses are informational, not buttons, so no fake hit target is introduced.

Preflight inspected for this slice: AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, M06-SCREEN-BY-SCREEN-PLAN.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md, this Live Jam spec, current Live Jam source/tests, and Apple SwiftUI accessibility documentation. No web/Flutter visual component was copied.

### M05.2 — authored Keys phrase controls and breathing states (2026-12-14)

- A second instrument-state control row now follows the Drums pattern controls: **Soft / Open / Lifted** for the Keys lane.
- The buttons are not decorative presets. Each selects a distinct authored Keys arrangement in the same composition vocabulary used by SmartSpectra breathing input.
- Touch selection changes the actual prepared Keys player and active Composition; sensor-driven selection is queued to the next bar.
- The selected state is exposed to VoiceOver. At accessibility text sizes the controls stack vertically rather than forcing a compressed horizontal row.
- Controls use the existing blue interaction tokens, SF Symbols and native Button semantics. The visual control height is 54 pt; the hit target remains above the 44 pt minimum.
- The row remains in the existing scroll content, while Pause/Resume stays fixed in the safe-area footer. UI automation verifies the Keys action is fully above the footer before tapping so it cannot accidentally pause the groove.
- No new navigation, sensor owner, audio owner or session state was introduced. `LiveJamAudioController` remains the state/action owner and `LoopAudioEngineOwner` remains the shared lazy audio owner.

### M05.2 automated gate — GREEN

- Exact head `eae121da5329063f204aa206737be9661900ea18`; CircleCI run `775af0cc-7599-48e7-9186-91ee5a877b80`.
- Core 21/21; iPhone 13 171 app unit + 39 UI; iPhone 13 mini 171 app unit + 39 UI; **467/467, zero failures**.
- Live Jam AX3 light/dark audits passed on both device sizes. The touch-only test selected Lifted and continued through the real Pause/Resume control path.
- Physical audio listening, real SmartSpectra pulse/breathing causality, VoiceOver spoken navigation and normal-size screenshot review remain open.
- Latest unsigned Release ARM64 physical-test package is Build 304: [https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa](https://livepersona.app/downloads/LoopLab-iOS-Build304-unsigned.ipa); SHA-256 `6bbf0dc7245b1167c82cc79c1796b6fcacfddf6a9859e5ebc94a8b28d0ba6e6b`. Its manifest reports `smartspectra_credential=not-embedded`, so it is for touch-only/audio review and live sensing must not be claimed from this IPA.

### Build #302 — M06 stage convergence accepted

Exact commit 3524227099facdf67bfea94b707a6a839d34086c passed the complete standard + compact workflow: Core 14/14, standard 89 unit + 24 UI, compact 89 unit + 24 UI. The normal-size stage screenshot, one-line Drums lane, truthful sample-time playhead, Mute/Solo controls and AX3 light/dark audits are accepted for the automated M06 gate.

### M07.0 Finish handoff

- Live Jam uses a compact **in-content** Finish with an explicit 44 pt minimum target only when the exact current session owns a genuine active Composition and playback is playing or paused. It is intentionally not a navigation-toolbar item after Apple audits exposed toolbar Dynamic Type/contrast failures.
- Finish is distinct from the bottom transport control; Pause/Resume/Restart remain transport actions.
- LiveJamView does not construct or persist a result. It calls the coordinator-owned Finish transition.
- The coordinator captures the Composition before stopping audio, clears the JamSession, and replaces the full New Jam route stack with a lightweight transient result ID.
- Back must never expose the finished Live Jam. The transient result owns one real Done action.
- No fake save/replay/share capability is exposed.

## M06 Impeccable convergence update — 2026-12-12

- The Live Jam stage keeps the existing open, non-card layout and all real M04.4–M04.6 audio behavior.
- The percussion lane now uses the stable **music.note** SF Symbol so the icon does not disappear on the supported iOS baseline.
- The stage label is shortened to **Drums** so all three lane identities remain one-line at normal text sizes; the Sound Kit keeps the fuller **Drums / percussion** teaching label.
- The playback footer uses spacing/background separation rather than a decorative divider line.
- The real 16-step pattern remains authored from Composition; the current sample-time playhead is made more legible with a 14-pt step height, brand tint on an empty current step, and solid action blue only when the current step is also a real audible event.
- This does **not** create a decorative timer, fake event, fake meter or synthetic animation. The playhead still comes only from the audio-clock transport.
- Mute/Solo semantics, 44-pt controls, session ownership, interruption behavior and background behavior are unchanged.
- XCUITest now exports a normal-size **LiveJam-playing** screenshot on both standard iPhone 13 and compact iPhone 13 mini in addition to the existing AX3 light/dark evidence.

### Preflight record

- Loop Lab preflight reviewed for the M05.2 Keys control row: AGENTS.md, skills/looplab/SKILL.md, UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, M06-SCREEN-BY-SCREEN-PLAN.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md, LIVE-JAM-EXPERIENCE.md, CORE-MUSICAL-INTERACTION-CONTRACT.md, current LiveJamView/audio controller/owner and focused tests.
- Impeccable review: native Button semantics, 4-pt spacing rhythm, semantic text styles, restrained blue selected state, no decorative card/border, 54-pt visual control height and accessible selected value. Dynamic Type switches the peer controls to a vertical stack.
- TWXstars transfer: preserve current state/action ownership, avoid stale asynchronous updates, keep controls responsive, maintain accessible hit areas and test actual selected-state transitions; no Flutter visual styling or component code is copied. The previously audited TWXstars shell/navigation, media-card and viewer interaction sources/tests remain the source references; this change is a native SwiftUI state-control row rather than a navigation/feed port.
- Apple/SwiftUI: use native SwiftUI Button and SF Symbols; preserve VoiceOver selected value and 44-pt minimum; fixed transport footer remains separate from scroll content. Xcode AX3 light/dark audits passed on standard and compact simulators. Physical VoiceOver and visual screenshot review remain open.
- TWXstars: current bottom-navigation semantics/state implementation, large-text/narrow-width UI tests and functional-UX preservation notes; no Flutter visual styling is copied.
- Apple HIG Buttons was rechecked on 2026-12-12. Prominent actions stay singular, hit regions stay at least 44 pt, and button hierarchy is not created by simply enlarging controls.


## Current M04.4 truth boundary — 2026-12-12

The M02 shell history below remains useful regression history, but it is no longer the current production-audio contract.

- The sensing-gated route still requires real readiness and must not pretend SmartSpectra is connected.
- Readiness now also offers **Play without camera**, a separate touch-only route that does not request or claim camera/sensing readiness.
- Both Live Jam modes may start the **real local base groove** because M04 audio is now implemented. Sensing readiness and local audio readiness are independent.
- `LiveJamAudioController`, owned by `AppCoordinator`, prepares the deterministic eight-bar Afro Groove and drives the real `LoopAudioEngine`. `LiveJamView` does not own AVAudioEngine.
- Playback state is truthful: Starting, Playing, Paused, Interrupted/failed. Bar position is shown only from the M04.3 AVAudioPlayerNode sample-time transport.
- Touch-only mode labels camera sensing **Off — touch only**. Sensing mode still labels it **Not connected** until M03 integration is real.
- Pause/Resume are legitimate because they call the real audio owner. M04.5 adds separate real Mute/Unmute actions for each instrument lane, backed by AVAudioPlayerNode gain. Back stops playback. Backgrounding pauses; foregrounding never silently resumes. Audio interruptions stop and require explicit restart.
- No Finish action is exposed yet because the real result/save flow is M07.
- No pulse, breathing, LIFT, SPARK, telemetry, waveform or track-activity success state is shown until the respective real owners accept/apply it.
- Build #277 is the first full M04.4 simulator gate; this document does not mark it green before that result.

### M04.4 UI acceptance additions

- Production integration-pending Readiness keeps the sensing Continue control disabled.
- Play without camera is enabled, labelled and at least 44 × 44 pt.
- Touch-only Live Jam reaches real **Playing** audio state and exposes a real bar position.
- Pause changes the actual playback owner to paused; Resume restarts the same prepared loop.
- Camera status remains Off — touch only.
- AX3 light/dark accessibility audits remain mandatory after the real playback UI appears.
- Route exit and lifecycle changes never leave an orphaned playback owner.


Status: **Build #130 passes Live Jam M02 shell coverage and accessibility on standard iPhone 13 and compact iPhone 13 mini as part of the 112/112 full automated pass. The screen remains a truthful shell: audio engine Not connected, camera sensing Not connected, no invented live values or playback controls. Manual screenshot approval, actual VoiceOver and physical-iPhone review remain open.**
Date: 2026-12-10.
Milestone: M02 — Native iOS foundation.

## Forward product direction — not part of the M02 shell

The proposed real Live Jam interaction is documented in [LIVE-JAM-EXPERIENCE.md](LIVE-JAM-EXPERIENCE.md). It defines the instrument-stage hierarchy, signal-to-music feedback, optional self-view decision and contest-aligned acceptance criteria for M04–M06. It does not authorise changing this M02 truth boundary: until audio and live sensing are genuinely connected, this screen must continue to show the disconnected state and must not expose simulated controls or values.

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
3. The selected Sound Kit remains visible from the same JamSession, exactly once.
4. A plain connection-status section:
   - Audio engine — Not connected.
   - Camera sensing — Not connected.
5. The title and two status rows are the complete M02 state explanation. Do not add a redundant “Your kit is selected” sentence or a second paragraph restating the disconnected rows.
6. Native Back returns to the previous Readiness route; no custom transport or bottom action is shown.
7. Content scrolls naturally at large Dynamic Type sizes.

## State ownership and navigation

- JamSessionStore remains the only owner of current jam identity and selected kit.
- LiveJamView receives only the lightweight session ID and derives the selected kit from the current session.
- A stale session ID or missing selected kit displays an unavailable state; it cannot display another session's kit.
- AppCoordinator remains the navigation owner.
- The route is reached only through continueToLiveJam(sessionID:), which requires the current session, the matching topmost Readiness route and an eligible readiness state.
- No camera or audio resource is owned or created by this screen.

## Accessibility

- System typography and Dynamic Type.
- Semantic system foreground/background colours on every text node, including an explicit `AccessibleSemanticColors.label(for:)` foreground on the Live Jam title; the scroll content and ScrollView retain their explicit system-background surfaces.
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
- The selected kit appears once in its own section; no redundant `liveJam.kitSelected` text node remains.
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

- Direct source review in `rahmon-tech/twxstars`: `influencer_home_screen.dart`, `for_you_screen.dart`, `search_screen.dart`, `video_controller_cache.dart`, `custom_bottom_nav_bar.dart`, `for_you_navigation_test.dart` and `ui_fixture.dart`.
- Phase documents reviewed: `flutter-ui-phase1.md`, `flutter-ui-phase2.md`, `flutter-ui-phase3.md`, `flutter-functional-ux-phase4.md`, `flutter-feed-auth-phase6.md` and `flutter-explore-filter-recovery-phase8.md`.
- Transferable lessons applied: preserve state/scroll position when returning through navigation; invalidate stale asynchronous results with generation ownership; give native resources one explicit owner and deterministic disposal; inject controlled fixtures and block network access in UI tests; preserve accessible hit areas and semantic labels. JamSessionStore remains the source of truth for the selected kit, and this M02 view creates no camera/audio resources.
- Compared `LiveJamView.swift` with the passing `ReadinessPlaceholderView.swift` and `SoundKitView.swift`. Within Live Jam, the title was the only text node without an explicit semantic label foreground; Build #82 showed the parent background surface alone was insufficient.

These are engineering lessons only; no Flutter implementation or TWXstars visual styling is copied.

### Apple guidance

- Apple HIG Accessibility and SwiftUI documentation for `View.background(_:ignoresSafeAreaEdges:)` and `ScrollView`: use semantic system colours, maintain readable foreground/background contrast in both appearances, support Dynamic Type and keep overflowing content scrollable.
- HIG Privacy: request protected-resource access only when the user invokes the feature that needs it, and explain the purpose clearly before the system prompt.
- Actual VoiceOver spoken-navigation and physical-device review remain manual acceptance items.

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


## Build #80 — Live Jam title contrast follow-up

- The standard iPhone UI suite identified one remaining Apple AX3 contrast finding on the Live Jam title after the redundant “Your kit is selected” text node was removed.
- Build #80 was stopped so the next commit could test an explicit semantic system-background surface behind the scroll content.
- This was not a complete standard/compact acceptance run.

## Build #81 — explicit semantic content surface candidate

- Commit `1fa4285` added `AccessibleSemanticColors.background(for:)` behind the Live Jam scroll-content container, in addition to the ScrollView background.
- Build #81 was aborted before a complete test result after review found that `testReadinessReadyFixtureCanContinueThroughTestOnlyNavigation` still asserted the removed `liveJam.kitSelected` element.
- Commit `614ea3e` corrected the stale assertion to verify the selected kit appears once in its dedicated section and the redundant text node stays absent; Build #82 confirmed the navigation test passes. Commit `060c9b4` added the explicit semantic label foreground, and Build #83 confirmed the Live Jam AX3 audit passes.
- The AX3 audit remains enabled and unmodified. A complete standard iPhone 13 and compact iPhone 13 mini run is still required before accepting this correction.


## Build #82 — explicit background alone did not clear title contrast

- [x] LoopLabCore: 14/14 passed.
- [x] Native app unit tests: 27/27 passed.
- [x] Standard iPhone 13 UI tests: 13/14 passed. The corrected same-session navigation test passed.
- [ ] `testLiveJamPassesAccessibilityAuditAtAX3` still reports a contrast failure for `liveJam.title` (“Live Jam is not active yet”).
- [ ] Compact iPhone 13 mini suite was skipped after the standard-device failure.
- [x] XCUITest screenshot export, failure diagnostics and result-bundle artifact deployment succeeded; Bitrise credit cost was 0.
- [x] The explicit system-background surface from Build #81 was retained; Build #82 shows that the title also needs an explicit semantic label foreground.
- [ ] Next: apply `AccessibleSemanticColors.label(for: colorScheme)` to the title and rerun the strict standard + compact suites. Do not relax or remove Apple's audit.


## Build #83 — Live Jam AX3 audit passed

- [x] Build #83 passed the Live Jam title contrast audit once after `AccessibleSemanticColors.label(for: colorScheme)` was applied to the heading; Build #85 reproduced the same finding, so this is not accepted as stable.
- [x] Same-session selected-kit/navigation regression test passed.
- [ ] The full standard UI suite still failed on the separate Readiness “WHY THE CAMERA” contrast finding; the compact iPhone 13 mini suite was skipped.
- [x] Build #83 exported the Live Jam AX3 screenshot and full XCUITest diagnostics; artifact deployment succeeded at 0 credits.
- [ ] Screen 04 is not fully accepted until the compact suite passes after the Readiness issue is corrected.


## Build #85 — title contrast still fails after foreground correction

- [x] LoopLabCore 14/14 and native app unit tests 27/27 passed.
- [ ] `testLiveJamPassesAccessibilityAuditAtAX3` again reports contrast failure on `liveJam.title` (“Live Jam is not active yet”), despite explicit semantic label foreground and parent system-background surfaces.
- [x] Readiness AX3 passed in the same run after its inner content surface was added.
- [x] Standard iPhone 13 UI suite: 13/14 passed; Live Jam title was the only reported failure.
- [ ] Compact iPhone 13 mini suite was skipped after the standard failure.
- [x] Screenshot export, diagnostics and XCUITest result-bundle deployment succeeded; Bitrise credit cost was 0.
- [x] Build #86 tested a direct system-background fill on the title Text; the AX3 contrast audit still failed. The Xcode test worker was aborted after all standard UI results were emitted; compact did not run.
- [x] Build #87 tested the full-height root/ScrollView surface alignment; the Live Jam title contrast audit still failed.
- [ ] Next: change only the large title foreground to SwiftUI `.primary`, retaining the current root/content backgrounds and the strict audit.


## Build #86 — title-level fill did not resolve contrast

- [x] LoopLabCore 14/14 and native app unit tests 27/27 passed.
- [ ] `testLiveJamPassesAccessibilityAuditAtAX3` again reports contrast failure on `liveJam.title` despite the explicit semantic foreground and direct title background fill.
- [x] Readiness AX3 passed in the same run.
- [x] Standard iPhone 13 UI suite: 13/14; Live Jam title was the only reported failure.
- [ ] Compact iPhone 13 mini did not run.
- [x] Build #86 was aborted after the Xcode test step stopped emitting output; Bitrise cost 0 credits. The test log already contained the standard UI results, but no final screenshot/result-bundle deployment completed.
- [ ] Next: align Live Jam's root/ScrollView container surfaces with Readiness; do not change the Apple audit or its thresholds.


## Build #87 — root surface alignment did not resolve title contrast

- [x] LoopLabCore 14/14 and native app unit tests 27/27 passed.
- [ ] `testLiveJamPassesAccessibilityAuditAtAX3` again reports contrast failure on `liveJam.title`.
- [x] Readiness AX3 passed in the same standard run.
- [x] Standard iPhone 13 UI suite: 13/14. All other 13 UI tests passed.
- [ ] Compact iPhone 13 mini did not run.
- [x] All 14 UI test methods emitted results; the Xcode worker did not finalize and was aborted. Bitrise cost 0 credits; no final artifacts were deployed.
- [ ] Next: isolate the large title's UIKit-to-SwiftUI semantic foreground bridge by switching only that heading to `.primary`.


## Build #97 — compact section-heading finding

- [x] Main Live Jam title passes AX3 in light and dark appearances on standard iPhone 13 and compact iPhone 13 mini.
- [x] Standard iPhone 13 Live Jam light/dark audits passed.
- [ ] Compact iPhone 13 mini reports contrast failure on the visible SELECTED KIT section heading in both light and dark appearances.
- [x] The finding is visible and remains fatal; the visibility-aware test helper does not defer it.
- [ ] Next: attach the same explicit semantic system-background surface already used by the title to both Live Jam section headings, add stable identifiers, and verify the selected-kit and connection headings while visible.

## Build #130 — Live Jam latest automated checkpoint

- [x] Standard + compact automated coverage green.
- [x] Live Jam light/dark accessibility coverage passes on both simulator sizes.
- [x] Same-session Sound Kit continuity remains covered.
- [ ] Real sensing is M03 and real audio is M04; neither is claimed here.
- [ ] Manual screenshot, VoiceOver and physical-iPhone review remain open.


## M06 truthful instrument-stage implementation — 2026-12-12

Status: **IMPLEMENTED IN SOURCE; full standard + compact regression pending.**

This slice turns the real M04.4 playback state into the richer Live Jam stage requested by the product owner without inventing sensing activity.

### Source of truth

- LoopTransportPosition now exposes a sixteenth-note step index and step progress using the same rendered frame count that already drives bar/beat projection.
- LiveJamAudioController retains the actual active Composition and exposes only authored MusicalEvent step positions for the current audio-clock bar.
- LiveJamView renders exactly three lanes: Drums / percussion, Bass, Keys / melody.
- Each lane is 4 beat groups × 4 steps. Filled cells mean an authored MusicalEvent exists at that step. The outlined current cell is the real sample-time playhead.
- Paused playback freezes the last projected step. Interrupted/stopped playback has no moving playhead.
- No pulse, breathing, expression, face-landmark, waveform, meter or fake scan visual is introduced.

### Visual craft

- Reuse the shared blue-and-white LoopLabTheme; no one-off blue values.
- Keep native title/body roles, shared 24 pt horizontal margins and deliberate 8/16/28 pt grouping.
- Instrument lanes remain open content groups rather than nested bordered cards.
- Each lane uses one compact SF Symbol mark and one 16-step strip. The cells are decorative for VoiceOver; the lane is one combined accessible element describing authored-step count, playback state, bar and current step.
- No explicit playhead animation is applied; the UI only redraws from the coalesced real transport projection.

### References rechecked

- Loop Lab: UI-DESIGN-STANDARD.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md and M06-SCREEN-BY-SCREEN-PLAN.md.
- Impeccable native references re-read: ios.md, layout.md, typeset.md, audit.native.md and polish.md. Applied: native hierarchy, Dynamic Type, 44 pt controls, consistent SF Symbols, deliberate spacing rhythm, semantic tokens and functional truth before decoration.
- The current connector could not reopen the private TWXstars raw source paths; retained Loop Lab reference records from prior direct inspection remain the source for resource ownership, stale-request guards, navigation continuity and accessibility lessons. No Flutter implementation or styling is copied.

### Automated acceptance additions

- LoopTransportTests now cover exact sixteenth-note boundaries.
- LiveJamAudioControllerTests prove lane steps come from the same Composition prepared for playback and follow the current audio-clock bar.
- Touch-only UI coverage requires all three accessible instrument lanes plus real bar/step position before Pause/Resume.
- Existing strict fresh-launch AX3 Apple audits remain enabled on both simulator sizes and appearances.


### Build #291 — first real-stage accessibility finding

- Source compiled and the standard iPhone 13 suite reached the Live Jam AX3 audits.
- The only reported failures were light/dark Text clipped findings for the historical SELECTED KIT micro-heading.
- The real stage, transport projection and audio state machine did not report a failure.
- The captured AX3 screenshot showed the problem clearly: the prior title/copy hierarchy consumed too much vertical space and the redundant selected-kit label entered the lower viewport partially.
- Production correction: normal Live Jam title is reduced to title3; accessibility sizes use headline; explanatory copy is shorter; section spacing is tightened; the redundant SELECTED KIT heading is removed; Afro Groove and the real BAR n / 8 value form one compact summary row.
- The strict fresh-launch Apple audit remains enabled. Build #292 is the required replacement full standard + compact regression.


## M04.5 / M06 lane interaction update — 2026-12-12

- Each real instrument lane has one compact Mute/Unmute action.
- Mute does not change the composition, step pattern or transport. It changes only that track player's real gain.
- The playhead remains driven by the audio sample clock. There is no decorative meter or fake activity animation.
- Muted lanes keep their authored pattern visible but subdued; the user can still understand the arrangement.
- VoiceOver receives explicit Mute/Unmute labels and state; targets remain at least 44 × 44 pt.
- This slice intentionally does not add Solo, step editing or Finish. Those require their own state/interaction contracts.


## M04.5 / M04.6 mixer-control checkpoint — 2026-12-12

- Build #294 closes the automated M04.5 Mute/Unmute gate: 230/230 executions passed across LoopLabCore, standard iPhone 13 and compact iPhone 13 mini.
- M04.6 adds one real Solo/Unsolo control per lane. Solo is single-selection and changes the same AVAudioPlayerNode gains used by mute; the audio-clock transport continues unchanged.
- Mute and Solo remain independent. A muted soloed track stays silent; leaving solo restores the previously stored mute mix.
- Non-solo lanes may be visually subdued while a solo is active, but their authored pattern remains visible.
- No standalone lane-focus state is added yet because focus has no real editing/detail task in this slice.
- **Finish remains unavailable.** A Finish control must not appear until AppCoordinator/session state owns an actual stop-and-result transition. Durable save/replay/export still belongs to M07.

### M04.6 UI/UX preflight record

- Loop Lab references inspected: AGENTS.md, SKILL.md, UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, M06-SCREEN-BY-SCREEN-PLAN.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, this screen contract and the current Live Jam controller/view/tests.
- TWXstars references inspected: custom_bottom_nav_bar.dart, explore_filter_header_test.dart and flutter-functional-ux-phase4.md. Transfer only the interaction discipline: explicit selected semantics, preserved state, comfortable hit regions, narrow-width / enlarged-text checks and no duplicate side effects.
- Apple references checked: current HIG Buttons, Toggles and Accessibility plus SwiftUI accessibility modifiers. Solo behaves as a toggle button with a visible selected treatment; controls retain at least a 44 × 44 pt hit region and do not rely on color alone. The selected Solo label uses semantic primary text on the brand-tint surface instead of blue-on-blue tint, preserving stronger contrast in light and dark appearances.
- Existing behavior preserved: one audio owner, sample-time transport, authored patterns, pause/resume/restart, Mute state, scene/interruption handling and truthful sensing status.
- Accessibility hardening: normal text sizes keep Solo and Mute inline; accessibility Dynamic Type moves the mixer controls below the lane identity rather than shrinking labels or touch targets.


### Build #297 — Solo gate accepted

- Exact Solo commit b3985610f794d0e69cebbefa36a05d06a4b8c860 passed the full standard + compact workflow.
- LoopLabCore 14/14; standard iPhone 13 89 app unit + 24 UI; compact iPhone 13 mini 89 app unit + 24 UI; **240/240 total, 0 failures**.
- The existing AX3 Live Jam audits passed in light and dark appearance on both simulator sizes.
- This is automated evidence only; physical-iPhone sound and interaction review remains separate.



## Accepted Finish bridge

The Finish action is governed by [FINISH-RESULT-FLOW.md](FINISH-RESULT-FLOW.md). M07.0 now owns the coordinator/session/result transition and passed the exact standard + compact CircleCI gate on tested head 45ad6fc93fe86cb24aada208435a202f008e1e3a. Older no-Finish statements above are historical M02/M04 acceptance records, not the current Live Jam contract.
