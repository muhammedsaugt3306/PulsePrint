# Loop Lab — Facebook-inspired blue-and-white visual direction


## 2026-12-15 product-owner-approved Facebook-style Live Jam reference

The product owner approved a specific blue-and-white Live Jam mockup and requested implementation in its exact arrangement. The two phone panels represent the **top and lower scroll positions of one Live Jam page**. The page now uses a persistent Loop Lab brand header and four real top-level destinations (Live Jam, Create, My Loops, Explore), a prominent bounded camera-preview hero, tempo/bar row, Pulse/Breath cards, latest musical move, three instrument lanes, lower Live Changes/Instrument Mix/Quick Jam Controls/Your Body Your Music sections, and a fixed Restart/Pause/Finish dock.

This supersedes the earlier no-tab-row working constraint for these four actual product destinations. It does not authorise social-feed features or copied Facebook assets/trade dress. Each destination must be real; Explore is limited to available Afro Groove content and the Control Guide until more kits exist. An active jam cannot be silently discarded or keep sensing invisibly when the user changes tabs.

The camera preview is visible by default in sensing-mode Live Jam after explicit consent, with a user-controlled hide/show option. Use only SmartSpectra 3.5.0's SDK-owned imageOutput; do not start a second camera session, save frames or show a fake preview. Touch-only mode shows an honest camera-off hero. The complete screen/state/acceptance contract is in [LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md](LIVE-JAM-FACEBOOK-REFERENCE-SPEC.md).

Status: **Working visual direction selected from the product owner's verbal reference. Final approval is pending the first native Home-screen prototype on an iPhone.**
Decision date: 2026-12-11.
Owner: Product owner.
Implementation target: M06, with a bounded Home visual prototype permitted before full M03–M05 completion.

## 1. Source of direction

The product owner reviewed the grayscale app on a physical iPhone and explicitly rejected the grayscale visual identity as unattractive. The requested direction is "Facebook style".

For Loop Lab, interpret this as:
- a clear blue-and-white identity;
- bright, clean, familiar iOS surfaces;
- strong readable text and obvious action hierarchy;
- restrained blue emphasis for actions, selected states and meaningful activity;
- tidy content rows and simple, recognisable controls;
- a welcoming, approachable visual tone.

This is a visual-language reference, not a request to turn Loop Lab into a social network.

The exact native Facebook screens were not supplied as screenshots. Treat the interpretation as a working direction and use the first real SwiftUI prototype to confirm the visual translation. Do not claim that a particular Facebook screen, component or current proprietary layout has been inspected or approved.

## 2. What to borrow and what not to copy

### Borrow as general principles
- Blue as a recognisable primary action and interaction colour.
- White/light neutral content surfaces.
- High legibility and strong foreground/background contrast.
- Familiar, consistent icon-and-label controls.
- Clear top-level identity and restrained settings access.
- Easy-to-scan rows for saved content.
- Predictable selection, pressed, disabled and loading feedback.

### Do not copy
- Facebook wordmark, Meta logo, app icon, proprietary illustrations or assets.
- Facebook feed, post cards, stories, reactions, likes, comments, friend suggestions, follower counts, profile/social graph or notifications.
- Facebook's exact screen composition, navigation, proprietary icon treatment or trade dress.
- A permanent social-feed tab bar merely because Facebook uses one.

Loop Lab remains a native music-making game. Its main interaction is a Live Jam, not a feed.

## 3. Visual thesis

**A clean blue-and-white iPhone music studio: familiar and approachable at rest, focused and tactile during a jam.**

The blue identity should help users understand what they can do. It must not overwhelm the music, camera framing or instrument controls.

The visual hierarchy is:
1. The user's current musical task.
2. The one primary action for the current stage.
3. The current kit, track or result.
4. Supporting explanation and metadata.
5. Secondary navigation and help.

Do not turn every section into a floating card. Use spacing, alignment and selective surface changes before borders or shadows.

## 4. Working colour tokens

The following are proposed starting values, not a final contrast certification. Implement custom brand colours as named, dynamic asset-catalog colours or one central theme token source. Use semantic iOS system colours for text and standard surfaces.

| Token | Light appearance | Dark appearance | Purpose |
|---|---|---|---|
| loopBrandBlue | #0866FF | #0866FF | Primary filled action; white label |
| loopBrandPressed | #0756D8 | #0756D8 | Pressed primary action |
| loopBrandInteractive | #0866FF | #8AB4FF | Links, selected symbols and non-filled interactive accents |
| loopBrandTint | #EAF2FF | #142A4A | Selected rows and subtle blue emphasis |
| loopCanvas | system background | system background | Main page canvas |
| loopSurface | secondary system background | secondary system background | Grouped secondary content |
| loopRaisedSurface | system background | secondary system background | Focused controls when a distinct surface is needed |
| loopTextPrimary | system label | system label | Main text |
| loopTextSecondary | secondary label | secondary label | Supporting text |
| loopSeparator | system separator | system separator | Only real list/section boundaries |

Rules:
- Do not use blue as a full-screen background.
- Do not colour every icon, heading or metadata label blue.
- Filled blue is reserved for the primary action or a genuinely high-priority musical command.
- Blue tint is reserved for selected/focused states, not every row.
- Use system semantic text/background/separator colours for automatic dark appearance and increased-contrast behaviour.
- Provide a darker blue pressed state and preserve clear white-on-blue text contrast.
- Test all combinations with Apple's accessibility audit; the proposed values are not a substitute for that test.
- Status meaning must also be communicated by text, symbols or shape, never colour alone.

## 5. Typography

- Use native San Francisco system typography and semantic SwiftUI text styles.
- Keep Dynamic Type enabled.
- Use title2 or title3 for most in-page headings; reserve largeTitle for a screen that genuinely needs a prominent top-level title.
- Use headline for instrument names and meaningful row titles.
- Use body for ordinary explanations; use subheadline and caption for supporting details.
- Avoid arbitrary fixed point sizes, excessive bolding, uppercase micro-labels, decorative tracking and oversized marketing-style headings.
- Keep the same semantic role consistent across screens.
- Do not shrink text to force a compact screenshot.

## 6. Layout, spacing and surfaces

- Use a 4 pt spacing rhythm: 4, 8, 12, 16, 20, 24 and 32 pt.
- Start with 20–24 pt horizontal content margins on iPhone; validate narrow devices and larger Dynamic Type.
- Use one clear primary action per screen.
- Keep controls visually proportionate while retaining at least 44 × 44 pt hit targets.
- Full-width primary buttons have a centred label and deliberate icon/text alignment.
- Use moderate corner radii for functional controls; do not make every element a capsule.
- Prefer open layouts and grouped rows over nested cards.
- Avoid decorative hairline borders. Use a separator only when it clarifies a real list boundary.
- Do not stack a border, shadow and tinted background on the same surface without a specific functional reason.
- Keep content within native safe areas and allow the system status bar/navigation surfaces to blend naturally with the screen background.

## 7. Buttons and selected states

### Primary action
- Filled loopBrandBlue.
- White centred label.
- One optional SF Symbol, grouped and baseline-aligned with the label.
- Normal visual height around 48–52 pt; hit target never below 44 pt.
- A clear pressed state using loopBrandPressed.
- Disabled state uses a subdued semantic treatment and remains readable.

### Secondary action
- Native bordered or plain button, depending on importance.
- Use the blue interactive token for a link-like action.
- Do not give every secondary action a filled blue background.

### Selection
- A subtle blue-tinted surface and a clear selected symbol/checkmark.
- Keep the label readable in both appearances.
- Do not rely on blue alone to indicate selection; expose a VoiceOver value.

### Instrument audition
- A labelled, compact Preview action appears only after M04 provides real audio.
- Playing state is explicit and tied to the actual audio engine.
- No decorative equalizer or fake playback indicator.

## 8. Navigation

- Preserve the six-screen product flow in SCREEN-ARCHITECTURE.md.
- Use native NavigationStack, navigation bars, sheets, alerts and system share sheets.
- Preserve the iOS edge-swipe Back gesture.
- No custom global navigation or social-feed tab bar in V1.
- Settings & Privacy and Control Guide remain supporting destinations, not permanent social tabs.
- Camera Consent / Position & Readiness stays within the New Jam flow.
- During a Live Jam, leaving/finishing must follow the real session lifecycle and confirmation rules.

## 9. Instrument and Live Jam visual language

- The three Afro Groove roles remain drums/percussion, bass and keys/melody.
- Each track has a consistent SF Symbol, visible name, meaningful state and real pattern activity.
- Blue indicates selected/active interaction, not the fact that an instrument exists.
- The playhead follows the actual audio clock.
- Signal feedback is shown only after a fresh, accepted input has changed or scheduled an audible musical result.
- Use a concise blue-tinted feedback surface for the latest meaningful change; do not create a permanent telemetry dashboard.
- LIFT and SPARK must have clear labels and touch alternatives.
- Optional self-view remains secondary and off by default until camera preview lifecycle, privacy, battery and thermal behaviour are verified.

## 10. Motion and haptics

- Use restrained native transitions and short state feedback; no motion just to make the screen look busy.
- Selected states may use a brief tint/checkmark transition.
- Pressed controls respond immediately.
- Haptics are reserved for meaningful selections, pad/step actions and completed commands.
- Track playhead motion must be driven by the audio clock, never a decorative timer or camera callback.
- Signal events should not create a full-screen animation or interrupt the groove.
- Respect Reduce Motion with a non-animated or crossfade alternative.

## 11. Screen application

| Screen | Blue-and-white application |
|---|---|
| Home / My Loops | White canvas, Loop Lab identity, blue New Jam action, clean saved-loop rows, restrained settings/help actions |
| Sound Kit | Clear Afro Groove selection, blue selected state, three instrument-role rows, blue Continue action |
| Camera Consent / Readiness | Plain privacy explanation, real camera/SDK state, blue primary action only when genuinely ready |
| Live Jam | Blue session accent, clear instrument lanes, real playhead, concise signal-to-music feedback |
| Your Loop / Arrange | Actual loop artwork/audio when available, restrained blue playback/edit/save actions, no fake waveform |
| Control Guide | Short illustrated or interactive lessons using the same blue accent and clear action hierarchy |
| Settings & Privacy | Native grouped settings rows, semantic iOS colours, blue system-style controls |

## 12. Approval and rollout gates

1. Record this verbal reference and the product owner's rejection of the grayscale identity.
2. Implement the Home screen as the first bounded native prototype while preserving all existing Home actions/state.
3. Capture real Simulator screenshots at standard and compact iPhone sizes, in light and dark appearance.
4. Run focused unit/UI tests and Apple's strict accessibility audits; inspect Dynamic Type and VoiceOver.
5. Review the actual iPhone build with the product owner.
6. Refine the Home prototype before propagating shared tokens to Sound Kit and Readiness.
7. Apply the same system to Live Jam only when its real audio/sensing interaction contract is ready.
8. Complete Your Loop and supporting pages in their functional milestone order.

The first Home prototype is not approval to redesign every page in one batch. Each screen keeps its own review record and acceptance gate.

## References

- User's verbal reference direction, 2026-12-11.
- Loop Lab: UI-DESIGN-STANDARD.md, IMPECCABLE-NATIVE-IOS-REFERENCE.md, SCREEN-ARCHITECTURE.md, M06-SCREEN-BY-SCREEN-PLAN.md, TWXSTARS-UIUX-RULES.md and UI-UX-QUALITY-GATE.md.
- Apple HIG Color: https://developer.apple.com/design/human-interface-guidelines/color
- Apple HIG Materials: https://developer.apple.com/design/human-interface-guidelines/materials
- Apple HIG: https://developer.apple.com/design/human-interface-guidelines/
- Impeccable native iOS playbook: https://github.com/pbakaus/impeccable/blob/main/skill/reference/ios.md
