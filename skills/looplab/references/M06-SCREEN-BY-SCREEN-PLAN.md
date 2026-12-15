# Loop Lab — M06 screen-by-screen UI/UX plan

Status: **Planning active. The blue-and-white direction is recorded; Home is the first bounded visual prototype. Full production rollout remains staged behind the relevant M03–M07 functional owners.**
Date: 2026-12-11.
Design authority: product owner + Apple HIG + Loop Lab product contracts.
Visual reference: FACEBOOK-INSPIRED-VISUAL-DIRECTION.md.

## 2026-12-12 Impeccable convergence pass

A screenshot-driven convergence pass is active across the four implemented main-flow screens. It is not a redesign and it does not change domain ownership.

Observed real-simulator findings and bounded corrections:
- **Home:** hierarchy is clean; the New Jam control is changed from the oversized system capsule treatment to a 48-pt prominent rounded rectangle while preserving the same action and identifier.
- **Sound Kit:** the percussion row reserved icon space but drum.fill did not render in the captured supported-baseline simulator. It is replaced with the stable music.note symbol; preview/select behavior is unchanged.
- **Readiness:** the captured screen is too text-heavy and separator-driven. Copy is distilled, the nav title becomes **Camera Setup**, guidance becomes three concise icon-led one-line instructions, divider lines are removed, and the disabled/active Continue surface uses the same restrained rounded-rectangle language as the rest of the flow. A follow-up screenshot showed Current status beginning half-hidden behind the fixed footer, so secondary guidance sentences were removed to keep the important state visible sooner. Truth states remain unchanged.
- **Live Jam:** AX3 evidence is healthy but is not a valid proxy for normal-size product aesthetics. A new normal-size **LiveJam-playing** screenshot is added to every standard/compact UI run. The real audio-clock playhead receives a stronger but truthful visual treatment; the percussion stage label is shortened to **Drums** and the footer divider is removed to keep lane rhythm consistent. No fake movement or telemetry is introduced.

Acceptance for this pass requires the normal-size screenshots, standard + compact regressions, unchanged AX3 audits, preserved 44-pt targets, and no callback/route/audio/sensing behavior regressions.


### Build #302 acceptance

- Exact commit 3524227099facdf67bfea94b707a6a839d34086c passed the complete standard + compact workflow.
- Core 14/14; standard 89 app unit + 24 UI; compact 89 app unit + 24 UI; **240/240 total**.
- Normal-size Home, Sound Kit, Camera Setup and Live Jam screenshots are now part of the acceptance evidence, alongside AX3 light/dark audits.
- Builds #300 and #301 were superseded only for CI infrastructure reasons; no product source was changed in response.
- The current main-flow presentation is accepted for this automated M06 gate. Do not reopen it for speculative cosmetic changes without a concrete screenshot, accessibility or product defect.
- Next slice is the truthful M07.0 Finish/result bridge.


## 1. Purpose

This plan turns the user's request for a Facebook-inspired blue-and-white identity into a coherent native iOS experience.

It does not mean cloning Facebook. Loop Lab is a musical game. The UI must help a first-time user start a jam, understand what the app is sensing, hear and shape a groove, and keep the music they made.

The grayscale M02 shell is now treated as engineering scaffolding and a historical test baseline. It is not the final visual target.

## 2. Product journey and navigation

Six core screens remain:

1. Home / My Loops.
2. Sound Kit.
3. Camera Consent & Position / Readiness.
4. Live Jam.
5. Your Loop / Arrange.
6. Control Guide.

Settings & Privacy is a supporting destination. iOS permission prompts, confirmation alerts and the native share sheet remain system-owned surfaces.

Primary flow:

Home → New Jam → Sound Kit → Camera Consent / Readiness → Live Jam → Your Loop / Arrange

Secondary routes:
- Home → saved LoopID → Your Loop (never start camera).
- Home → Control Guide.
- Home → Settings & Privacy.

No permanent social feed, profile, follower, messaging, notification or social tab is introduced. No new route is added merely to imitate Facebook.

## 3. Global layout and interaction rules

- Use the tokens in FACEBOOK-INSPIRED-VISUAL-DIRECTION.md; never hard-code one-off blue values in individual views.
- Keep native NavigationStack and iOS Back behaviour.
- Keep one primary action per screen.
- Use native SF Symbols with visible text labels where meaning is not universal.
- Keep content aligned to shared leading/trailing edges.
- Use spacing and proximity before adding cards, borders or shadows.
- Keep ordinary touch targets at least 44 × 44 pt.
- Preserve Dynamic Type, VoiceOver, Reduce Motion, light/dark appearance, safe areas and increased contrast.
- Do not show any sensor, camera, playback, waveform, saved-loop or export state unless its real owner supplies it.
- Keep high-frequency SDK samples and audio scheduling outside broad SwiftUI view state.
- Keep each screen's state owner and resource lifecycle unchanged during a presentation-only redesign.
- Use actual content from the local library. Never invent sample loops, covers, metrics or social proof.

## 4. Screen 01 — Home / My Loops

**User job:** Start a new jam or reopen a real saved loop.

**Visual hierarchy:**
1. Compact Loop Lab header and Settings action.
2. Short title and one-sentence explanation.
3. Filled blue New Jam action.
4. Your Loops section with real saved items or a truthful empty/error/loading state.
5. A quiet Control Guide link.

**Working layout:**

    Loop Lab                                      [Settings]

    Make a new loop
    Start with a sound kit, then shape the groove as it plays.

    [ +  New Jam ]       ← primary blue action

    Your loops

    [icon]  Real loop title                         >
            Afro Groove · duration
            Created date

    Learn the controls                              >

**Empty state:** Keep New Jam prominent. Show a short message such as “Your first loop will live here.” A small native music glyph may support the empty state, but do not show a fabricated cover or sample loop.

**Populated state:** Show real stored title, kit, duration and creation date. Current LoopSummary does not contain cover artwork; do not invent thumbnails. Real cover art belongs to the M07 persistence/result work.

**Loading/error:** Keep New Jam usable. Loading and retry belong to the Your Loops section only. Preserve the last successful library snapshot after a failed refresh.

**Actions and state ownership:** Preserve the existing HomeViewModel, LoopLibraryRepository, AppCoordinator and JamSessionStore contracts. New Jam creates one session; saved-loop navigation carries only a LoopID; Home does not start camera/audio.

**First prototype scope:** Apply the shared blue/white tokens, improve the Home title scale, brand header, New Jam button, saved-loop row grouping and guide link. Preserve all current accessibility identifiers and callbacks.

## 5. Screen 02 — Sound Kit

**User job:** Understand the available sound palette and choose it for this jam.

**Visual hierarchy:**
1. Native inline navigation title.
2. “Choose your sound” heading and short instruction.
3. Afro Groove selection as the clear current kit.
4. Three instrument-role rows: Drums / percussion, Bass, Keys / melody.
5. Fixed blue Continue action.

**Working layout:**

    Sound Kit

    Choose your sound
    Pick the musical palette for this jam.

    [Afro Groove                         ✓]
    Rhythm-led, built around three parts.

    [Drums / percussion]  Set the rhythm and movement.
    [Bass]                Anchor the groove.
    [Keys / melody]       Carry the tune and harmony.

    [Continue]            ← fixed safe-area action

**Selected state:** Implemented with a subtle shared-token blue tint and blue checkmark, plus a VoiceOver “Selected” value. Avoid heavy rectangular borders.

**Audition state:** M04.2 implements three real local Preview actions. Drums previews a one-bar percussion groove, Bass a progression-safe phrase, Keys a scale-safe motif. Only one plays at a time; previewing is distinct from selecting the kit and stops on completion, route exit, replacement or interruption.

**Preserve:** JamSessionStore remains the only selected-kit owner. Continue retains the same session ID. Audio is created lazily only after an explicit audition tap; no camera permission or sensing session starts on this screen.

## 6. Screen 03 — Camera Consent & Position / Readiness

**User job:** Understand camera use, consent deliberately and position the iPhone for reliable sensing.

**Visual hierarchy:**
1. Clear privacy statement before any permission request.
2. A concise positioning guide for face and upper chest.
3. A real SDK-owned preview only if preview output is explicitly enabled and physically verified; otherwise no fake camera window.
4. Separate camera permission and SmartSpectra readiness statuses.
5. One blue primary action whose label matches the real state.

**Working layout:**

    Camera setup

    Why Loop Lab uses the camera
    The front camera helps measure live signals that can shape your music.
    Capture starts only after you choose to continue.

    [optional real SDK preview — never a mock scan]

    Face and upper chest in frame
    Keep the phone steady
    Use even light when possible

    Camera access       Actual permission state
    Sensing readiness   Actual SDK validation state

    [Continue / Try again / Open Settings]

**States:** Not asked, granted, denied, revoked, initialising, authenticating, positioning invalid, ready, failed, retryable error and recovery after app interruption.

**Rules:** Permission and SDK readiness are separate. Do not display “Ready” merely because the SDK service is running. Continue is enabled only when actual readiness and session guards allow it. Camera ownership remains in the app-level sensing service, not the View.

**Optional self-view:** Small, secondary and off by default. Do not make a face scanner the hero visual. Do not render a fake mesh, eye/nose markers or animated scan line.

## 7. Screen 04 — Live Jam

**User job:** Hear a coherent groove immediately and, when sensing is genuinely available, understand how live rhythm, breathing, expressions and touch shape it.

**Visual hierarchy:**
1. Compact Live Jam header with selected kit and real bar/loop progress.
2. Three visible instrument lanes.
3. Real playhead and actual pattern activity.
4. One concise latest musical consequence.
5. Optional LIFT/SPARK actions and clear pause/finish controls.

**Working layout:**

    LIVE JAM                         [Guide]
    Afro Groove                         BAR 03 / 08

    DRUMS / PERCUSSION    [real pattern + audio-clock playhead]
    BASS                  [real pattern + audio-clock playhead]
    KEYS / MELODY         [real pattern + audio-clock playhead]

    Your rhythm brought in a fuller drum pattern.
    [Pulse shaping groove] [Breathing shaping keys]

    [LIFT: Melody variation] [SPARK: Drum fill]

    [Pause]                                  [Finish]

**Current M04.4 base state:** Live Jam can run in touch-only mode before SmartSpectra is ready. The real eight-bar groove and audio-clock bar position may be shown; the camera must explicitly read Off — touch only. The sensing-gated route stays separate.

**Current M06 stage slice:** The three instrument lanes are backed by the actual active Composition. Each shows the authored 16-step pattern for the current bar and the current sixteenth-note step from the AVAudioPlayerNode sample-time transport. This is the game-like visual activity for the audio-only state; it is not sensor telemetry and must not animate from a SwiftUI/wall-clock timer.

**Feedback contract:** A status message appears only after the signal interpreter accepts a fresh event and the composition/audio engine actually applies or schedules the audible change. Raw SDK callbacks, stale samples and rejected commands do not create user-facing success messages.

**No telemetry dashboard:** No raw pulse/breathing chart, medical interpretation, percentage gauges or scrolling event log in the normal Jam screen.

**Pause/finish:** Pause must apply the approved music and sensing lifecycle together. Finish stops both owners cleanly. No camera silently resumes after backgrounding.

**Preserve:** The single audio-engine owner, audio clock, SmartSpectra service, timestamped domain events, session-generation guards and signal-to-music mapping. UI updates are coalesced; the audio thread never depends on SwiftUI.

## 8. Screen 05 — Your Loop / Arrange

**User job:** Hear the result, make a few deliberate edits, save, remix or share it.

**Visual hierarchy:**
1. Real loop identity and artwork if it exists.
2. Real replay transport and duration.
3. Three understandable arrangement lanes.
4. A small set of useful edits.
5. Save, Remix and Share actions.

**Rules:**
- A waveform is allowed only when derived from the actual saved audio.
- No invented cover, playback progress, arrangement, save success or share success.
- Remix creates a new composition and does not overwrite the original.
- Saved-loop viewing/replay never starts the camera.
- M07 owns durable audio/cover persistence, editing, export and share.

## 9. Screen 06 — Control Guide

**User job:** Learn the live inputs and touch alternatives without reading a technical manual.

**Implementation update — 2026-12-14:** Control Guide now ships as a real native screen. The current release teaches Pulse → Drums, Breathing → Keys and direct touch controls. LIFT/SPARK are intentionally not shown until their release owner is enabled and physical reliability is proven. The screen starts no sensing/audio work and contains no fake “Try it” state. Physical visual and VoiceOver review remain open.


Use short, visual lessons:
1. Your rhythm — how a valid pulse input influences the groove.
2. Your breathing — how a valid breathing trace can shape the keys.
3. LIFT — the validated expression command for a melody variation.
4. SPARK — the validated expression command for a drum fill.
5. Touch controls — direct alternatives for the same musical actions.

Only teach inputs that are actually enabled in the current release. A “Try it” interaction must use a real signal/audio path or clearly say that the feature is not yet available. No fake detector demo.

## 10. Supporting surface — Settings & Privacy

Use native grouped settings rows. Explain:
- camera permission and when capture runs;
- SmartSpectra / Presage service traffic and telemetry configuration accurately;
- what local audio and loop metadata are stored;
- how to delete local creations;
- appearance and other genuine app preferences.

Do not add account, cloud-sync, analytics, advertising or social settings: these are not approved V1 features.

## 11. Shared state and feedback matrix

| Domain | Required states | UI rule |
|---|---|---|
| Local library | Loading, empty, populated, read failure, retry | Preserve useful existing content; never invent loops |
| Jam session | No session, selected kit, stale session, finished | Route and visible kit always match the current session ID |
| Camera permission | Not asked, granted, denied, revoked | Explain before prompt; offer Settings recovery after denial |
| SmartSpectra | Configured, starting, running, invalid position, failed, stopping | Running is not equivalent to every metric being valid |
| Live signal | Warming, fresh/accepted, stale, low confidence, unavailable | No fabricated values; explain only meaningful changes |
| Audio | Not connected, preparing, playing, paused, interrupted, failed, finished | Playhead and track activity follow the actual audio owner |
| Expression command | Disabled, candidate, confirmed, cooldown, re-armed | Fire once per accepted event; offer touch alternative |
| Save/export | Idle, preparing, success, failure/retry | Announce success only after the actual operation completes |

## 12. Shared native components to plan

Use small reusable SwiftUI components only where the same interaction and state contract recur:
- LoopLabTheme — central dynamic colour and semantic surface tokens.
- Primary/secondary button styles — consistent labels, pressed/disabled states and hit areas.
- LoopRow — local saved-loop summary row.
- InstrumentRoleRow — instrument name, description and future real audition action.
- InstrumentTrackLane — track identity, mute/solo/edit state and real sequencer activity.
- SignalMusicFeedback — concise applied musical event; never raw SDK telemetry.
- SessionHeader — kit identity and audio-clock progress.
- EmptyLibraryState / SectionLoadState — consistent local loading/empty/error handling.

Do not create a generic card framework or a large design-system abstraction before two or more screens genuinely share the component.

## 13. Screen-by-screen implementation and review order

1. Home visual prototype — permitted now; simple presentation-only change, preserve working Home actions and state.
2. Sound Kit — after Home prototype is reviewed; include real audition UI only when M04 audio exists.
3. Camera Consent / Readiness — style only the truthful M03 states; implement preview only after physical verification.
4. Live Jam — apply the visual system together with real M04/M05 musical state; no mock telemetry.
5. Your Loop / Arrange — after M07 persistence/playback/editing exists.
6. Control Guide — align teaching with the inputs actually shipped.
7. Settings & Privacy — finish the real permission/data controls.

For each screen:
- write the task, hierarchy and annotated wireframe first;
- record existing callbacks, route ownership and state behaviour;
- complete TWXstars, Impeccable and Apple HIG preflight;
- implement only that screen;
- run focused unit/UI tests;
- run light/dark accessibility audits and Dynamic Type checks;
- capture standard and compact iPhone screenshots;
- inspect the real iPhone build;
- record user review, defects and evidence;
- do not begin the next screen until the current gate passes.

## 14. Acceptance criteria

- [ ] The Home prototype uses the approved working blue-and-white direction and is reviewed on a real iPhone.
- [ ] The app no longer presents the M02 grayscale shell as its intended final identity.
- [ ] All screens use one central theme source, not scattered hard-coded blue values.
- [ ] Navigation, callbacks, session identity, saved-loop identity and state continuity are unchanged by visual-only work.
- [ ] The visual hierarchy is clear at a glance and does not resemble a generic social feed.
- [ ] No Facebook branding, social features or copied trade dress is present.
- [ ] No decorative borders, oversized type, giant controls or generic nested-card stacks.
- [ ] Light, dark, increased contrast, AX3, VoiceOver, Reduce Motion and safe areas pass.
- [ ] Every action has a real effect or is explicitly unavailable.
- [ ] Sensor feedback is tied to accepted, applied musical events.
- [ ] Audio playhead and track activity follow the real audio clock.
- [ ] Physical-device screenshots and observations are recorded for each approved screen.

## References

- FACEBOOK-INSPIRED-VISUAL-DIRECTION.md
- LIVE-JAM-EXPERIENCE.md
- SCREEN-ARCHITECTURE.md
- M02-UI-SHELL-PLAN.md — historical M02 interaction/state contract.
- UI-DESIGN-STANDARD.md
- IMPECCABLE-NATIVE-IOS-REFERENCE.md
- TWXSTARS-UIUX-RULES.md
- UI-UX-QUALITY-GATE.md
- Apple HIG Color: https://developer.apple.com/design/human-interface-guidelines/color
- Apple HIG Materials: https://developer.apple.com/design/human-interface-guidelines/materials
- Impeccable native iOS: https://github.com/pbakaus/impeccable/blob/main/skill/reference/ios.md


### Live Jam interaction checkpoint — M04.5

- The three real lanes may now expose compact Mute/Unmute controls because the underlying audio owner supports real per-track gain.
- Keep mute separate from lane selection/focus. Do not make tapping a lane unexpectedly silence it.
- Muted patterns remain visible but subdued; transport/playhead remains sample-time driven.
- Do not add Solo, step editing, Finish or sensor effect labels until their real owners and state transitions are implemented.


### Live Jam interaction checkpoint — M04.6

- Solo may now be exposed only because the audio controller owns a real single-track solo state and derives effective gains from Solo + Mute.
- Keep Solo and Mute as separate explicit actions; tapping the lane itself does not change the mix.
- Use selected semantics and restrained brand tint for the active Solo action while keeping a minimum 44 × 44 pt hit region.
- Preserve all three lanes and the real sample-time playhead when Solo is active; non-solo lanes may be subdued but not removed.
- Defer a generic “focused lane” state until it unlocks real step editing or lane details.
- Finish is still blocked on a real coordinator/session result transition, not on visual design.

## 2026-12-15 — Live Jam owner feedback supersedes first layout pass

The owner rejected the current physical screen because the signal card, all three track controls and Pattern/Phrase groups are stacked and visually compete. Keep three compact synchronized roles visible; open one focused role editor at a time. Drums exposes real per-voice lanes (Kick, Clap/Snare, Closed Hat, Open Hat and actual kit-specific percussion). Pattern/Phrase controls move into their owning editor. Keep the single navigation title, compact live-input strip and reachable Pause/Finish. See `M05.5-INSTRUMENT-VOICES-AND-PALETTES.md`.
