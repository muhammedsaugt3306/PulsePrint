# Loop Lab — Impeccable native iOS design reference

Status: **Required companion to the Loop Lab UI craft standard. Adopted 2026-12-11.**

Upstream reference: [pbakaus/impeccable](https://github.com/pbakaus/impeccable)  
Native iOS playbook: [ios.md](https://github.com/pbakaus/impeccable/blob/main/skill/reference/ios.md)  
Related playbooks: [typeset](https://github.com/pbakaus/impeccable/blob/main/skill/reference/typeset.md) · [layout](https://github.com/pbakaus/impeccable/blob/main/skill/reference/layout.md) · [native audit](https://github.com/pbakaus/impeccable/blob/main/skill/reference/audit.native.md) · [critique rubric](https://github.com/pbakaus/impeccable/blob/main/skill/reference/critique-rubric.md) · [polish](https://github.com/pbakaus/impeccable/blob/main/skill/reference/polish.md)

## Purpose and authority

Use Impeccable as an additional design-quality lens for critique, typography, layout, native audit and final polish. This is an adaptation for Loop Lab, not a wholesale import of web design rules.

Apply guidance in this order:
1. The user's explicit brief and any visual reference they have reviewed and approved.
2. Apple's Human Interface Guidelines and native iOS accessibility/platform behaviour.
3. Loop Lab's product truth, interaction contracts and approved UI-DESIGN-STANDARD.
4. Impeccable's general craft and review methods, adapted to native SwiftUI.

Impeccable is a reference and review method. It is not a runtime dependency, component library or permission to replace Loop Lab's identity. Do not add its web tooling or generated harness files to this SwiftUI project unless the user separately asks.

## User-approved visual quality constraints — 2026-12-11

The user explicitly requests:
- fewer decorative hairline borders and unnecessary divider lines;
- more restrained typography, avoiding oversized headings and oversized interface elements;
- buttons and controls proportioned to their actual importance;
- button labels, symbols and supporting text placed and aligned deliberately;
- a natural, carefully designed iOS feel rather than a recognisable AI-generated template.

These are approved constraints for the current grayscale shell and future M06 design. They do **not** select a colour palette, brand typeface, texture, illustration style or final visual identity. The visual-reference protocol remains in force.

## Typography and hierarchy

- Prefer native system text styles and Dynamic Type. Do not hard-code point sizes for ordinary interface text.
- Keep body copy comfortably readable. Apple's current iOS typography guidance identifies 17 pt as the standard body size and 11 pt as the minimum legibility floor; do not shrink text merely to make a layout fit.
- Use `.largeTitle` only when the screen genuinely needs a top-level large title. Do not make every screen section or card look like a hero. Prefer `.title`, `.title2`, `.title3`, `.headline`, `.body`, `.subheadline` and `.caption` according to semantic role.
- Establish hierarchy through a deliberate combination of size, weight, spacing and semantic emphasis—not size alone.
- Keep repeated roles consistent across screens. Avoid arbitrary one-off font sizes, excessive bolding, decorative all-caps labels and wide tracking without a clear purpose.
- Allow long titles and labels to wrap at larger Dynamic Type sizes. Never truncate important action labels or make content overlap to preserve a compact screenshot.

## Layout, density and alignment

- Start with the user's task and reading order. The primary action and the information needed to take it should be immediately understandable.
- Align related content to shared leading/trailing edges. Align adjacent text baselines where that improves scanning; use optical correction only after reviewing a rendered screenshot.
- Group related content through proximity and consistent spacing before adding another card, border or background.
- Use a deliberate spacing scale based on a 4 pt rhythm (for example 4, 8, 12, 16, 24 and 32 pt). Vary spacing according to relationships; do not repeat one gap everywhere.
- Keep the visual density calm and purposeful. Remove elements that do not support listening, composing, understanding a real state or taking an action.
- Avoid nested cards, repeated outlined boxes and uniform card grids as the default layout language.
- Use separators only when they clarify a real grouping or list boundary. Do not draw a hairline around every row, section or control. Prefer spacing or a subtle semantic surface where that communicates the relationship more clearly.
- Do not stack a border, shadow and tinted background on the same surface without a specific functional reason.

## Buttons and controls

- Keep every tappable target at least 44 × 44 pt. A control may have a visually compact icon or label, but its hit area must remain comfortably usable.
- Prefer native SwiftUI button styles and controls. Use `.controlSize(.regular)` as the normal starting point; use larger controls only when the task and hierarchy justify them.
- Use one clear primary action for each stage. Use visual style—not inflated size—to distinguish primary from secondary actions.
- On full-width primary buttons, centre the label as the default. Keep an icon and its text grouped, with deliberate spacing and baseline alignment. Do not accidentally pin a button label to the leading edge because of a nested frame alignment.
- Align peer buttons consistently and give them matching heights. Preserve readable wrapping for longer labels and larger text settings.
- Keep pressed, selected, disabled, loading, focus and accessibility states visible and truthful.
- Avoid custom outline strokes around buttons when a native filled or bordered system style already communicates the action. Never remove the visual affordance that makes an action recognisable.
- Icon-only controls need a clear VoiceOver label and a sufficiently large hit area. Use SF Symbols with a consistent weight and optical alignment.

## Native iOS platform rules

- Use standard navigation bars, NavigationStack, sheets, alerts, toolbars and system controls where they fit the task.
- Respect safe areas, system gestures, light/dark appearance, Dynamic Type, VoiceOver, Reduce Motion and increased contrast.
- Keep SF Symbols optically aligned with their labels; do not mix unrelated icon families.
- Avoid web-shaped controls, hover-dependent affordances, custom navigation metaphors and decorative glass effects.
- Preserve a clear pressed state for custom controls and use haptics only when they reinforce a meaningful action.

## Impeccable review method for SwiftUI

Before a UI edit, inspect the actual source and read the relevant Impeccable native playbooks:
- `ios.md` for platform structure, controls, type and touch targets;
- `typeset.md` for role hierarchy, consistency and text stress cases;
- `layout.md` for grouping, density, alignment and spacing rhythm;
- `critique-rubric.md` for a structured usability/design review;
- `audit.native.md` for source-level native accessibility, performance, appearance, platform conformance and adaptivity;
- `polish.md` for preserving behaviour and verifying the complete path.

Use `craft-floor.md` only for general craft checks that translate to native UI. Ignore web-only CSS, DOM and browser instructions.

**Important tooling boundary:** Impeccable's `detect` scanner and live-browser editing are web-only. Do not run them against SwiftUI files or claim they audited a native iOS screen. Review SwiftUI source directly, use Xcode/Apple accessibility audits, and inspect actual Simulator screenshots.

For each reviewed screen:
1. State the user goal, primary action, hierarchy and existing behaviour to preserve.
2. Inspect the screen's loading, empty, error, disabled, selected and recovery states.
3. Review source-level semantics, Dynamic Type, touch target geometry and layout adaptation.
4. Capture the real Simulator render at standard and compact iPhone sizes; review light and dark appearance.
5. Test larger Dynamic Type, VoiceOver order/labels, Reduce Motion, safe areas and contrast.
6. Verify actual interactions and rerun focused unit/UI tests.
7. Use a physical iPhone for camera, audio, haptic, posture and performance claims.
8. Record findings, fixes, evidence and unresolved issues. Do not call a screen complete from a static mockup or compile result alone.

## Milestone boundary

M03 remains focused on device bootstrap and SmartSpectra proof; M04/M05 own audio and live musical behaviour. Do not turn those engineering milestones into an unplanned visual redesign. Keep the current shell truthful and grayscale, making only UI corrections required by a specific functional/accessibility defect.

M06 owns the final screen-by-screen visual design. Apply this guide there after the user's visual-reference process, then refine one screen at a time without changing its established actions, state ownership or navigation contract.
