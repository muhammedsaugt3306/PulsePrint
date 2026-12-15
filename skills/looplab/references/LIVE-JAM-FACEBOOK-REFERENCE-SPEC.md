# Loop Lab — Facebook-inspired Live Jam reference implementation

**Decision date:** 2026-12-15
**Status:** Product-owner visual reference approved; implementation and physical acceptance pending.
**Design authority:** Product owner → Apple HIG/native iOS → Loop Lab product truth → Impeccable craft review.

## 1. Reference interpretation

The product owner approved the blue-and-white Facebook-inspired mockup and asked that the implementation follow its arrangement closely.

The two iPhone panels in the approved reference are treated as **two scroll positions of one Live Jam page**, not two unrelated screens:
- The first panel is the top-of-page performance view: app identity/navigation, camera preview, tempo/bar, Pulse and Breath, latest move, instrument lanes and transport.
- The second panel is the lower scroll view: Live Changes, Instrument Mix, Quick Jam Controls and the “Your Body, Your Music” explainer.
- The Loop Lab brand header and four-item navigation remain visible while the content scrolls.
- The performance dock remains fixed at the bottom.

This decision supersedes the earlier “no permanent tab row” working constraint for the four explicitly requested Loop Lab destinations. It does **not** authorise a social feed, profiles, followers, reactions, messaging, notifications or copied Facebook assets/trade dress.

## 2. Product goal

A first-time user must be able to see that a real jam is playing, understand what the camera is sensing, see how an accepted signal changes a specific instrument, shape the music with touch, and finish the loop without reading a technical dashboard.

The page must remain a playable music experience in touch-only mode, while camera and sensor states remain truthful.

## 3. Exact page hierarchy

### Persistent brand header

- Loop Lab blue music mark and wordmark at leading edge.
- Ellipsis menu at trailing edge.
- Menu actions: Settings & Privacy, Control Guide.
- Compact native system typography; no oversized marketing title.

### Persistent top navigation

Four labelled destinations, in the reference order:
1. **Live Jam** — active performance or truthful no-active-jam landing.
2. **Create** — a real Create page with a clear New Jam action leading into Sound Kit → Camera Setup.
3. **My Loops** — the existing local saved-loop library.
4. **Explore** — real available sound-kit/instrument discovery and the Control Guide.

Each item is a real navigation destination, not a decorative button. Keep selection state, accessibility selected semantics, at least 44 pt hit areas, and stable navigation state. Do not expose a tab that leads to an empty placeholder. The intermediate Sound Kit and Camera Setup steps may retain native NavigationStack presentation without the main tab row.

Leaving an active jam from a top-level tab must never silently discard music or keep camera capture running invisibly. Present a clear leave/finish decision; preserve the existing coordinator as the sole route/session owner.

### Scroll content — top position

1. **Camera hero card**
   - A bounded landscape camera preview with rounded corners, matching the reference.
   - Overlay: truthful “Camera · Live” / starting / unavailable status; camera-preview settings button.
   - Bottom overlay: “Live Jam”, selected kit/profile, truthful audio status.
   - Default visible in sensing mode after explicit camera consent; user can hide/show it.
   - Use the existing SmartSpectra SDK-owned imageOutput; never start a second AVCaptureSession.
   - No fake face brackets, scan lines, avatars, stock images or saved video.
   - In touch-only mode, show a branded “Camera off · Touch controls” hero instead of a fake preview.
   - If preview output is enabled but no SDK image has arrived, show a real waiting placeholder.

2. **Tempo and transport position**
   - Separate **Tempo 104 BPM** from **Pulse 78 BPM**; never imply pulse rate is song tempo.
   - Show real bar and beat from the audio-clock transport, e.g. “Bar 3 · Beat 2/4”.
   - No wall-clock or decorative progress animation.

3. **Pulse and Breath cards**
   - Pulse → Drums; Breath → Keys.
   - Show only fresh, usable values after SDK validation.
   - Each card includes signal state (Finding / Warming up / Live / Needs attention), current musical state, and any queued next-bar state.
   - No zero placeholders, stale values, confidence percentages or health interpretations.
   - No decorative ECG/waveform. If a signal visual is ever added, it must be sourced from real SDK samples and must not turn the performance screen into a raw health chart.

4. **Latest musical move**
   - One concise cause → instrument → consequence row.
   - Distinguish queued from applied; “Applied” only after the arrangement change is applied at the audio bar boundary.
   - Touch-authored changes must say Touch, not Pulse/Breath.

5. **Instrument lanes**
   - Drums, Bass and Keys remain distinct and visible together.
   - Each lane shows real authored event activity and the real audio-clock playhead.
   - Drums and Keys selectors stay attached to their respective lanes.
   - Mute and Solo remain separate, accessible actions.
   - Track accent colours may distinguish instrument identity (restrained rose / amber / blue); app navigation and primary actions retain the Loop Lab blue-and-white identity.

### Scroll content — lower position

6. **Live Changes**
   - Show the latest accepted queued/applied signal-to-music events, not raw SDK samples.
   - “See History” opens a real history sheet backed by a bounded in-memory event list.
   - Empty state explains that accepted musical changes will appear here.
   - Events are session-scoped and cleared with the jam; no physiological history is persisted.

7. **Instrument Mix**
   - Three selectable cards: Drums, Bass, Keys.
   - Selecting a card focuses/highlights its real lane and scrolls that lane into view.
   - Selection does not silently mute, solo or alter the arrangement.
   - Current authored state is shown on the selected card.

8. **Quick Jam Controls**
   - **Mute All / Unmute All:** real action across the three tracks.
   - **Solo Mode:** applies/removes solo to the currently focused instrument.
   - **8-bar loop:** truthful read-only length indicator because the current authored composition is eight bars; do not present it as a fake toggle or claim 16 bars.
   - **Variation:** opens the real Drums Light/Steady/Full and Keys Soft/Open/Lifted controls.
   - Every control must have a meaningful state, accessible label and visible result.

9. **“Your Body, Your Music” explainer**
   - Short blue information panel.
   - Copy: “Your pulse shapes the drums. Your breathing shapes the keys.”
   - Learn More opens the real Control Guide.

### Fixed bottom performance dock

- **Restart** — restarts the same eight-bar groove from its beginning without creating another session or camera owner.
- **Pause / Resume** — calls the existing audio owner and follows its actual state.
- **Finish** — calls the existing coordinator-owned finish/result flow; it does not claim that the loop is already saved.
- Finish is a major action but must not look like a destructive delete.
- Dock safe area, content insets and AX3 layout must never obscure scroll content.

## 4. Camera preview and privacy contract

SmartSpectra Swift SDK 3.5.0 exposes SmartSpectraSDK.imageOutput as its SDK-owned live camera preview. config.imageOutputEnabled controls preview-frame publication and can be changed while processing is active. Loop Lab must use this API only; no competing camera session or frame recorder.

- Camera permission and sensing consent remain in Camera Setup before capture begins.
- Preview output remains disabled during setup/warm-up until Live Jam appears.
- In sensing-mode Live Jam, preview is visible by default to match the approved reference; the user can hide it at any time.
- Hiding the preview disables image-output conversion/updates but does not stop genuine SmartSpectra metric processing.
- Leaving Live Jam or entering the background disables preview output and follows the existing sensing shutdown policy.
- Raw camera frames are never recorded, saved, exported or included in a loop.
- Camera status, preview status, SDK processing status and metric readiness are separate states.
- The camera gear opens a real preview/privacy options sheet; it must not lead to a dead end.
- Update the pre-capture disclosure and Settings & Privacy copy so users know a live preview can appear and can be hidden.

## 5. Navigation and lifecycle truth

- Keep AppCoordinator, JamSessionStore, SmartSpectraSensingService and LiveJamAudioController as the single owners of their existing responsibilities.
- The view owns only presentation state: preview visibility preference, focused instrument, sheet presentation and selected top-level tab presentation.
- Do not start/stop audio or camera from reusable child views.
- Do not silently keep camera capture running after the user leaves the performance page.
- Tab changes during an active jam require an explicit finish/leave decision.
- Saved loops remain local; opening My Loops or Explore must never start camera sensing.
- Explore may show only real available content. Afro Groove, Lo-Fi Room and Night Drive are approved palette targets, but a kit must not be shown as selectable until its complete voice, composition, audio, preview and replay paths are implemented and tested.

## 6. State matrix

| Area | Required states |
|---|---|
| Audio | Preparing, Playing, Paused, Interrupted, Failed, Restarting |
| Camera | Off (touch-only), Starting, Live, Stopping, Failed |
| Preview | Visible, Hidden, Waiting for first SDK image |
| Validation | Positioning guidance, Valid, Warming up, Stale/weak, Unavailable |
| Pulse/Breath | Finding, Warming up, Live with fresh value, Needs attention |
| Musical change | Queued for next bar, Applied, Superseded, Applied while track muted |
| Instrument | Focused, muted, soloed, silenced by solo |
| History | Empty, events available |
| Finish | Disabled while unavailable/preparing; real result handoff when valid |
| Navigation | Normal, confirming leave/finish while jam is active |

No state may be inferred from colour alone.

## 7. Accessibility and craft

- Native SwiftUI; preserve NavigationStack and system back gestures for the create flow.
- Use the approved Facebook-inspired blue/white tokens, semantic iOS surfaces and native San Francisco typography.
- 4 pt spacing rhythm; aligned content edges; use grouping/proximity before adding borders.
- Avoid nested-card scaffolding, decorative hairlines, gradients, neon, fake waveforms and generic AI-template styling.
- Minimum 44 × 44 pt interactive hit areas; Dynamic Type including AX3; VoiceOver names/values/selected traits; Reduce Motion; increased contrast; light/dark audits.
- Top navigation has labels as well as symbols; selected tab is exposed semantically.
- Camera preview has an accessible label and a visible hide/show control.
- Fixed bottom dock never covers the last lane, selector or quick control.
- Coalesce sensor updates; do not make every SDK sample redraw the entire page.
- Preview frames remain SDK-owned and are not retained in app history.

## 8. Acceptance gate

- Standard iPhone and compact iPhone screenshots at normal text size, light and dark.
- AX3 light/dark accessibility audits on both device classes.
- Navigation tests for all four real destinations, selected state, repeated tab taps, active-jam leave confirmation and return path.
- Camera-preview tests for default-on sensing mode, hidden preview, touch-only fallback, missing first frame, camera failure, background and route exit.
- Assert image-output configuration is enabled only while the preview is requested in the active Live Jam; metrics continue when preview is hidden.
- Live Changes tests cover queued → applied at next bar, touch source labelling, superseded pending events, muted-track truth and bounded history.
- Instrument Mix tests focus the correct lane without changing mute/solo/arrangement.
- Quick controls test real mute-all, focused solo and variation-sheet actions; 8-bar length matches the actual Composition.
- Transport tests prove Restart restarts the same session, Pause/Resume follow the audio owner, and Finish reaches the real result flow.
- Existing 475-test baseline remains green before new assertions are counted.
- Physical iPhone review must verify real SDK preview, battery/thermal impact, audible arrangement changes, haptic feel, camera hide/show and no duplicate camera/audio session.

## 9. Required implementation order

1. **Specification and navigation decision** — this document and linked design contracts.
2. **Main Live Jam shell** — brand header, top navigation, camera hero and tempo/bar row.
3. **Signal and musical hierarchy** — Pulse/Breath, latest move, instrument lanes.
4. **Lower scroll content** — Live Changes history, Instrument Mix, Quick Jam Controls and explainer.
5. **Fixed performance dock** — Restart / Pause / Finish with real lifecycle.
6. **Explore and other tab destinations** — only real content, no placeholders.
7. **Screenshots, accessibility, full CI, physical-device proof.**

Each slice must compile, preserve real behavior and pass focused tests before the next slice begins.

## 10. Preflight record

Inspected for this reference:
- AGENTS.md, skills/looplab/SKILL.md.
- UI-DESIGN-STANDARD.md, FACEBOOK-INSPIRED-VISUAL-DIRECTION.md, M06-SCREEN-BY-SCREEN-PLAN.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, TWXSTARS-ENGINEERING-REFERENCE.md, TWXSTARS-UIUX-RULES.md, UI-UX-QUALITY-GATE.md, LIVE-JAM-EXPERIENCE.md, LIVE-JAM-INTERACTION.md, M08-PRODUCTION-FEEL-CONTROL-MAP.md, SCREEN-04-LIVE-JAM.md.
- Current LiveJamView.swift, LiveJamAudioController.swift, SmartSpectraSensingService.swift, SensingModels.swift, AppRootView.swift, AppCoordinator.swift, HomeView.swift, JamSession.swift, and focused UI/controller tests.
- TWXstars custom_bottom_nav_bar.dart, influencer_home_screen.dart, discovery_widgets_test.dart, and navigation/performance/phase notes. Transfer: explicit selected state, preserved tab/scroll context, one haptic owner, full-cell hit regions, stable media/resource ownership, stale-work protection and real interaction tests. No Flutter styling or social-feed behavior is copied.
- Impeccable native iOS review: ios.md, typeset.md, layout.md, critique-rubric.md, audit.native.md, polish.md are required in the final screenshot/implementation review; the local Loop Lab native adaptation and quality gate were inspected. Use native SwiftUI, semantic styles, alignment/spacing discipline, real screenshots and Apple accessibility audits; do not use the web-only detector on SwiftUI.
- Apple HIG: Tab Bars, Navigation, SwiftUI TabView and NavigationStack guidance.
- Presage Swift API Reference and Headless Mode for SDK 3.5.0 preview behavior.

## 2026-12-15 — instrument-voice progressive disclosure correction

The owner reviewed the physical Live Jam screen and found the always-expanded lane selectors and stacked controls too dense. The main page keeps three compact synchronized lanes. Individual voices and detailed controls open in one focused instrument editor at a time. Drums exposes its actual Kick, Clap/Snare, Closed Hat and Open Hat event lanes plus any real kit-specific percussion. Pattern controls remain inside the Drums editor; phrase controls remain inside Keys. This correction is specified in [M05.5-INSTRUMENT-VOICES-AND-PALETTES.md](M05.5-INSTRUMENT-VOICES-AND-PALETTES.md) and supersedes the always-visible selector arrangement in this document.
