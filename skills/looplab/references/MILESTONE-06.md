# Milestone 06 — Product UI/UX design and native SwiftUI screens

Status: **Planned and explicitly deferred until M03–M05 functional proof. The current grayscale M02 shell is structural/test scaffolding, not an approved product design.**

## Objective
Deliver a distinctive, carefully crafted native iOS experience that feels like a real musical instrument, not a generic AI-generated interface.

## Mandatory preflight before every screen or UI change
Read:
1. Repository AGENTS.md.
2. skills/looplab/SKILL.md.
3. references/UI-DESIGN-STANDARD.md.
4. references/LIVE-JAM-EXPERIENCE.md for the Live Jam screen and any shared signal-feedback components.
5. references/IMPECCABLE-NATIVE-IOS-REFERENCE.md and the relevant Impeccable native playbooks.
6. references/SCREEN-ARCHITECTURE.md.
7. references/TWXSTARS-ENGINEERING-REFERENCE.md.
8. references/TWXSTARS-UIUX-RULES.md.
9. The current screen's spec, implementation and relevant TWXstars source/tests.
10. Apple's Human Interface Guidelines relevant to the screen.

Do not begin screen code until this review is done. Record the applicable TWXstars lessons and any behaviour that must be preserved in the screen's implementation/review notes.

## Screens and supporting surfaces
- Home / My Loops.
- New Jam / sound-kit selection and sound preview.
- Camera consent and privacy explanation.
- Position & Readiness.
- Live Jam instrument view: three track lanes, playhead, kit/pattern, meaningful live state and essential transport.
- Your Loop / Arrange: replay and a small set of musical edits.
- Local library and saved-loop detail.
- Control Guide / Learn LIFT and SPARK.
- Settings & Privacy.
- Permission, error, interruption, empty, loading and recovery states.

## Design process
- Start with grayscale wireframes and user tasks, not colour effects.
- Apply the user's approved compactness and alignment constraints: fewer decorative hairlines, restrained type scale, proportionate controls and deliberate button-label placement.
- Use native semantic text styles and Dynamic Type; do not shrink body copy or hit areas to make a screenshot look compact.
- Prefer grouping, spacing and clear hierarchy over repeated outlined cards or divider-heavy layouts.
- Use a restrained visual identity; decide typography, spacing, colour and motion only after hierarchy and control grouping are sound.
- Use native SwiftUI conventions for navigation, sheets, buttons, safe areas and accessibility unless a custom control has a clear musical purpose.
- Use MPC as a musical interaction reference only, not a visual or asset template.
- Review real screenshots and actual interaction on a physical iPhone.
- Refine in multiple passes; never accept a glossy static mockup as proof of a usable screen.
- Every control must do something real, be accessible and have a tested state.

## Explicit exclusions
No gratuitous neon gradients, repeated glass cards, floating orbs/particles, fake waveforms, decorative signal charts, generic dashboard patterns, excessive rounded cards, oversized marketing text or meaningless badges. Do not copy TWXstars styling; transfer its engineering and UX discipline.

## Acceptance criteria
- [ ] Every planned screen has a written goal, wireframe, states, navigation and acceptance test.
- [ ] TWXstars preflight is completed for every screen implementation.
- [ ] All controls have real actions and accessible labels/values/hints.
- [ ] Typography, button-label alignment, control proportions and separator/border use pass the Impeccable native review.
- [ ] All tappable targets remain at least 44 × 44 pt while visual styling stays restrained.
- [ ] Dynamic Type, VoiceOver, Reduce Motion, contrast and safe areas are checked.
- [ ] Loading, empty, offline, permission-denied, SDK-error and interruption states are designed.
- [ ] No high-frequency SDK update causes broad SwiftUI redraws.
- [ ] No expensive work occurs in View bodies or on the main actor unnecessarily.
- [ ] Layout is reviewed on multiple iPhone sizes and actual device screenshots.
- [ ] The user reviews and approves the real implementation, not just mockups.

## Sequencing decision — 2026-12-11

The product owner explicitly deferred visual approval until the app can be sideloaded/booted and the real functional stack is proven.

M06 therefore owns final screen-by-screen visual design, product-owner screenshot approval, production hierarchy/spacing/typography/colour/motion, final VoiceOver focus/order review for real controls, and multi-device visual QA. Earlier milestones still keep truthful states, safe areas, Dynamic Type and non-broken accessibility/navigation.
