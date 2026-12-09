# PulsePrint design direction

Last reviewed: 2026-12-10.

## Core rule

**The artwork may be expressive; the UI must be quiet.**

The earlier neon/glass-heavy mockup direction is rejected as a product UI direction. It reads as generic AI-generated concept art rather than a carefully designed iOS product.

## Desired product feel

- Native iPhone.
- Calm confidence.
- Editorial restraint.
- Tactile and clear.
- Minimal without feeling empty.
- Strong typography and excellent spacing.
- Beautiful motion used sparingly.

## UI principles

- Use system typography unless a deliberate licensed brand face is later selected.
- Use one primary accent and neutral surfaces.
- Keep buttons simple; no gradients by default.
- Use cards only when information genuinely needs containment.
- Prefer native sheets, navigation, toolbars, SF Symbols and familiar interaction expectations.
- Keep the creative canvas visually dominant during a session.
- Use haptics for meaningful transitions/events, not decoration.
- Camera guidance should be practical and brief.
- Do not flood the user with vital-sign numbers.

## Provisional V1 screen architecture

This is a planning proposal, **not a completed screen design or locked screen count**. The final count depends on the chosen output/replay experience and the actual SDK workflow.

Six proposed primary screens:
1. **Home / Create** — explain the product in one sentence, offer one primary create action and show a restrained recent-prints preview.
2. **Consent & Privacy** — explain camera use and processing in plain language before the iOS permission prompt.
3. **Positioning / Readiness** — camera framing, lighting/motion guidance and real SmartSpectra validation feedback.
4. **Live Creation** — edge-to-edge artwork, clear session state and minimal pause/cancel/finish controls.
5. **Result** — completed artwork, replay, save and share; this is the product's most important screen.
6. **My Prints** — locally saved collection and a shared viewer for opening previous prints.

Supporting surfaces (not automatically separate navigation screens):
- Signal Inspector / technical proof surface for development and judging.
- Settings / Privacy sheet.
- Native share and save confirmations.

Provisional flow:
`Home → Consent (first use or changed permission) → Positioning/Readiness → Live Creation → Result → My Prints`.

The user may reopen a saved print from My Prints without starting a new camera session. Settings and privacy should not require a deep navigation hierarchy.

## Detailed screen specifications — not yet written

For each primary screen we still need to document:
- purpose and user question;
- visual hierarchy, layout and exact components;
- primary/secondary actions and navigation transitions;
- all states (initial, loading, ready, invalid signal, offline/auth failure, permission denial, interruption, cancellation and recovery);
- accessibility and Dynamic Type;
- motion/haptics;
- data read/written and resource ownership;
- acceptance tests and performance budgets.

Do not claim screen designs are complete until those specifications and reviewed iPhone layouts exist.

## Copy style

Short, human and factual.

Good:
- “Create a print”
- “Place your phone on a stable surface”
- “Move a little farther back”
- “Ready”
- “Your PulsePrint”
- “Replay”
- “Save”

Avoid:
- “Unlock the hidden rhythm within”
- “AI-powered magic”
- “Transform your wellness journey”
- large paragraphs during the core flow.

## Artwork vs UI

The artwork can use colour, light, complex curves, particles or generative geometry only when each element has an explainable signal-driven or intentional user-action role. The surrounding UI should never compete with it.

## Accessibility

- Dynamic Type where practical outside the creative canvas.
- VoiceOver labels for all controls.
- Do not rely only on colour for validation state.
- Respect Reduce Motion.
- Provide text alternatives for icon-only controls.
- Maintain adequate contrast.
- Support safe areas, keyboard/sheet presentation and the range of iPhone sizes we claim to support.

## Design acceptance

A screen is not accepted because a mockup looks attractive. Check it on an actual device, with real content, real validation messages, long text, denied permissions, empty states, interruptions and accessibility settings.
